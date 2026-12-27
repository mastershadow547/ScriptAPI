--!strict

return function(ScriptAPI: any, Internal: any)
	Internal.internalCache = {}
	Internal.publicCache = {}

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

		return Internal.storeInCache(Internal.internalCache, key, method)
	end

	function Internal.GetCachedMethod(key: string): ((...any) -> ...any)?
		local cached = Internal.internalCache[key]

		if type(cached) == "function" then
			return cached
		end

		return nil
	end

	function Internal.CacheValue(key: string, value: any): boolean
		return Internal.storeInCache(Internal.internalCache, key, value)
	end

	function ScriptAPI.CacheMethod(key: string, method: any): boolean
		if type(method) ~= "function" then
			return false
		end

		return Internal.storeInCache(Internal.publicCache, key, method)
	end

	function ScriptAPI.CacheValue(key: string, value: any): boolean
		return Internal.storeInCache(Internal.publicCache, key, value)
	end

	function ScriptAPI.GetCached(key: string): any
		if type(key) ~= "string" then
			return nil
		end

		return Internal.publicCache[key]
	end

	function ScriptAPI.ClearCached(key: string?): ()
		if key == nil then
			table.clear(Internal.publicCache)
			return
		end

		if type(key) == "string" then
			Internal.publicCache[key] = nil
		end
	end

	function ScriptAPI.GetCacheSize(): (number, number)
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
