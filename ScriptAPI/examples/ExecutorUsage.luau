--!strict

-- Development-time type import for editor autocomplete.
const Types = require("../src/Types")
type ScriptAPIType = Types.ScriptAPI
type DamageSignalType = Types.Signal<number, string>

local ScriptAPI = loadstring(game:HttpGet("https://raw.githubusercontent.com/USERNAME/REPOSITORY/main/dist/ScriptAPI.lua"))() :: ScriptAPIType

-- ScriptAPI 

ScriptAPI.Info("ScriptAPI loaded")

local CheckCaller = ScriptAPI.GetMethod("checkcaller")
if CheckCaller then
	print("Running on executor:", CheckCaller())
end

local RequestMethod: ((options: Types.HttpRequestOptions) -> Types.HttpResponse)? = ScriptAPI.GetMethod("request")
print("HTTP request available:", RequestMethod ~= nil)

local Available, Total = ScriptAPI.GetCapabilitySummary()

print(string.format(
	"Available capabilities: %d/%d",
	Available,
	Total
))

-- Signal library
local SignalLibrary = assert(
	ScriptAPI.Signal,
	ScriptAPI.SignalLoadError or "Signal library failed to load"
)

-- Provide the event argument types for callback and Fire autocomplete.
local DamageSignal: DamageSignalType = SignalLibrary.new()

-- Connect
local Connection = DamageSignal:Connect(function(Damage: number, Source: string)
	print("Damage:", Damage)
	print("Source:", Source)
end)

DamageSignal:Fire(2, "f")

-- Fire
DamageSignal:Fire(25, "Sword")

-- Once
DamageSignal:Once(function(Damage, Source)
	print("One-time damage:", Damage, Source)
end)

-- FireDeferred
DamageSignal:FireDeferred(50, "Explosion")

-- GetConnections
local Connections = DamageSignal:GetConnections()

print("Connection count:", #Connections)

-- Disconnect
Connection:Disconnect()

-- Wrap an existing RBXScriptSignal
local ChildAddedSignal: Types.Signal<Instance> = SignalLibrary.Wrap(workspace.ChildAdded)

ChildAddedSignal:Connect(function(Child)
	print("New child:", Child.Name)
end)

-- Cleanup
DamageSignal:Destroy()
ChildAddedSignal:Destroy()