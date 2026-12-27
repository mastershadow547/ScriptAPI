--!strict

-- Shared public types for ScriptAPI.
-- This file is intended for development-time type checking.

export type AnyFunction = (...any) -> ...any
export type AnyTable = { [any]: any }
export type ExecutorEnvironment = { [string]: any }

export type HttpRequestOptions = {
	Url: string,
	Method: "GET" | "HEAD" | "POST" | "PUT" | "DELETE" | "OPTIONS" | "PATCH",
	Body: string?,
	Headers: { [string]: string }?,
}

export type HttpResponse = {
	Success: boolean,
	Body: string,
	StatusCode: number,
	StatusMessage: string,
	Headers: { [string]: string },
}

export type DebugInfo = {
	source: string?,
	short_src: string?,
	func: AnyFunction?,
	what: string?,
	currentline: number?,
	linedefined: number?,
	name: string?,
	nups: number?,
	numparams: number?,
	is_vararg: number?,
}

export type ExecutorConnection = {
	Enabled: boolean?,
	Connected: boolean?,
	ForeignState: boolean?,
	LuaConnection: boolean?,
	Function: AnyFunction?,
	Thread: thread?,
	Fire: ((self: ExecutorConnection, ...any) -> ())?,
	Defer: ((self: ExecutorConnection, ...any) -> ())?,
	Disconnect: ((self: ExecutorConnection) -> ())?,
	Disable: ((self: ExecutorConnection) -> ())?,
	Enable: ((self: ExecutorConnection) -> ())?,
}

export type DrawingKind = "Line" | "Text" | "Image" | "Circle" | "Square" | "Quad" | "Triangle"

export type DrawingObject = {
	Visible: boolean?,
	ZIndex: number?,
	Transparency: number?,
	Color: Color3?,
	From: Vector2?,
	To: Vector2?,
	Thickness: number?,
	Text: string?,
	TextBounds: Vector2?,
	Font: number?,
	Size: Vector2?,
	Position: Vector2?,
	Center: boolean?,
	Outline: boolean?,
	OutlineColor: Color3?,
	Data: string?,
	Rounding: number?,
	NumSides: number?,
	Radius: number?,
	Filled: boolean?,
	PointA: Vector2?,
	PointB: Vector2?,
	PointC: Vector2?,
	PointD: Vector2?,
	Destroy: (self: DrawingObject) -> (),
}

export type DrawingNamespace = {
	new: (kind: DrawingKind) -> DrawingObject,
	Fonts: { [string]: number },
}

export type WebSocketConnection = {
	OnMessage: RBXScriptSignal,
	OnClose: RBXScriptSignal,
	Send: (self: WebSocketConnection, message: string) -> (),
	Close: (self: WebSocketConnection) -> (),
}

export type WebSocketNamespace = {
	connect: (url: string) -> WebSocketConnection,
}

export type FunctionFilterOptions = {
	Name: string?,
	IgnoreExecutor: boolean?,
	Hash: string?,
	Constants: { string }?,
	Upvalues: { any }?,
}

export type TableFilterOptions = {
	Keys: { any }?,
	Values: { any }?,
	KeyValuePairs: AnyTable?,
	Metatable: AnyTable?,
}

