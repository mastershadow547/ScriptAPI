--!nocheck
--!optimize 2
local __SCRIPTAPI_MODULES = { cache = {} }
do
	do
		local function __modImpl()
			return {}
		end
		function __SCRIPTAPI_MODULES.a()
			local v = __SCRIPTAPI_MODULES.cache.a
			if not v then
				v = { c = __modImpl() }
				__SCRIPTAPI_MODULES.cache.a = v
			end
			return v.c
		end
	end
	do
		local function __modImpl()
			return function(_ScriptAPI, Internal, _env)
				function Internal.resolveEnvPath(root, path)
					if type(path) ~= "string" or path == "" then
						return nil
					end

					if
						string.sub(path, 1, 1) == "."
						or string.sub(path, -1) == "."
						or string.find(path, "..", 1, true)
					then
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
			end
		end
		function __SCRIPTAPI_MODULES.b()
			local v = __SCRIPTAPI_MODULES.cache.b
			if not v then
				v = { c = __modImpl() }
				__SCRIPTAPI_MODULES.cache.b = v
			end
			return v.c
		end
	end
	do
		local function __modImpl()
			return function(ScriptAPI, Internal)
				Internal.internalCache = {}
				Internal.publicCache = {}

				function Internal.storeInCache(target, key, value)
					if type(key) ~= "string" or key == "" then
						return false
					end

					if value == nil then
						return false
					end

					target[key] = value
					return true
				end

				function Internal.CacheMethod(key, method)
					if type(method) ~= "function" then
						return false
					end

					return Internal.storeInCache(Internal.internalCache, key, method)
				end

				function Internal.GetCachedMethod(key)
					local cached = Internal.internalCache[key]

					if type(cached) == "function" then
						return cached
					end

					return nil
				end

				function Internal.CacheValue(key, value)
					return Internal.storeInCache(Internal.internalCache, key, value)
				end

				function ScriptAPI.CacheMethod(key, method)
					if type(method) ~= "function" then
						return false
					end

					return Internal.storeInCache(Internal.publicCache, key, method)
				end

				function ScriptAPI.CacheValue(key, value)
					return Internal.storeInCache(Internal.publicCache, key, value)
				end

				function ScriptAPI.GetCached(key)
					if type(key) ~= "string" then
						return nil
					end

					return Internal.publicCache[key]
				end

				function ScriptAPI.ClearCached(key)
					if key == nil then
						table.clear(Internal.publicCache)
						return
					end

					if type(key) == "string" then
						Internal.publicCache[key] = nil
					end
				end

				function ScriptAPI.GetCacheSize()
					local internalCount = 0
					local publicCount = 0

					for _ in pairs(Internal.internalCache) do
						internalCount += 1
					end

					for _ in pairs(Internal.publicCache) do
						publicCount += 1
					end

					return internalCount, publicCount
				end
			end
		end
		function __SCRIPTAPI_MODULES.c()
			local v = __SCRIPTAPI_MODULES.cache.c
			if not v then
				v = { c = __modImpl() }
				__SCRIPTAPI_MODULES.cache.c = v
			end
			return v.c
		end
	end
	do
		local function __modImpl()
			return function(ScriptAPI, Internal)
				Internal.DEFAULT_CONFIG = table.freeze({
					SEND_LOGS_TO_CONSOLE = true,
					SEND_LOGS_TO_FILE = false,
					-- Permanently disables or disconnects listeners on LogService.MessageOut and ScriptContext.Error.
					DISABLED_CONSOLE_LOG_DETECTIONS = false,
					LOG_FILE_PATH = "ScriptAPI/Logs.txt",
					MAX_MEMORY_LOGS = 500,
				})

				ScriptAPI.Config = table.freeze(table.clone(Internal.DEFAULT_CONFIG))

				function Internal.normalizeConfig(source)
					local result = table.clone(ScriptAPI.Config)

					if type(source) ~= "table" then
						return result
					end

					local resultMap = result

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

				function ScriptAPI.SetConfig(newConfig)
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

				function ScriptAPI.ResetConfig()
					ScriptAPI.Config = table.freeze(table.clone(Internal.DEFAULT_CONFIG))
					return ScriptAPI.Config
				end
			end
		end
		function __SCRIPTAPI_MODULES.d()
			local v = __SCRIPTAPI_MODULES.cache.d
			if not v then
				v = { c = __modImpl() }
				__SCRIPTAPI_MODULES.cache.d = v
			end
			return v.c
		end
	end
	do
		local function __modImpl()
			const Types = __SCRIPTAPI_MODULES.a()

			return function(ScriptAPI, Internal, env)
				local executorMethods = {
					-- Closures
					"checkcaller",
					"clonefunction",
					"getfunctionhash",
					"hookfunction",
					"hookmetamethod",
					"iscclosure",
					"isexecutorclosure",
					"islclosure",
					"isnewcclosure",
					"isfunctionhooked",
					"isourthread",
					"loadstring",
					"newcclosure",
					"newlclosure",
					"restorefunction",
					"setstackhidden",

					-- Debug
					"debug.getcallstack",
					"debug.getconstant",
					"debug.getconstants",
					"debug.getinfo",
					"debug.getproto",
					"debug.getprotos",
					"debug.getregistry",
					"debug.getsafeenv",
					"debug.getstack",
					"debug.getupvalue",
					"debug.getupvalues",
					"debug.isvalidlevel",
					"debug.setconstant",
					"debug.setinfo",
					"debug.setname",
					"debug.setsafeenv",
					"debug.setstack",
					"debug.setupvalue",

					-- Drawing
					"Drawing",
					"Drawing.Fonts",
					"Drawing.new",
					"DrawingImmediate.GetPaint",
					"DrawingImmediate.Line",
					"DrawingImmediate.Circle",
					"DrawingImmediate.FilledCircle",
					"DrawingImmediate.Triangle",
					"DrawingImmediate.FilledTriangle",
					"DrawingImmediate.Rectangle",
					"DrawingImmediate.FilledRectangle",
					"DrawingImmediate.Quad",
					"DrawingImmediate.FilledQuad",
					"DrawingImmediate.Text",
					"DrawingImmediate.OutlinedText",
					"cleardrawcache",
					"getrenderproperty",
					"isrenderobj",
					"setrenderproperty",

					-- Encoding and cryptography
					"base64decode",
					"base64encode",
					"lz4compress",
					"lz4decompress",
					"crypt.base64decode",
					"crypt.base64encode",
					"crypt.decrypt",
					"crypt.encrypt",
					"crypt.generatebytes",
					"crypt.generatekey",
					"crypt.hash",
					"crypt.hmac",
					"crypt.lz4compress",
					"crypt.lz4decompress",
					"crypt.random",

					-- Environment
					"filtergc",
					"getactors",
					"getactorthreads",
					"getdeletedactors",
					"getgc",
					"getgenv",
					"getreg",
					"getrenv",
					"gettenv",
					"is_parallel",
					"run_on_actor",
					"run_on_thread",
					"create_comm_channel",
					"get_comm_channel",

					-- Filesystem
					"appendfile",
					"delfile",
					"delfolder",
					"dofile",
					"getcustomasset",
					"isfile",
					"isfolder",
					"listfiles",
					"loadfile",
					"makefolder",
					"readfile",
					"writefile",

					-- Input
					"isrbxactive",
					"keypress",
					"keyrelease",
					"keytap",
					"mouse1click",
					"mouse1press",
					"mouse1release",
					"mouse2click",
					"mouse2press",
					"mouse2release",
					"mousemoveabs",
					"mousemoverel",
					"mousescroll",

					-- Instances and cache
					"cache.invalidate",
					"cache.iscached",
					"cache.replace",
					"cloneref",
					"compareinstances",
					"fireclickdetector",
					"fireproximityprompt",
					"firetouchinterest",
					"getcallbackvalue",
					"gethui",
					"getinstances",
					"getnilinstances",
					"getproximitypromptduration",
					"getrendersteppedlist",
					"getsimulationradius",
					"isnetworkowner",
					"setproximitypromptduration",
					"setsimulationradius",

					-- Signals and connections
					"cansignalreplicate",
					"firesignal",
					"getconnection",
					"getconnections",
					"getsignalarguments",
					"getsignalargumentsinfo",
					"getsignalwhitelist",
					"replicatesignal",

					-- Console
					"rconsoleclear",
					"rconsolecreate",
					"rconsoledestroy",
					"rconsoleerror",
					"rconsoleinfo",
					"rconsoleinput",
					"rconsoleprint",
					"rconsolesettitle",
					"rconsolewarn",

					-- Metatable
					"getnamecallmethod",
					"getrawmetatable",
					"isreadonly",
					"makereadonly",
					"makewritable",
					"setnamecallmethod",
					"setrawmetatable",
					"setreadonly",

					-- Miscellaneous and HTTP
					"clearteleportqueue",
					"getfpscap",
					"gethwid",
					"getfflag",
					"getfflagtype",
					"getobjects",
					"httpget",
					"identifyexecutor",
					"messagebox",
					"queue_on_teleport",
					"queueonteleport",
					"request",
					"http.request",
					"http_request",
					"saveinstance",
					"setclipboard",
					"setfpscap",
					"setfflag",
					"setrbxclipboard",

					-- Reflection and scripts
					"getbspval",
					"getcallingscript",
					"gethiddenproperties",
					"gethiddenproperty",
					"getloadedmodules",
					"getpcd",
					"getproperties",
					"getrunningscripts",
					"getscriptbytecode",
					"getscriptclosure",
					"getscriptfromthread",
					"getscripthash",
					"getscripts",
					"getscriptthread",
					"getsenv",
					"getthreadidentity",
					"isscriptable",
					"sethiddenproperty",
					"setscriptable",
					"setthreadidentity",

					-- Bytecode and regular expressions
					"decompile",
					"dumpbytecode",
					"Regex.Escape",
					"Regex.new",

					-- Optional executor-specific libraries
					"oth.get_original_thread",
					"oth.get_root_callback",
					"oth.hook",
					"oth.is_hook_thread",
					"oth.unhook",
					"PsmSignal.new",
					"raknet.add_send_hook",
					"raknet.remove_send_hook",
					"raknet.add_receive_hook",
					"raknet.remove_receive_hook",
					"raknet.send",
					"WebSocket",
					"WebSocket.connect",
				}

				local executorContainers = {
					Drawing = true,
					["Drawing.Fonts"] = true,
					WebSocket = true,
				}

				Internal.executorMethods = executorMethods
				Internal.executorContainers = executorContainers

				function ScriptAPI.GetMethod(methodName)
					if type(methodName) ~= "string" then
						return nil
					end

					local cached = Internal.GetCachedMethod(methodName)
					if cached ~= nil then
						return cached
					end

					local resolved = Internal.resolveEnvPath(env, methodName)

					if type(resolved) == "function" then
						Internal.CacheMethod(methodName, resolved)
						return resolved
					end

					return nil
				end
			end
		end
		function __SCRIPTAPI_MODULES.e()
			local v = __SCRIPTAPI_MODULES.cache.e
			if not v then
				v = { c = __modImpl() }
				__SCRIPTAPI_MODULES.cache.e = v
			end
			return v.c
		end
	end
	do
		local function __modImpl()
			return function(ScriptAPI, Internal)
				Internal.logHistory = {}

				function Internal.stringify(value)
					local success, result = pcall(function()
						return tostring(value)
					end)

					if success and type(result) == "string" then
						return result
					end

					return "<unable to convert value to string>"
				end

				function Internal.getLogTimestamp()
					local success, result = pcall(function()
						return DateTime.now():FormatLocalTime("YYYY-MM-DD HH:mm:ss", "en-us")
					end)

					if success then
						return result
					end

					return tostring(os.clock())
				end

				function Internal.ensureLogDirectory(filePath)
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

				function Internal.writeLogToFile(line)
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
					local existingContent = nil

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

				function ScriptAPI.Log(message, level)
					local logLevel = level or "INFO"
					local messageText = Internal.stringify(message)
					local formattedLog =
						string.format("[%s] [ScriptAPI] [%s] %s", Internal.getLogTimestamp(), logLevel, messageText)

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

				function ScriptAPI.Info(message)
					return ScriptAPI.Log(message, "INFO")
				end

				function ScriptAPI.Debug(message)
					return ScriptAPI.Log(message, "DEBUG")
				end

				function ScriptAPI.Warn(message)
					return ScriptAPI.Log(message, "WARN")
				end

				function ScriptAPI.Error(message)
					return ScriptAPI.Log(message, "ERROR")
				end

				function ScriptAPI.GetLogs()
					local copy = table.create(#Internal.logHistory)

					for index, entry in ipairs(Internal.logHistory) do
						copy[index] = entry
					end

					return copy
				end

				function ScriptAPI.GetLogPath()
					return ScriptAPI.Config.LOG_FILE_PATH
				end

				function ScriptAPI.ClearLogs(deleteFile)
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
		end
		function __SCRIPTAPI_MODULES.f()
			local v = __SCRIPTAPI_MODULES.cache.f
			if not v then
				v = { c = __modImpl() }
				__SCRIPTAPI_MODULES.cache.f = v
			end
			return v.c
		end
	end
	do
		local function __modImpl()
			const Types = __SCRIPTAPI_MODULES.a()

			return function(ScriptAPI, Internal, env)
				local SIGNAL_LIBRARY_URL =
					"https://raw.githubusercontent.com/Sleitnick/RbxUtil/refs/heads/main/modules/signal/init.luau"

				function Internal.isSignalLibrary(candidate)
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

				function Internal.fetchSignalSource(url)
					local gameObject = game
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

				function Internal.loadSignalLibrary()
					local existingSignal = nil

					local envSuccess, envSignal = pcall(function()
						return env.Signal
					end)

					if envSuccess and Internal.isSignalLibrary(envSignal) then
						existingSignal = envSignal
					else
						local globalSuccess, globalSignal = pcall(function()
							return _G.Signal
						end)

						if globalSuccess and Internal.isSignalLibrary(globalSignal) then
							existingSignal = globalSignal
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

					return loadedSignalLibrary, nil
				end

				local signalLibrary, signalLoadError = Internal.loadSignalLibrary()

				ScriptAPI.Signal = signalLibrary
				ScriptAPI.SignalLoadError = signalLoadError

				if signalLibrary == nil then
					ScriptAPI.Warn("Signal library unavailable: " .. Internal.stringify(signalLoadError))
				end
			end
		end
		function __SCRIPTAPI_MODULES.g()
			local v = __SCRIPTAPI_MODULES.cache.g
			if not v then
				v = { c = __modImpl() }
				__SCRIPTAPI_MODULES.cache.g = v
			end
			return v.c
		end
	end
	do
		local function __modImpl()
			const Types = __SCRIPTAPI_MODULES.a()

			return function(ScriptAPI, Internal, env)
				function ScriptAPI.ExecutorHas(methodName)
					local resolved = Internal.resolveEnvPath(env, methodName)

					if Internal.executorContainers[methodName] == true then
						local resolvedType = typeof(resolved)
						return resolvedType == "table" or resolvedType == "userdata"
					end

					return type(resolved) == "function"
				end

				function ScriptAPI.GetCapabilities()
					local report = {}

					for _, methodName in ipairs(Internal.executorMethods) do
						report[methodName] = ScriptAPI.ExecutorHas(methodName)
					end

					return report
				end

				function ScriptAPI.GetCapabilitySummary()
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

				function ScriptAPI.GetMissingCapabilities()
					local missing = {}
					local capabilities = ScriptAPI.GetCapabilities()

					for _, methodName in ipairs(Internal.executorMethods) do
						if not capabilities[methodName] then
							table.insert(missing, methodName)
						end
					end

					table.sort(missing)
					return missing
				end
			end
		end
		function __SCRIPTAPI_MODULES.h()
			local v = __SCRIPTAPI_MODULES.cache.h
			if not v then
				v = { c = __modImpl() }
				__SCRIPTAPI_MODULES.cache.h = v
			end
			return v.c
		end
	end
	do
		local function __modImpl()
			return function(ScriptAPI)
				function ScriptAPI.IdentifyExecutor()
					local identify = ScriptAPI.GetMethod("identifyexecutor")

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
			end
		end
		function __SCRIPTAPI_MODULES.i()
			local v = __SCRIPTAPI_MODULES.cache.i
			if not v then
				v = { c = __modImpl() }
				__SCRIPTAPI_MODULES.cache.i = v
			end
			return v.c
		end
	end
	do
		local function __modImpl()
			return function(ScriptAPI, Internal, env)
				do
					local getConnections = Internal.resolveEnvPath(env, "getconnections")

					if type(getConnections) == "function" then
						Internal.CacheMethod("getconnections", getConnections)
					end
				end

				function Internal.getConnectionInactiveState(connection)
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

				function Internal.tryDisableConnection(connection)
					if connection == nil then
						return false
					end

					local connectionType = typeof(connection)
					if
						connectionType ~= "RBXScriptConnection"
						and type(connection) ~= "table"
						and type(connection) ~= "userdata"
					then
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

				function ScriptAPI.DisableConnections(signal)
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

				function Internal.DisableConsoleLogDetections()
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
						local serviceObject = service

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
		end
		function __SCRIPTAPI_MODULES.j()
			local v = __SCRIPTAPI_MODULES.cache.j
			if not v then
				v = { c = __modImpl() }
				__SCRIPTAPI_MODULES.cache.j = v
			end
			return v.c
		end
	end
end

-- ScriptAPI entry point.
-- All feature modules return an initializer function. This keeps module loading
-- free of side effects and lets the bundler combine everything into one file.

local Types = __SCRIPTAPI_MODULES.a()

local env = (getgenv and getgenv()) or _G

local Internal = {
	internalCache = {},
	publicCache = {},
	logHistory = {},
}

local ScriptAPI = {}

local InitializeEnvironment = __SCRIPTAPI_MODULES.b()
local InitializeCache = __SCRIPTAPI_MODULES.c()
local InitializeConfiguration = __SCRIPTAPI_MODULES.d()
local InitializeMethods = __SCRIPTAPI_MODULES.e()
local InitializeLogging = __SCRIPTAPI_MODULES.f()
local InitializeSignalLibrary = __SCRIPTAPI_MODULES.g()
local InitializeCapabilities = __SCRIPTAPI_MODULES.h()
local InitializeIdentification = __SCRIPTAPI_MODULES.i()
local InitializeConnections = __SCRIPTAPI_MODULES.j()

-- Core dependencies must be initialized before feature modules use them.
InitializeEnvironment(ScriptAPI, Internal, env)
InitializeCache(ScriptAPI, Internal)
InitializeConfiguration(ScriptAPI, Internal)
InitializeMethods(ScriptAPI, Internal, env)
InitializeLogging(ScriptAPI, Internal)
InitializeSignalLibrary(ScriptAPI, Internal, env)
InitializeCapabilities(ScriptAPI, Internal, env)
InitializeIdentification(ScriptAPI)
InitializeConnections(ScriptAPI, Internal, env)

return ScriptAPI
