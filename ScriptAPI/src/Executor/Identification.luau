--!strict

return function(ScriptAPI: any)
	function ScriptAPI.IdentifyExecutor(): (string?, string?)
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