export type ExecutorMethodMap = {
	-- Closures
	checkcaller: () -> boolean,
	clonefunction: <T>(func: T) -> T,
	getfunctionhash: (func: AnyFunction) -> string,
	hookfunction: <T>(func: T, hook: AnyFunction) -> T,
	hookmetamethod: (object: unknown, method: string, hook: AnyFunction) -> AnyFunction,
	iscclosure: (func: AnyFunction) -> boolean,
	isexecutorclosure: (func: AnyFunction) -> boolean,
	islclosure: (func: AnyFunction) -> boolean,
	isnewcclosure: (func: AnyFunction) -> boolean,
	isfunctionhooked: (func: AnyFunction) -> boolean,
	isourthread: (thread: thread) -> boolean,
	loadstring: (source: string, chunkname: string?) -> (AnyFunction?, string?),
	newcclosure: <T>(func: T, name: string?) -> T,
	newlclosure: <T>(func: T, name: string?) -> T,
	restorefunction: (func: AnyFunction) -> AnyFunction?,
	setstackhidden: (func: AnyFunction | number, hidden: boolean) -> (),

	-- Debug
	["debug.getcallstack"]: (offset: number) -> AnyTable,
	["debug.getconstant"]: (func: AnyFunction | number, index: number) -> any,
	["debug.getconstants"]: (func: AnyFunction | number) -> { any },
	["debug.getinfo"]: (func: AnyFunction | number, what: string?) -> DebugInfo,
	["debug.getproto"]: (func: AnyFunction | number, index: number, active: boolean?) -> AnyFunction | { AnyFunction },
	["debug.getprotos"]: (func: AnyFunction | number) -> { AnyFunction },
	["debug.getregistry"]: () -> AnyTable,
	["debug.getsafeenv"]: (object: AnyFunction | AnyTable | thread) -> boolean,
	["debug.getstack"]: (level: number, index: number?) -> any | { any },
	["debug.getupvalue"]: (func: AnyFunction | number, index: number) -> any,
	["debug.getupvalues"]: (func: AnyFunction | number) -> { any },
	["debug.isvalidlevel"]: (level: number) -> boolean,
	["debug.setconstant"]: (func: AnyFunction | number, index: number, value: any) -> (),
	["debug.setinfo"]: (func: AnyFunction, info: AnyTable) -> (),
	["debug.setname"]: (func: AnyFunction | number, name: string) -> (),
	["debug.setsafeenv"]: (func: AnyFunction | AnyTable | thread | boolean, safe: boolean?) -> (),
	["debug.setstack"]: (level: number, index: number, value: any) -> (),
	["debug.setupvalue"]: (func: AnyFunction | number, index: number, value: any) -> (),

	-- Drawing
	["Drawing.new"]: (kind: DrawingKind) -> DrawingObject,
	["WebSocket.connect"]: (url: string) -> WebSocketConnection,
	["DrawingImmediate.GetPaint"]: (zIndex: number) -> AnyTable,
	["DrawingImmediate.Line"]: (from: Vector2, to: Vector2, color: Color3, opacity: number, thickness: number) -> (),
	["DrawingImmediate.Circle"]: (
		center: Vector2,
		radius: number,
		color: Color3,
		opacity: number,
		sides: number,
		thickness: number
	) -> (),
	["DrawingImmediate.FilledCircle"]: (
		center: Vector2,
		radius: number,
		color: Color3,
		sides: number,
		opacity: number
	) -> (),
	["DrawingImmediate.Triangle"]: (
		pointA: Vector2,
		pointB: Vector2,
		pointC: Vector2,
		color: Color3,
		opacity: number,
		thickness: number
	) -> (),
	["DrawingImmediate.FilledTriangle"]: (
		pointA: Vector2,
		pointB: Vector2,
		pointC: Vector2,
		color: Color3,
		opacity: number
	) -> (),
	["DrawingImmediate.Rectangle"]: (
		topLeft: Vector2,
		size: Vector2,
		color: Color3,
		opacity: number,
		rounding: number,
		thickness: number
	) -> (),
	["DrawingImmediate.FilledRectangle"]: (
		topLeft: Vector2,
		size: Vector2,
		color: Color3,
		opacity: number,
		rounding: number
	) -> (),
	["DrawingImmediate.Quad"]: (
		pointA: Vector2,
		pointB: Vector2,
		pointC: Vector2,
		pointD: Vector2,
		color: Color3,
		opacity: number,
		thickness: number
	) -> (),
	["DrawingImmediate.FilledQuad"]: (
		pointA: Vector2,
		pointB: Vector2,
		pointC: Vector2,
		pointD: Vector2,
		color: Color3,
		opacity: number
	) -> (),
	["DrawingImmediate.Text"]: (
		position: Vector2,
		font: number,
		fontSize: number,
		color: Color3,
		opacity: number,
		text: string,
		center: boolean
	) -> (),
	["DrawingImmediate.OutlinedText"]: AnyFunction,
	cleardrawcache: () -> (),
	getrenderproperty: (drawing: DrawingObject, property: string) -> any,
	isrenderobj: (object: any) -> boolean,
	setrenderproperty: (drawing: DrawingObject, property: string, value: any) -> (),

	-- Encoding and cryptography
	base64decode: (data: string) -> string,
	base64encode: (data: string) -> string,
	lz4compress: (data: string) -> string,
	lz4decompress: (data: string, originalLength: number?) -> string,
	["crypt.base64decode"]: (data: string) -> string,
	["crypt.base64encode"]: (data: string) -> string,
	["crypt.decrypt"]: (data: string, key: string, iv: string, mode: string) -> string,
	["crypt.encrypt"]: (data: string, key: string, iv: string?, mode: string?) -> (string, string),
	["crypt.generatebytes"]: (amount: number) -> string,
	["crypt.generatekey"]: (keyLength: number?) -> string,
	["crypt.hash"]: (data: string, algorithm: string) -> string,
	["crypt.hmac"]: (key: string, data: string, algorithm: string) -> string,
	["crypt.lz4compress"]: (data: string) -> string,
	["crypt.lz4decompress"]: (data: string, originalLength: number) -> string,
	["crypt.random"]: (amount: number) -> string,

	-- Environment and garbage collection
	filtergc: (
		filterType: string,
		filterOptions: FunctionFilterOptions | TableFilterOptions,
		filterOne: boolean
	) -> { any } | any?,
	getactors: () -> { Actor },
	getactorthreads: () -> { unknown },
	getdeletedactors: () -> { Actor },
	getgc: (includeTables: boolean?) -> { any },
	getgenv: () -> ExecutorEnvironment,
	getreg: () -> AnyTable,
	getrenv: () -> ExecutorEnvironment,
	gettenv: (thread: thread?) -> AnyTable,
	is_parallel: () -> boolean,
	run_on_actor: (actor: Actor, script: string, ...any) -> (),
	run_on_thread: (thread: unknown, script: string, ...any) -> (),
	create_comm_channel: () -> (number, BindableEvent),
	get_comm_channel: (id: number) -> BindableEvent,

	-- Filesystem
	appendfile: (path: string, contents: string) -> (),
	delfile: (path: string) -> (),
	delfolder: (path: string) -> (),
	dofile: (path: string) -> (),
	getcustomasset: (path: string, noCache: boolean?) -> string,
	isfile: (path: string) -> boolean,
	isfolder: (path: string) -> boolean,
	listfiles: (path: string) -> { string },
	loadfile: (path: string, chunkname: string?) -> (AnyFunction?, string?),
	makefolder: (path: string) -> (),
	readfile: (path: string) -> string,
	writefile: (path: string, data: string) -> (),

	-- Input
	isrbxactive: () -> boolean,
	keypress: (keyCode: number) -> (),
	keyrelease: (keyCode: number) -> (),
	keytap: (keyCode: number) -> (),
	mouse1click: () -> (),
	mouse1press: () -> (),
	mouse1release: () -> (),
	mouse2click: () -> (),
	mouse2press: () -> (),
	mouse2release: () -> (),
	mousemoveabs: (x: number, y: number) -> (),
	mousemoverel: (x: number, y: number) -> (),
	mousescroll: (pixels: number) -> (),

	-- Instances
	["cache.invalidate"]: (object: Instance) -> (),
	["cache.iscached"]: (object: Instance) -> boolean,
	["cache.replace"]: (object: Instance, newObject: Instance) -> (),
	cloneref: (object: Instance) -> Instance,
	compareinstances: (a: Instance, b: Instance) -> boolean,
	fireclickdetector: (detector: ClickDetector, distance: number?, event: string?) -> (),
	fireproximityprompt: (prompt: ProximityPrompt) -> (),
	firetouchinterest: (part1: BasePart, part2: BasePart, toggle: boolean | number) -> (),
	getcallbackvalue: (object: Instance, property: string) -> AnyFunction?,
	gethui: () -> Instance,
	getinstances: () -> { Instance },
	getnilinstances: () -> { Instance },
	getproximitypromptduration: (prompt: ProximityPrompt) -> number,
	getrendersteppedlist: () -> { AnyFunction },
	getsimulationradius: () -> number,
	isnetworkowner: (object: Instance) -> boolean,
	setproximitypromptduration: (prompt: ProximityPrompt, duration: number) -> (),
	setsimulationradius: (radius: number) -> (),

	-- Connection and signal methods
	cansignalreplicate: (signal: RBXScriptSignal) -> boolean,
	firesignal: (signal: RBXScriptSignal, ...any) -> (),
	getconnection: (signal: RBXScriptSignal, index: number) -> { ExecutorConnection },
	getconnections: (signal: RBXScriptSignal) -> { ExecutorConnection },
	getsignalarguments: (signal: RBXScriptSignal) -> { string },
	getsignalargumentsinfo: (signal: RBXScriptSignal) -> { AnyTable },
	getsignalwhitelist: () -> { AnyTable },
	replicatesignal: (signal: RBXScriptSignal, ...any) -> (),

	-- Console
	rconsoleclear: () -> (),
	rconsolecreate: () -> (),
	rconsoledestroy: () -> (),
	rconsoleerror: (text: string) -> (),
	rconsoleinfo: (text: string) -> (),
	rconsoleinput: () -> string,
	rconsoleprint: (text: string) -> (),
	rconsolesettitle: (title: string) -> (),
	rconsolewarn: (text: string) -> (),

	-- Metatable
	getnamecallmethod: () -> string?,
	getrawmetatable: (object: unknown) -> AnyTable?,
	isreadonly: (object: AnyTable) -> boolean,
	makereadonly: (object: AnyTable) -> (),
	makewritable: (object: AnyTable) -> (),
	setnamecallmethod: (method: string) -> (),
	setrawmetatable: (object: unknown, metatable: AnyTable) -> AnyTable?,
	setreadonly: (object: AnyTable, readonly: boolean) -> (),

	-- Miscellaneous
	clearteleportqueue: () -> (),
	getfpscap: () -> number,
	gethwid: () -> string,
	getfflag: (flag: string) -> string,
	getfflagtype: (flag: string) -> string,
	getobjects: (asset: string) -> { Instance },
	httpget: (self: any?, url: string) -> string,
	identifyexecutor: () -> (string, string),
	messagebox: (text: string, caption: string, flags: number) -> number,
	queue_on_teleport: (code: string) -> (),
	queueonteleport: (code: string) -> (),
	request: (options: HttpRequestOptions) -> HttpResponse,
	["http.request"]: (options: HttpRequestOptions) -> HttpResponse,
	http_request: (options: HttpRequestOptions) -> HttpResponse,
	saveinstance: (object: Instance?, options: AnyTable?) -> (),
	setclipboard: (text: string) -> (),
	setfpscap: (fps: number) -> (),
	setfflag: (flag: string, value: any) -> (),
	setrbxclipboard: (text: string) -> (),

	-- Reflection and script inspection
	getbspval: (object: Instance, property: string, base64: boolean) -> string,
	getcallingscript: () -> (BaseScript | ModuleScript)?,
	gethiddenproperties: (object: Instance) -> AnyTable,
	gethiddenproperty: (object: Instance, property: string) -> (any, boolean),
	getloadedmodules: (excludeCore: boolean?) -> { ModuleScript },
	getpcd: (object: Instance) -> (string, string),
	getproperties: (object: Instance) -> AnyTable,
	getrunningscripts: () -> { BaseScript | ModuleScript },
	getscriptbytecode: (script: BaseScript | ModuleScript) -> string?,
	getscriptclosure: (script: BaseScript | ModuleScript) -> AnyFunction?,
	getscriptfromthread: (thread: thread) -> (BaseScript | ModuleScript)?,
	getscripthash: (script: BaseScript | ModuleScript) -> string?,
	getscripts: () -> { BaseScript | ModuleScript },
	getscriptthread: (script: BaseScript) -> thread?,
	getsenv: (script: BaseScript | ModuleScript) -> AnyTable?,
	getthreadidentity: () -> number,
	isscriptable: (object: Instance, property: string) -> boolean?,
	sethiddenproperty: (object: Instance, property: string, value: any) -> boolean,
	setscriptable: (object: Instance, property: string, value: boolean) -> boolean?,
	setthreadidentity: (identity: number) -> (),

	-- Bytecode and regular expressions
	decompile: (target: AnyFunction | LuaSourceContainer | string) -> string,
	dumpbytecode: (target: AnyFunction) -> string,
	["Regex.Escape"]: (contents: string) -> string,
	["Regex.new"]: (pattern: string) -> AnyTable,

	-- Other executor libraries
	["oth.get_original_thread"]: () -> thread,
	["oth.get_root_callback"]: () -> AnyFunction,
	["oth.hook"]: (target: AnyFunction, hook: AnyFunction) -> (),
	["oth.is_hook_thread"]: () -> boolean,
	["oth.unhook"]: (target: AnyFunction) -> (),
	["PsmSignal.new"]: () -> AnyTable,
	["raknet.add_send_hook"]: (callback: AnyFunction) -> (),
	["raknet.remove_send_hook"]: (callback: AnyFunction) -> (),
	["raknet.add_receive_hook"]: (callback: AnyFunction) -> (),
	["raknet.remove_receive_hook"]: (callback: AnyFunction) -> (),
	["raknet.send"]: (
		packet: buffer | AnyTable | string,
		priority: number,
		reliability: number,
		orderingChannel: number
	) -> (),
}

