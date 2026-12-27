--!strict

return function(ScriptAPI: any, Internal: any)
	Internal.logHistory = {}

	function Internal.stringify(value: any): string
		local success, result = pcall(function()
			return tostring(value)
		end)

		if success and type(result) == "string" then
			return result
		end

		return "<unable to convert value to string>"
	end

	function Internal.getLogTimestamp(): string
		local success, result = pcall(function(): string
			return DateTime.now():FormatLocalTime("YYYY-MM-DD HH:mm:ss", "en-us")
		end)

		if success then
			return result
		end

		return tostring(os.clock())
	end

	function Internal.ensureLogDirectory(filePath: string): boolean
		local parentPath = string.match(filePath, "^(.*)/[^/]+$")

		if parentPath == nil or parentPath == "" then
			return true
		end

		local makeFolder = ScriptAPI.GetMethod("makefolder")
		if makeFolder == nil then
			return false
		end

		local isFolder = ScriptAPI.GetMethod("isfolder")
		local currentPath = ""

		for segment in string.gmatch(parentPath, "[^/]+") do
			if currentPath == "" then
				currentPath = segment
			else
				currentPath ..= "/" .. segment
			end

			local folderExists = false

			if isFolder ~= nil then
				local checkSuccess, result = pcall(isFolder, currentPath)
				folderExists = checkSuccess and result == true
			end

			if not folderExists then
				local createSuccess = pcall(makeFolder, currentPath)

				if not createSuccess then
					if isFolder == nil then
						return false
					end

					local recheckSuccess, result = pcall(isFolder, currentPath)
					if not recheckSuccess or result ~= true then
						return false
					end
				end
			end
		end

		return true
	end

	function Internal.writeLogToFile(line: string): boolean
		local filePath = ScriptAPI.Config.LOG_FILE_PATH

		if type(filePath) ~= "string" or filePath == "" then
			return false
		end

		if not Internal.ensureLogDirectory(filePath) then
			return false
		end

		local writeFile = ScriptAPI.GetMethod("writefile")
		if writeFile == nil then
			return false
		end

		local appendFile = ScriptAPI.GetMethod("appendfile")
		local isFile = ScriptAPI.GetMethod("isfile")
		local readFile = ScriptAPI.GetMethod("readfile")

		local fileExists = false
		local existingContent: string? = nil

		if isFile ~= nil then
			local checkSuccess, result = pcall(isFile, filePath)
			fileExists = checkSuccess and result == true
		elseif readFile ~= nil then
			local readSuccess, result = pcall(readFile, filePath)
			if readSuccess and type(result) == "string" then
				fileExists = true
				existingContent = result
			end
		end

		local lineWithNewline = line .. "\n"

		if fileExists then
			if appendFile ~= nil then
				local appendSuccess = pcall(appendFile, filePath, lineWithNewline)
				return appendSuccess
			end

			if existingContent == nil and readFile ~= nil then
				local readSuccess, result = pcall(readFile, filePath)
				if readSuccess and type(result) == "string" then
					existingContent = result
				end
			end

			if existingContent == nil then
				return false
			end

			local writeSuccess = pcall(writeFile, filePath, existingContent .. lineWithNewline)
			return writeSuccess
		end

		-- Some executors support appendfile without isfile/readfile, and may
		-- create the file automatically. Try it before falling back to writefile.
		if isFile == nil and readFile == nil and appendFile ~= nil then
			local appendSuccess = pcall(appendFile, filePath, lineWithNewline)
			if appendSuccess then
				return true
			end
		end

		local writeSuccess = pcall(writeFile, filePath, lineWithNewline)
		return writeSuccess
	end

	function ScriptAPI.Log(message: any, level: string?): boolean
		local logLevel = level or "INFO"
		local messageText = Internal.stringify(message)
		local formattedLog = string.format("[%s] [ScriptAPI] [%s] %s", Internal.getLogTimestamp(), logLevel, messageText)

		table.insert(Internal.logHistory, formattedLog)

		local maximumLogs = math.max(1, math.floor(ScriptAPI.Config.MAX_MEMORY_LOGS))
		while #Internal.logHistory > maximumLogs do
			table.remove(Internal.logHistory, 1)
		end

		local consoleSuccess = false
		local fileSuccess = false

		if ScriptAPI.Config.SEND_LOGS_TO_CONSOLE then
			local outputFunction = print

			if logLevel == "WARN" or logLevel == "ERROR" then
				outputFunction = warn
			end

			consoleSuccess = pcall(outputFunction, formattedLog)
		end

		if ScriptAPI.Config.SEND_LOGS_TO_FILE then
			fileSuccess = Internal.writeLogToFile(formattedLog)
		end

		return consoleSuccess or fileSuccess
	end

	function ScriptAPI.Info(message: any): boolean
		return ScriptAPI.Log(message, "INFO")
	end

	function ScriptAPI.Debug(message: any): boolean
		return ScriptAPI.Log(message, "DEBUG")
	end

	function ScriptAPI.Warn(message: any): boolean
		return ScriptAPI.Log(message, "WARN")
	end

	function ScriptAPI.Error(message: any): boolean
		return ScriptAPI.Log(message, "ERROR")
	end

	function ScriptAPI.GetLogs(): { string }
		local copy: { string } = table.create(#Internal.logHistory)

		for index, entry in ipairs(Internal.logHistory) do
			copy[index] = entry
		end

		return copy
	end

	function ScriptAPI.GetLogPath(): string
		return ScriptAPI.Config.LOG_FILE_PATH
	end

	function ScriptAPI.ClearLogs(deleteFile: boolean?): boolean
		table.clear(Internal.logHistory)

		if deleteFile ~= true then
			return true
		end

		local filePath = ScriptAPI.Config.LOG_FILE_PATH
		local isFile = ScriptAPI.GetMethod("isfile")
		local deleteFileMethod = ScriptAPI.GetMethod("delfile")

		if deleteFileMethod == nil then
			return false
		end

		if isFile ~= nil then
			local checkSuccess, exists = pcall(isFile, filePath)
			if not checkSuccess then
				return false
			end

			if exists ~= true then
				return true
			end
		end

		local deleteSuccess = pcall(deleteFileMethod, filePath)
		return deleteSuccess
	end
end
