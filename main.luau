--!strict

export type ExecutorMethods =
	-- Closures
	| "checkcaller"
	| "clonefunction"
	| "getfunctionhash"
	| "hookfunction"
	| "hookmetamethod"
	| "iscclosure"
	| "isexecutorclosure"
	| "islclosure"
	| "loadstring"
	| "newcclosure"
	| "restorefunction"
	-- Debug
	| "debug.getconstant"
	| "debug.getconstants"
	| "debug.getinfo"
	| "debug.getproto"
	| "debug.getprotos"
	| "debug.getstack"
	| "debug.getupvalue"
	| "debug.getupvalues"
	| "debug.setconstant"
	| "debug.setstack"
	| "debug.setupvalue"
	-- Drawing
	| "Drawing"
	| "Drawing.new"
	| "cleardrawcache"
	| "getrenderproperty"
	| "isrenderobj"
	| "setrenderproperty"
	-- Encoding
	| "base64decode"
	| "base64encode"
	| "lz4compress"
	| "lz4decompress"
	| "crypt.base64decode"
	| "crypt.base64encode"
	| "crypt.hash"
	-- Environment
	| "getgc"
	| "getgenv"
	| "getreg"
	| "getrenv"
	| "filtergc"
	-- Filesystem
	| "appendfile"
	| "delfile"
	| "delfolder"
	| "getcustomasset"
	| "isfile"
	| "isfolder"
	| "listfiles"
	| "loadfile"
	| "makefolder"
	| "readfile"
	| "writefile"
	-- Instances
	| "cloneref"
	| "compareinstances"
	| "fireclickdetector"
	| "fireproximityprompt"
	| "firetouchinterest"
	| "getcallbackvalue"
	| "gethui"
	| "getinstances"
	| "getnilinstances"
	-- Cache
	| "cache.invalidate"
	| "cache.iscached"
	| "cache.replace"
	-- Console
	| "rconsoleclear"
	| "rconsolecreate"
	| "rconsoledestroy"
	| "rconsoleinput"
	| "rconsoleprint"
	| "rconsolesettitle"
	-- Cryptography
	| "crypt.encrypt"
	| "crypt.decrypt"
	| "crypt.generatebytes"
	| "crypt.generatekey"
	-- Metatable
	| "getnamecallmethod"
	| "getrawmetatable"
	| "isreadonly"
	| "setrawmetatable"
	| "setreadonly"
	-- Miscellaneous
	| "identifyexecutor"
	| "request"
	-- Reflection
	| "gethiddenproperty"
	| "getthreadidentity"
	| "isscriptable"
	| "sethiddenproperty"
	| "setscriptable"
	| "setthreadidentity"
	-- Scripts
	| "getcallingscript"
	| "getloadedmodules"
	| "getrunningscripts"
	| "getscriptbytecode"
	| "getscriptclosure"
	| "getscriptfromthread"
	| "getscripthash"
	| "getscripts"
	| "getsenv"
	-- Signals
	| "firesignal"
	| "getconnections"
	| "replicatesignal"
	-- Input
	| "isrbxactive"
	| "mouse1click"
	| "mouse1press"
	| "mouse1release"
	| "mouse2click"
	| "mouse2press"
	| "mouse2release"
	| "mousemoveabs"
	| "mousemoverel"
	| "mousescroll"
	-- WebSocket
	| "WebSocket"
	| "WebSocket.connect"

export type LogLevel = "INFO" | "DEBUG" | "WARN" | "ERROR"

export type CONFIG = {
	SEND_LOGS_TO_CONSOLE: boolean,
	SEND_LOGS_TO_FILE: boolean,
	DISABLED_CONSOLE_LOG_DETECTIONS: boolean,
	LOG_FILE_PATH: string,
	MAX_MEMORY_LOGS: number,
}

export type PartialConfig = {
	SEND_LOGS_TO_CONSOLE: boolean?,
	SEND_LOGS_TO_FILE: boolean?,
	DISABLED_CONSOLE_LOG_DETECTIONS: boolean?,
	LOG_FILE_PATH: string?,
	MAX_MEMORY_LOGS: number?,
}

export type CacheableValue = ((...any) -> ...any) | { [any]: any }

export type CapabilityReport = {
	[string]: boolean,
}

const env = (getgenv and getgenv()) or _G

----------------------------------------------------------------
-- Internal State
----------------------------------------------------------------

const internalCache: { [string]: any } = {}
const publicCache: { [string]: any } = {}
const logHistory: { string } = {}

