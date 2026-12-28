local MarketplaceService = game:GetService("MarketplaceService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local dict = {}

local function resolveAssetPath(text: string)
	local parts = string.split(text, "/")
	local success, result = pcall(function()
		return require(ReplicatedStorage.common:FindFirstChild("Assets", true):FindFirstChild("assets"))
	end)
	if not success or not result then return nil end

	local images = result.Images
	for _, part in parts do
		if type(images) ~= "table" then return nil end
		images = images[part]
	end

	return if type(images) == "string" then images else nil
end

return function(text)
	local text2 = string.match(text, "^asset://(.+)$")
	if text2 then
		local entry = dict[text2]
		if entry then return entry end

		local assetPath = resolveAssetPath(text2)
		if assetPath then
			dict[text2] = assetPath
			return assetPath
		end
		return "rbxassetid://6266306999"
	end

	local assetId = string.match(text, "%d+")
	local number = tonumber(assetId)

	local v = dict[assetId]
	if v then
		return v
	end

	local productInfo
	local success, result = pcall(function()
		productInfo = MarketplaceService:GetProductInfo(assetId, Enum.InfoType.Asset)

		if productInfo.AssetTypeId == 1 then
			v = "rbxassetid://" .. assetId
			dict[assetId] = v
			return v
		end
		if productInfo.AssetTypeId == 13 then
			local id = productInfo.Creator.Id
			for i = 0, 50 do
				local productInfo2 = MarketplaceService:GetProductInfo(number - i, Enum.InfoType.Asset)

				if productInfo2.AssetTypeId == 1 and productInfo2.Creator.Id == id then
					v = "rbxassetid://" .. number - i
					dict[assetId] = v
					return v
				end

				local entry = dict[assetId]
				if entry then
					return entry
				end
			end

			v = "rbxthumb://type=Asset&id=" .. assetId .. "&w=420&h=420"
			dict[assetId] = v
			return v
		end

		return "rbxassetid://6266306999"
	end)

	if not success then
		return "rbxthumb://type=Asset&id=" .. assetId .. "&w=420&h=420"
	end

	return result
end