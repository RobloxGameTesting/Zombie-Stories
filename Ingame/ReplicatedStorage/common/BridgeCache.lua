local common = game.ReplicatedStorage.common
local BridgeNet2 = require(common:WaitForChild("BridgeNet2"))

local BridgeCache = { _cache = {} }

function BridgeCache.GetBridge(key: string)
	local entry = BridgeCache._cache[key]
	if entry then
		return entry
	end
	local referenceBridge = BridgeNet2.ReferenceBridge(key)
	BridgeCache._cache[key] = referenceBridge
	return referenceBridge
end

function BridgeCache.ReferenceBridge(p: string)
	return BridgeNet2.ReferenceBridge(p)
end

return BridgeCache