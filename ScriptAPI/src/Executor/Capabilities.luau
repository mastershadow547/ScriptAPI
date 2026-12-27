--!strict
const Types = require("../Types")
type ExecutorCapabilityName = Types.ExecutorCapabilityName

return function(ScriptAPI: any, Internal: any, env: any)
	function ScriptAPI.ExecutorHas(methodName: ExecutorCapabilityName): boolean
		local resolved = Internal.resolveEnvPath(env, methodName)

		if Internal.executorContainers[methodName] == true then
			local resolvedType = typeof(resolved)
			return resolvedType == "table" or resolvedType == "userdata"
		end

		return type(resolved) == "function"
	end

	function ScriptAPI.GetCapabilities(): Types.CapabilityReport
		local report: Types.CapabilityReport = {}

		for _, methodName in ipairs(Internal.executorMethods) do
			report[methodName] = ScriptAPI.ExecutorHas(methodName)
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

	function ScriptAPI.GetMissingCapabilities(): { ExecutorCapabilityName }
		local missing: { ExecutorCapabilityName } = {}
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