export type ExecutorMethods =
	| "checkcaller"
	| "clonefunction"
	| "getfunctionhash"
	| "hookfunction"
	| "hookmetamethod"
	| "iscclosure"
	| "isexecutorclosure"
	| "islclosure"
	| "isnewcclosure"
	| "isfunctionhooked"
	| "isourthread"
	| "loadstring"
	| "newcclosure"
	| "newlclosure"
	| "restorefunction"
	| "setstackhidden"
	| "debug.getcallstack"
	| "debug.getconstant"
	| "debug.getconstants"
	| "debug.getinfo"
	| "debug.getproto"
	| "debug.getprotos"
	| "debug.getregistry"
	| "debug.getsafeenv"
	| "debug.getstack"
	| "debug.getupvalue"
	| "debug.getupvalues"
	| "debug.isvalidlevel"
	| "debug.setconstant"
	| "debug.setinfo"
	| "debug.setname"
	| "debug.setsafeenv"
	| "debug.setstack"
	| "debug.setupvalue"
	| "Drawing.new"
	| "WebSocket.connect"
	| "DrawingImmediate.GetPaint"
	| "DrawingImmediate.Line"
	| "DrawingImmediate.Circle"
	| "DrawingImmediate.FilledCircle"
	| "DrawingImmediate.Triangle"
	| "DrawingImmediate.FilledTriangle"
	| "DrawingImmediate.Rectangle"
	| "DrawingImmediate.FilledRectangle"
	| "DrawingImmediate.Quad"
	| "DrawingImmediate.FilledQuad"
	| "DrawingImmediate.Text"
	| "DrawingImmediate.OutlinedText"
	| "cleardrawcache"
	| "getrenderproperty"
	| "isrenderobj"
	| "setrenderproperty"
	| "base64decode"
	| "base64encode"
	| "lz4compress"
	| "lz4decompress"
	| "crypt.base64decode"
	| "crypt.base64encode"
	| "crypt.decrypt"
	| "crypt.encrypt"
	| "crypt.generatebytes"
	| "crypt.generatekey"
	| "crypt.hash"
	| "crypt.hmac"
	| "crypt.lz4compress"
	| "crypt.lz4decompress"
	| "crypt.random"
	| "filtergc"
	| "getactors"
	| "getactorthreads"
	| "getdeletedactors"
	| "getgc"
	| "getgenv"
	| "getreg"
	| "getrenv"
	| "gettenv"
	| "is_parallel"
	| "run_on_actor"
	| "run_on_thread"
	| "create_comm_channel"
	| "get_comm_channel"
	| "appendfile"
	| "delfile"
	| "delfolder"
	| "dofile"
	| "getcustomasset"
	| "isfile"
	| "isfolder"
	| "listfiles"
	| "loadfile"
	| "makefolder"
	| "readfile"
	| "writefile"
	| "isrbxactive"
	| "keypress"
	| "keyrelease"
	| "keytap"
	| "mouse1click"
	| "mouse1press"
	| "mouse1release"
	| "mouse2click"
	| "mouse2press"
	| "mouse2release"
	| "mousemoveabs"
	| "mousemoverel"
	| "mousescroll"
	| "cache.invalidate"
	| "cache.iscached"
	| "cache.replace"
	| "cloneref"
	| "compareinstances"
	| "fireclickdetector"
	| "fireproximityprompt"
	| "firetouchinterest"
	| "getcallbackvalue"
	| "gethui"
	| "getinstances"
	| "getnilinstances"
	| "getproximitypromptduration"
	| "getrendersteppedlist"
	| "getsimulationradius"
	| "isnetworkowner"
	| "setproximitypromptduration"
	| "setsimulationradius"
	| "cansignalreplicate"
	| "firesignal"
	| "getconnection"
	| "getconnections"
	| "getsignalarguments"
	| "getsignalargumentsinfo"
	| "getsignalwhitelist"
	| "replicatesignal"
	| "rconsoleclear"
	| "rconsolecreate"
	| "rconsoledestroy"
	| "rconsoleerror"
	| "rconsoleinfo"
	| "rconsoleinput"
	| "rconsoleprint"
	| "rconsolesettitle"
	| "rconsolewarn"
	| "getnamecallmethod"
	| "getrawmetatable"
	| "isreadonly"
	| "makereadonly"
	| "makewritable"
	| "setnamecallmethod"
	| "setrawmetatable"
	| "setreadonly"
	| "clearteleportqueue"
	| "getfpscap"
	| "gethwid"
	| "getfflag"
	| "getfflagtype"
	| "getobjects"
	| "httpget"
	| "identifyexecutor"
	| "messagebox"
	| "queue_on_teleport"
	| "queueonteleport"
	| "request"
	| "http.request"
	| "http_request"
	| "saveinstance"
	| "setclipboard"
	| "setfpscap"
	| "setfflag"
	| "setrbxclipboard"
	| "getbspval"
	| "getcallingscript"
	| "gethiddenproperties"
	| "gethiddenproperty"
	| "getloadedmodules"
	| "getpcd"
	| "getproperties"
	| "getrunningscripts"
	| "getscriptbytecode"
	| "getscriptclosure"
	| "getscriptfromthread"
	| "getscripthash"
	| "getscripts"
	| "getscriptthread"
	| "getsenv"
	| "getthreadidentity"
	| "isscriptable"
	| "sethiddenproperty"
	| "setscriptable"
	| "setthreadidentity"
	| "decompile"
	| "dumpbytecode"
	| "Regex.Escape"
	| "Regex.new"
	| "oth.get_original_thread"
	| "oth.get_root_callback"
	| "oth.hook"
	| "oth.is_hook_thread"
	| "oth.unhook"
	| "PsmSignal.new"
	| "raknet.add_send_hook"
	| "raknet.remove_send_hook"
	| "raknet.add_receive_hook"
	| "raknet.remove_receive_hook"
	| "raknet.send"
