--!strict

return function(ScriptAPI: any, Internal: any, env: any)
	do
		local getConnections = Internal.resolveEnvPath(env, "getconnections")

		if type(getConnections) == "function" then
			Internal.CacheMethod("getconnections", getConnections)
		end
	end

	function Internal.getConnectionInactiveState(connection: any): boolean?
		local enabledSuccess, enabled = pcall(function()
			return connection.Enabled
		end)

		if enabledSuccess and type(enabled) == "boolean" then
			return not enabled
		end

		local connectedSuccess, connected = pcall(function()
			return connection.Connected
		end)

		if connectedSuccess and type(connected) == "boolean" then
			return not connected
		end

		return nil
	end

	function Internal.tryDisableConnection(connection: any): boolean
		if connection == nil then
			return false
		end

		local connectionType = typeof(connection)
		if connectionType ~= "RBXScriptConnection" and type(connection) ~= "table" and type(connection) ~= "userdata" then
			return false
		end

		-- Prefer the executor's Disable method when it is available.
		local methodNames = { "Disable", "disable" }

		for _, methodName in ipairs(methodNames) do
			local methodSuccess, method = pcall(function()
				return connection[methodName]
			end)

			if methodSuccess and type(method) == "function" then
				local callSuccess = pcall(method, connection)

				if not callSuccess then
					callSuccess = pcall(method)
				end

				if callSuccess then
					local inactive = Internal.getConnectionInactiveState(connection)

					if inactive ~= false then
						return true
					end
				end
			end
		end

		-- Some connection wrappers expose Enabled but not a Disable method.
		local enabledSuccess, enabled = pcall(function()
			return connection.Enabled
		end)

		if enabledSuccess and enabled == true then
			local setSuccess = pcall(function()
				connection.Enabled = false
			end)

			if setSuccess and Internal.getConnectionInactiveState(connection) == true then
				return true
			end
		end

		-- RBXScriptConnection objects generally expose Disconnect instead of Disable.
		-- This is a permanent fallback, but still prevents the callback from running.
		local disconnectSuccess, disconnectMethod = pcall(function()
			return connection.Disconnect
		end)

		if disconnectSuccess and type(disconnectMethod) == "function" then
			local callSuccess = pcall(disconnectMethod, connection)

			if not callSuccess then
				callSuccess = pcall(disconnectMethod)
			end

			if callSuccess then
				local inactive = Internal.getConnectionInactiveState(connection)
				return inactive ~= false
			end
		end

		return false
	end

	function ScriptAPI.DisableConnections(signal: RBXScriptSignal): (boolean, number, number)
		if typeof(signal) ~= "RBXScriptSignal" then
			return false, 0, 0
		end

		local getConnectionsFn = Internal.GetCachedMethod("getconnections")

		if getConnectionsFn == nil then
			getConnectionsFn = ScriptAPI.GetMethod("getconnections")
		end

		if getConnectionsFn == nil then
			return false, 0, 0
		end

		local success, connections = pcall(getConnectionsFn, signal)

		if not success or type(connections) ~= "table" then
			return false, 0, 0
		end

		local total = 0
		local disabledCount = 0

		for _, connection in pairs(connections) do
			if connection == nil then
				continue
			end

			total += 1

			if Internal.tryDisableConnection(connection) then
				disabledCount += 1
			end
		end

		return disabledCount == total, disabledCount, total
	end

	function Internal.DisableConsoleLogDetections(): (boolean, number, number)
		local targets = {
			{ Service = "LogService", Signal = "MessageOut" },
			{ Service = "ScriptContext", Signal = "Error" },
		}

		local allSucceeded = true
		local resolvedSignals = 0
		local disabledCount = 0
		local totalConnections = 0

		for _, target in ipairs(targets) do
			local serviceSuccess, service = pcall(function()
				return game:GetService(target.Service)
			end)

			if not serviceSuccess then
				allSucceeded = false
				continue
			end

			-- Allow dynamic property access on the service.
			local serviceObject = service :: any

			local signalSuccess, signal = pcall(function()
				return serviceObject[target.Signal]
			end)

			if not signalSuccess or typeof(signal) ~= "RBXScriptSignal" then
				allSucceeded = false
				continue
			end

			resolvedSignals += 1

			local disableSuccess, currentDisabled, currentTotal = ScriptAPI.DisableConnections(signal)

			disabledCount += currentDisabled
			totalConnections += currentTotal

			if not disableSuccess then
				allSucceeded = false
			end
		end

		return allSucceeded and resolvedSignals == #targets, disabledCount, totalConnections
	end
end
