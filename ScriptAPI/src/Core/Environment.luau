--!strict

return function(_ScriptAPI: any, Internal: any, _env: any)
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
end