export type ExecutorCapabilityName = ExecutorMethods | "Drawing" | "Drawing.Fonts" | "WebSocket"

export type GetMethodFunction =
	((methodName: "checkcaller") -> (() -> boolean)?)
	& ((methodName: "getconnections") -> ((signal: RBXScriptSignal) -> { ExecutorConnection })?)
	& ((methodName: "getgenv") -> (() -> ExecutorEnvironment)?)
	& ((methodName: "readfile") -> ((path: string) -> string)?)
	& ((methodName: "request") -> ((options: HttpRequestOptions) -> HttpResponse)?)
	& ((methodName: ExecutorMethods) -> AnyFunction?)

-- Signal types

export type Connection = {
	Disconnect: (self: Connection) -> (),
	Destroy: (self: Connection) -> (),
	Connected: boolean,
}

export type Signal<T...> = {
	Fire: (self: Signal<T...>, T...) -> (),
	FireDeferred: (self: Signal<T...>, T...) -> (),

	Connect: (self: Signal<T...>, fn: (T...) -> ()) -> Connection,
	Once: (self: Signal<T...>, fn: (T...) -> ()) -> Connection,
	ConnectOnce: (self: Signal<T...>, fn: (T...) -> ()) -> Connection,

	DisconnectAll: (self: Signal<T...>) -> (),
	GetConnections: (self: Signal<T...>) -> { Connection },

	Destroy: (self: Signal<T...>) -> (),
	Wait: (self: Signal<T...>) -> T...,
}

