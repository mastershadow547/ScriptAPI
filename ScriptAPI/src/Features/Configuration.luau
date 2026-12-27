--!strict

return function(ScriptAPI: any, Internal: any)
	Internal.DEFAULT_CONFIG = table.freeze({
		SEND_LOGS_TO_CONSOLE = true,
		SEND_LOGS_TO_FILE = false,
		-- Permanently disables or disconnects listeners on LogService.MessageOut and ScriptContext.Error.
		DISABLED_CONSOLE_LOG_DETECTIONS = false,
		LOG_FILE_PATH = "ScriptAPI/Logs.txt",
		MAX_MEMORY_LOGS = 500,
	})

	ScriptAPI.Config = table.freeze(table.clone(Internal.DEFAULT_CONFIG))

	function Internal.normalizeConfig(source: any): any
		local result = table.clone(ScriptAPI.Config)

		if type(source) ~= "table" then
			return result
		end

		local resultMap = result :: { [string]: unknown }

		for key, defaultValue in pairs(Internal.DEFAULT_CONFIG) do
			local candidate = source[key]

			if type(candidate) == type(defaultValue) then
				if key == "LOG_FILE_PATH" and candidate == "" then
					continue
				end

				if key == "MAX_MEMORY_LOGS" and (candidate < 1 or candidate % 1 ~= 0) then
					continue
				end

				resultMap[key] = candidate
			end
		end

		return result
	end

	function ScriptAPI.SetConfig(newConfig: any): any
		local normalized = Internal.normalizeConfig(newConfig)
		ScriptAPI.Config = table.freeze(normalized)

		if ScriptAPI.Config.DISABLED_CONSOLE_LOG_DETECTIONS then
			local disableMethod = Internal.DisableConsoleLogDetections

			if type(disableMethod) == "function" then
				local callSuccess, success, disabledCount, totalCount = pcall(disableMethod)

				if callSuccess then
					ScriptAPI.ConsoleLogDetectionResult = table.freeze({
						Success = success == true,
						Disabled = disabledCount or 0,
						Total = totalCount or 0,
					})
				else
					ScriptAPI.ConsoleLogDetectionResult = table.freeze({
						Success = false,
						Disabled = 0,
						Total = 0,
						Error = tostring(success),
					})
				end
			end
		end

		return ScriptAPI.Config
	end

	function ScriptAPI.ResetConfig(): any
		ScriptAPI.Config = table.freeze(table.clone(Internal.DEFAULT_CONFIG))
		return ScriptAPI.Config
	end
end
