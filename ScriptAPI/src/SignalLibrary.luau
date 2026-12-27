--!strict
const Types = require("@self/Types")
type SignalLibraryType = Types.SignalLibrary

return function(ScriptAPI: any, Internal: any, env: any)
	local SIGNAL_LIBRARY_URL =
		"https://raw.githubusercontent.com/Sleitnick/RbxUtil/refs/heads/main/modules/signal/init.luau"

	function Internal.isSignalLibrary(candidate: any): boolean
		if type(candidate) ~= "table" then
			return false
		end

		local success, newMethod, wrapMethod, isMethod = pcall(function()
			return candidate.new, candidate.Wrap, candidate.Is
		end)

		return success
			and type(newMethod) == "function"
			and type(wrapMethod) == "function"
			and type(isMethod) == "function"
	end

	function Internal.fetchSignalSource(url: string): (string?, string?)
		local gameObject = game :: any
		local httpGetError = "game:HttpGet is unavailable"

		local httpGetSuccess, httpGetMethod = pcall(function()
			return gameObject.HttpGet
		end)

		if httpGetSuccess and type(httpGetMethod) == "function" then
			local fetchSuccess, response = pcall(httpGetMethod, gameObject, url)

			if fetchSuccess and type(response) == "string" and response ~= "" then
				return response, nil
			end

			httpGetError = if fetchSuccess
				then "game:HttpGet returned an empty or invalid response"
				else tostring(response)
		end

		local requestMethod = ScriptAPI.GetMethod("request")

		if requestMethod ~= nil then
			local requestSuccess, response = pcall(requestMethod, {
				Url = url,
				Method = "GET",
			})

			if requestSuccess and type(response) == "table" then
				local bodySuccess, responseBody = pcall(function()
					return response.Body or response.body
				end)

				if bodySuccess and type(responseBody) == "string" and responseBody ~= "" then
					return responseBody, nil
				end
			end

			if not requestSuccess then
				return nil, "HTTP request failed: " .. tostring(response)
			end
		end

		return nil, "Unable to download the Signal library. " .. httpGetError
	end

	function Internal.loadSignalLibrary(): (SignalLibraryType?, string?)
		local existingSignal: SignalLibraryType? = nil

		local envSuccess, envSignal = pcall(function()
			return env.Signal
		end)

		if envSuccess and Internal.isSignalLibrary(envSignal) then
			existingSignal = envSignal :: SignalLibraryType
		else
			local globalSuccess, globalSignal = pcall(function()
				return _G.Signal
			end)

			if globalSuccess and Internal.isSignalLibrary(globalSignal) then
				existingSignal = globalSignal :: SignalLibraryType
			end
		end

		if existingSignal ~= nil then
			return existingSignal, nil
		end

		local loadStringMethod = ScriptAPI.GetMethod("loadstring")

		if loadStringMethod == nil then
			return nil, "The executor does not provide loadstring"
		end

		local source, fetchError = Internal.fetchSignalSource(SIGNAL_LIBRARY_URL)

		if source == nil then
			return nil, fetchError
		end

		local compileSuccess, compiledChunk, compileError = pcall(loadStringMethod, source)

		if not compileSuccess then
			return nil, "Signal source compilation failed: " .. tostring(compiledChunk)
		end

		if type(compiledChunk) ~= "function" then
			return nil, "loadstring did not return a function: " .. tostring(compileError)
		end

		local executionSuccess, loadedSignalLibrary = pcall(compiledChunk)

		if not executionSuccess then
			return nil, "Signal library initialization failed: " .. tostring(loadedSignalLibrary)
		end

		if not Internal.isSignalLibrary(loadedSignalLibrary) then
			return nil, "The downloaded source did not return a compatible Signal library"
		end

		return loadedSignalLibrary :: SignalLibraryType, nil
	end

	local signalLibrary, signalLoadError = Internal.loadSignalLibrary()

	ScriptAPI.Signal = signalLibrary
	ScriptAPI.SignalLoadError = signalLoadError

	if signalLibrary == nil then
		ScriptAPI.Warn("Signal library unavailable: " .. Internal.stringify(signalLoadError))
	end
end