export type SignalLibrary = {
	new: <T...>() -> Signal<T...>,
	Wrap: <T...>(rbxScriptSignal: RBXScriptSignal) -> Signal<T...>,
	Is: (obj: any) -> boolean,
}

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
	[ExecutorCapabilityName]: boolean,
}

export type ConsoleLogDetectionResult = {
	Success: boolean,
	Disabled: number,
	Total: number,
	Error: string?,
}

-- Public shape returned by src/init.luau.
-- Keep this type in sync when adding or removing public ScriptAPI members.

export type ScriptAPI = {
	-- Configuration
	Config: CONFIG,
	SetConfig: (newConfig: PartialConfig?) -> CONFIG,
	ResetConfig: () -> CONFIG,
	ConsoleLogDetectionResult: ConsoleLogDetectionResult?,

	-- Cache
	CacheMethod: (key: string, method: any) -> boolean,
	CacheValue: (key: string, value: CacheableValue) -> boolean,
	GetCached: (key: string) -> any,
	ClearCached: (key: string?) -> (),
	GetCacheSize: () -> (number, number),

	-- Executor method resolution
	GetMethod: GetMethodFunction,
	ExecutorHas: (methodName: ExecutorCapabilityName) -> boolean,
	GetCapabilities: () -> CapabilityReport,
	GetCapabilitySummary: () -> (number, number),
	GetMissingCapabilities: () -> { ExecutorCapabilityName },
	IdentifyExecutor: () -> (string?, string?),

	-- Logging
	Log: (message: any, level: LogLevel?) -> boolean,
	Info: (message: any) -> boolean,
	Debug: (message: any) -> boolean,
	Warn: (message: any) -> boolean,
	Error: (message: any) -> boolean,
	GetLogs: () -> { string },
	GetLogPath: () -> string,
	ClearLogs: (deleteFile: boolean?) -> boolean,

	-- Signal library
	Signal: SignalLibrary?,
	SignalLoadError: string?,

	-- Connection management
	DisableConnections: (signal: RBXScriptSignal) -> (boolean, number, number),
}

return {}