const Internal = {}
const ScriptAPI = {}

----------------------------------------------------------------
-- Configuration
----------------------------------------------------------------

Internal.DEFAULT_CONFIG = table.freeze({
	SEND_LOGS_TO_CONSOLE = true,
	SEND_LOGS_TO_FILE = false,
	-- Retained for compatibility. This library does not disconnect Roblox's global log listeners.
	DISABLED_CONSOLE_LOG_DETECTIONS = false,
	LOG_FILE_PATH = "ScriptAPI/Logs.txt",
	MAX_MEMORY_LOGS = 500,
}) :: CONFIG

ScriptAPI.Config = table.freeze(table.clone(Internal.DEFAULT_CONFIG)) :: CONFIG

function Internal.normalizeConfig(source: any): CONFIG
	const result: CONFIG = table.clone(ScriptAPI.Config)

	if type(source) ~= "table" then
		return result
	end

	const resultMap = result :: { [string]: unknown }

	for key, defaultValue in pairs(Internal.DEFAULT_CONFIG) do
		const candidate = source[key]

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

function ScriptAPI.SetConfig(newConfig: PartialConfig?): CONFIG
	const normalized = Internal.normalizeConfig(newConfig)

	ScriptAPI.Config = table.freeze(normalized)

	return ScriptAPI.Config
end

function ScriptAPI.ResetConfig(): CONFIG
	ScriptAPI.Config = table.freeze(table.clone(Internal.DEFAULT_CONFIG)) :: CONFIG
	return ScriptAPI.Config
end

----------------------------------------------------------------
-- Environment Resolution
----------------------------------------------------------------

function Internal.resolveEnvPath(root: any, path: string): any
	if type(path) ~= "string" or path == "" then
		return nil
	end

	if string.sub(path, 1, 1) == "." or string.sub(path, -1) == "." or string.find(path, "..", 1, true) then
		return nil
	end

	local current = root

	for segment in string.gmatch(path, "[^%.]+") do
		local currentType = type(current)

		if currentType ~= "table" and currentType ~= "userdata" then
			return nil
		end

		local success, result = pcall(function()
			return current[segment]
		end)

		if not success then
			return nil
		end

		current = result
	end

	return current
end

----------------------------------------------------------------
-- Internal Cache
----------------------------------------------------------------

function Internal.storeInCache(target: { [string]: any }, key: string, value: any): boolean
	if type(key) ~= "string" or key == "" then
		return false
	end

	if value == nil then
		return false
	end

	target[key] = value

	return true
end

function Internal.CacheMethod(key: string, method: any): boolean
	if type(method) ~= "function" then
		return false
	end

	return Internal.storeInCache(internalCache, key, method)
end

function Internal.GetCachedMethod(key: string): ((...any) -> ...any)?
	const cached = internalCache[key]

	if type(cached) == "function" then
		return cached
	end

	return nil
end

function Internal.CacheValue(key: string, value: CacheableValue): boolean
	return Internal.storeInCache(internalCache, key, value)
end

----------------------------------------------------------------
-- Public Cache
----------------------------------------------------------------

function ScriptAPI.CacheMethod(key: string, method: any): boolean
	if type(method) ~= "function" then
		return false
	end

	return Internal.storeInCache(publicCache, key, method)
end

function ScriptAPI.CacheValue(key: string, value: CacheableValue): boolean
	return Internal.storeInCache(publicCache, key, value)
end

function ScriptAPI.GetCached(key: string): any
	if type(key) ~= "string" then
		return nil
	end

	return publicCache[key]
end

function ScriptAPI.ClearCached(key: string?): ()
	if key == nil then
		table.clear(publicCache)
		return
	end

	if type(key) == "string" then
		publicCache[key] = nil
	end
end

function ScriptAPI.GetCacheSize(): (number, number)
	local internalCount = 0
	local publicCount = 0

	for _ in pairs(internalCache) do
		internalCount += 1
	end

	for _ in pairs(publicCache) do
		publicCount += 1
	end

	return internalCount, publicCount
end

----------------------------------------------------------------
-- Executor Methods
----------------------------------------------------------------

