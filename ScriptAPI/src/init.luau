--!strict

-- ScriptAPI entry point.
-- All feature modules return an initializer function. This keeps module loading
-- free of side effects and lets the bundler combine everything into one file.

local Types = require("@self/Types")
type ScriptAPIType = Types.ScriptAPI

local env = (getgenv and getgenv()) or _G

local Internal = {
	internalCache = {},
	publicCache = {},
	logHistory = {},
}

local ScriptAPI: ScriptAPIType = {} :: any

local InitializeEnvironment = require("@self/Core/Environment")
local InitializeCache = require("@self/Core/Cache")
local InitializeConfiguration = require("@self/Features/Configuration")
local InitializeMethods = require("@self/Executor/Methods")
local InitializeLogging = require("@self/Features/Logging")
local InitializeSignalLibrary = require("@self/Features/SignalLibrary")
local InitializeCapabilities = require("@self/Executor/Capabilities")
local InitializeIdentification = require("@self/Executor/Identification")
local InitializeConnections = require("@self/Features/Connections")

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
