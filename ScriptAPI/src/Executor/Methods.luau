--!strict
const Types = require("../Types")
type ExecutorMethods = Types.ExecutorMethods
type ExecutorCapabilityName = Types.ExecutorCapabilityName

return function(ScriptAPI: any, Internal: any, env: any)
	local executorMethods: { ExecutorCapabilityName } = {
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

	function ScriptAPI.GetMethod(methodName: ExecutorMethods): Types.AnyFunction?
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