local executorMethods: { ExecutorMethods } = {
	"checkcaller",
	"clonefunction",
	"getfunctionhash",
	"hookfunction",
	"hookmetamethod",
	"iscclosure",
	"isexecutorclosure",
	"islclosure",
	"loadstring",
	"newcclosure",
	"restorefunction",

	"debug.getconstant",
	"debug.getconstants",
	"debug.getinfo",
	"debug.getproto",
	"debug.getprotos",
	"debug.getstack",
	"debug.getupvalue",
	"debug.getupvalues",
	"debug.setconstant",
	"debug.setstack",
	"debug.setupvalue",

	"Drawing",
	"Drawing.new",
	"cleardrawcache",
	"getrenderproperty",
	"isrenderobj",
	"setrenderproperty",

	"base64decode",
	"base64encode",
	"lz4compress",
	"lz4decompress",
	"crypt.base64decode",
	"crypt.base64encode",
	"crypt.hash",
	"crypt.encrypt",
	"crypt.decrypt",
	"crypt.generatebytes",
	"crypt.generatekey",

	"getgc",
	"getgenv",
	"getreg",
	"getrenv",
	"filtergc",

	"appendfile",
	"delfile",
	"delfolder",
	"getcustomasset",
	"isfile",
	"isfolder",
	"listfiles",
	"loadfile",
	"makefolder",
	"readfile",
	"writefile",

	"cloneref",
	"compareinstances",
	"fireclickdetector",
	"fireproximityprompt",
	"firetouchinterest",
	"getcallbackvalue",
	"gethui",
	"getinstances",
	"getnilinstances",

	"cache.invalidate",
	"cache.iscached",
	"cache.replace",

	"rconsoleclear",
	"rconsolecreate",
	"rconsoledestroy",
	"rconsoleinput",
	"rconsoleprint",
	"rconsolesettitle",

	"getnamecallmethod",
	"getrawmetatable",
	"isreadonly",
	"setrawmetatable",
	"setreadonly",

	"identifyexecutor",
	"request",

	"gethiddenproperty",
	"getthreadidentity",
	"isscriptable",
	"sethiddenproperty",
	"setscriptable",
	"setthreadidentity",

	"getcallingscript",
	"getloadedmodules",
	"getrunningscripts",
	"getscriptbytecode",
	"getscriptclosure",
	"getscriptfromthread",
	"getscripthash",
	"getscripts",
	"getsenv",

	"firesignal",
	"getconnections",
	"replicatesignal",

	"isrbxactive",
	"mouse1click",
	"mouse1press",
	"mouse1release",
	"mouse2click",
	"mouse2press",
	"mouse2release",
	"mousemoveabs",
	"mousemoverel",
	"mousescroll",

	"WebSocket",
	"WebSocket.connect",
}

----------------------------------------------------------------
-- Method Resolution
----------------------------------------------------------------

function ScriptAPI.GetMethod(methodName: ExecutorMethods): any
	if type(methodName) ~= "string" then
		return nil
	end

	const cached = Internal.GetCachedMethod(methodName)

	if cached ~= nil then
		return cached
	end

	const resolved = Internal.resolveEnvPath(env, methodName)

	if type(resolved) == "function" then
		Internal.CacheMethod(methodName, resolved)
		return resolved
	end

	return nil
end

----------------------------------------------------------------
-- Logging
----------------------------------------------------------------

function Internal.stringify(value: any): string
	const success, result = pcall(function()
		return tostring(value)
	end)

	if success and type(result) == "string" then
		return result
	end

	return "<unable to convert value to string>"
end

function Internal.getLogTimestamp(): string
	const success, result = pcall(function(): string
		return DateTime.now():FormatLocalTime("YYYY-MM-DD HH:mm:ss", "en-us")
	end)

	if success then
		return result
	end

	return tostring(os.clock())
end

function Internal.ensureLogDirectory(filePath: string): boolean
	const parentPath = string.match(filePath, "^(.*)/[^/]+$")

	if parentPath == nil or parentPath == "" then
		return true
	end

	const makeFolder = ScriptAPI.GetMethod("makefolder")
	if makeFolder == nil then
		return false
	end

	const isFolder = ScriptAPI.GetMethod("isfolder")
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
			const createSuccess = pcall(makeFolder, currentPath)

			if not createSuccess then
				if isFolder == nil then
					return false
				end

				const recheckSuccess, result = pcall(isFolder, currentPath)
				if not recheckSuccess or result ~= true then
					return false
				end
			end
		end
	end

	return true
end

function Internal.writeLogToFile(line: string): boolean
	const filePath = ScriptAPI.Config.LOG_FILE_PATH

	if type(filePath) ~= "string" or filePath == "" then
		return false
	end

	if not Internal.ensureLogDirectory(filePath) then
		return false
	end

	const writeFile = ScriptAPI.GetMethod("writefile")
	if writeFile == nil then
		return false
	end

	const appendFile = ScriptAPI.GetMethod("appendfile")
	const isFile = ScriptAPI.GetMethod("isfile")
	const readFile = ScriptAPI.GetMethod("readfile")

	local fileExists = false
	local existingContent: string? = nil

	if isFile ~= nil then
		const checkSuccess, result = pcall(isFile, filePath)
		fileExists = checkSuccess and result == true
	elseif readFile ~= nil then
		const readSuccess, result = pcall(readFile, filePath)
		if readSuccess and type(result) == "string" then
			fileExists = true
			existingContent = result
		end
	end

	const lineWithNewline = line .. "\n"

	if fileExists then
		if appendFile ~= nil then
			const appendSuccess = pcall(appendFile, filePath, lineWithNewline)
			return appendSuccess
		end

		if existingContent == nil and readFile ~= nil then
			const readSuccess, result = pcall(readFile, filePath)
			if readSuccess and type(result) == "string" then
				existingContent = result
			end
		end

		if existingContent == nil then
			return false
		end

		const writeSuccess = pcall(writeFile, filePath, existingContent .. lineWithNewline)
		return writeSuccess
	end

	-- Some executors support appendfile without isfile/readfile, and may
	-- create the file automatically. Try it before falling back to writefile.
	if isFile == nil and readFile == nil and appendFile ~= nil then
		const appendSuccess = pcall(appendFile, filePath, lineWithNewline)
		if appendSuccess then
			return true
		end
	end

	const writeSuccess = pcall(writeFile, filePath, lineWithNewline)
	return writeSuccess
end

function ScriptAPI.Log(message: any, level: LogLevel?): boolean
	const logLevel: LogLevel = level or "INFO"
	const messageText = Internal.stringify(message)
	const formattedLog = string.format("[%s] [ScriptAPI] [%s] %s", Internal.getLogTimestamp(), logLevel, messageText)

	table.insert(logHistory, formattedLog)

	const maximumLogs = math.max(1, math.floor(ScriptAPI.Config.MAX_MEMORY_LOGS))
	while #logHistory > maximumLogs do
		table.remove(logHistory, 1)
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
	const copy: { string } = table.create(#logHistory)

	for index, entry in ipairs(logHistory) do
		copy[index] = entry
	end

	return copy
end

function ScriptAPI.GetLogPath(): string
	return ScriptAPI.Config.LOG_FILE_PATH
end

function ScriptAPI.ClearLogs(deleteFile: boolean?): boolean
	table.clear(logHistory)

	if deleteFile ~= true then
		return true
	end

	const filePath = ScriptAPI.Config.LOG_FILE_PATH
	const isFile = ScriptAPI.GetMethod("isfile")
	const deleteFileMethod = ScriptAPI.GetMethod("delfile")

	if deleteFileMethod == nil then
		return false
	end

	if isFile ~= nil then
		const checkSuccess, exists = pcall(isFile, filePath)
		if not checkSuccess then
			return false
		end

		if exists ~= true then
			return true
		end
	end

	const deleteSuccess = pcall(deleteFileMethod, filePath)
	return deleteSuccess
end

----------------------------------------------------------------
-- Signal Library
----------------------------------------------------------------

const SIGNAL_LIBRARY_URL = "https://raw.githubusercontent.com/Sleitnick/RbxUtil/refs/heads/main/modules/signal/init.luau"

function Internal.isSignalLibrary(candidate: any): boolean
	if type(candidate) ~= "table" then
		return false
	end

	const success, newMethod, wrapMethod, isMethod = pcall(function()
		return candidate.new, candidate.Wrap, candidate.Is
	end)

	return success and type(newMethod) == "function" and type(wrapMethod) == "function" and type(isMethod) == "function"
end

function Internal.fetchSignalSource(url: string): (string?, string?)
	const gameObject = game :: any
	local httpGetError = "game:HttpGet is unavailable"
	const httpGetSuccess, httpGetMethod = pcall(function()
		return gameObject.HttpGet
	end)

	if httpGetSuccess and type(httpGetMethod) == "function" then
		const fetchSuccess, response = pcall(httpGetMethod, gameObject, url)

		if fetchSuccess and type(response) == "string" and response ~= "" then
			return response, nil
		end

		httpGetError = if fetchSuccess then "game:HttpGet returned an empty or invalid response" else tostring(response)
	end

	const requestMethod = ScriptAPI.GetMethod("request")
	if requestMethod ~= nil then
		const requestSuccess, response = pcall(requestMethod, {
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

function Internal.loadSignalLibrary(): (any, string?)
	local existingSignal: any = nil

	const envSuccess, envSignal = pcall(function()
		return env.Signal
	end)

	if envSuccess and Internal.isSignalLibrary(envSignal) then
		existingSignal = envSignal
	else
		const globalSuccess, globalSignal = pcall(function()
			return _G.Signal
		end)

		if globalSuccess and Internal.isSignalLibrary(globalSignal) then
			existingSignal = globalSignal
		end
	end

	if existingSignal ~= nil then
		return existingSignal, nil
	end

	const loadStringMethod = ScriptAPI.GetMethod("loadstring")
	if loadStringMethod == nil then
		return nil, "The executor does not provide loadstring"
	end

	const source, fetchError = Internal.fetchSignalSource(SIGNAL_LIBRARY_URL)
	if source == nil then
		return nil, fetchError
	end

	const compileSuccess, compiledChunk, compileError = pcall(loadStringMethod, source)
	if not compileSuccess then
		return nil, "Signal source compilation failed: " .. tostring(compiledChunk)
	end

	if type(compiledChunk) ~= "function" then
		return nil, "loadstring did not return a function: " .. tostring(compileError)
	end

	const executionSuccess, signalLibrary = pcall(compiledChunk)
	if not executionSuccess then
		return nil, "Signal library initialization failed: " .. tostring(signalLibrary)
	end

	if not Internal.isSignalLibrary(signalLibrary) then
		return nil, "The downloaded source did not return a compatible Signal library"
	end

	return signalLibrary, nil
end

const signalLibrary, signalLoadError = Internal.loadSignalLibrary()
ScriptAPI.Signal = signalLibrary
ScriptAPI.SignalLoadError = signalLoadError

if signalLibrary == nil then
	ScriptAPI.Warn("Signal library unavailable: " .. Internal.stringify(signalLoadError))
end

function ScriptAPI.ExecutorHas(methodName: ExecutorMethods): boolean
	const resolved = Internal.resolveEnvPath(env, methodName)

	-- These entries represent API containers rather than callable methods.
	if methodName == "Drawing" or methodName == "WebSocket" then
		const resolvedType = typeof(resolved)
		return resolvedType == "table" or resolvedType == "userdata"
	end

	return type(resolved) == "function"
end

function ScriptAPI.GetCapabilities(): CapabilityReport
	const report: CapabilityReport = {}

	for _, methodName in ipairs(executorMethods) do
		report[methodName] = ScriptAPI.ExecutorHas(methodName :: ExecutorMethods)
	end

	return report
end

function ScriptAPI.GetCapabilitySummary(): (number, number)
	local available = 0
	local total = 0

	for _, supported in pairs(ScriptAPI.GetCapabilities()) do
		total += 1
		if supported then
			available += 1
		end
	end

	return available, total
end

function ScriptAPI.GetMissingCapabilities(): { string }
	const missing: { string } = {}
	const capabilities = ScriptAPI.GetCapabilities()

	for methodName, supported in pairs(capabilities) do
		if not supported then
			table.insert(missing, methodName)
		end
	end

	table.sort(missing)
	return missing
end

----------------------------------------------------------------
-- Executor Identification
----------------------------------------------------------------

function ScriptAPI.IdentifyExecutor(): (string?, string?)
	const identify = ScriptAPI.GetMethod("identifyexecutor")

	if identify == nil then
		return nil, nil
	end

	local success, name, version = pcall(identify)

	if not success then
		return nil, nil
	end

	if type(name) ~= "string" then
		return nil, nil
	end

	if type(version) ~= "string" then
		version = nil
	end

	return name, version
end

----------------------------------------------------------------
-- Connection Management
----------------------------------------------------------------

do
	const getConnections = Internal.resolveEnvPath(env, "getconnections")

	if type(getConnections) == "function" then
		Internal.CacheMethod("getconnections", getConnections)
	end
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

	const success, connections = pcall(getConnectionsFn, signal)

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

		const connectionType = typeof(connection)

		if connectionType ~= "RBXScriptConnection" and connectionType ~= "table" and connectionType ~= "userdata" then
			continue
		end

		const methodSuccess, disableMethod = pcall(function()
			return connection.Disable
		end)

		if not methodSuccess or type(disableMethod) ~= "function" then
			continue
		end

		const disableSuccess = pcall(disableMethod, connection)

		if disableSuccess then
			disabledCount += 1
		end
	end

	return disabledCount == total, disabledCount, total
end

----------------------------------------------------------------

return ScriptAPI
