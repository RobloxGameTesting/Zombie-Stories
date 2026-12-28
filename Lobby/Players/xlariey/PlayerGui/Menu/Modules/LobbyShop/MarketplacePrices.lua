local MarketplaceService = game:GetService("MarketplaceService")

local MarketplacePrices = {}
local NumberFormatting = require(script.Parent.NumberFormatting)

local cacheEntries = {}

local function getInfoType(data) -- 1 equivalent call inferred from this helper
	if
		data.IsDeveloperProduct
		or data.ProductType == "DeveloperProduct"
		or data.Type == "ZBucks"
		or data.Type == "Revive"
	then
		return Enum.InfoType.Product
	end
	return Enum.InfoType.GamePass
end

local function getCacheEntry(p, p2)
	local text = p2.Name .. ":" .. tostring(p)
	local cacheEntry = cacheEntries[text]
	if not cacheEntry then
		cacheEntry = {
			status = "loading",
			listeners = {},
		}
		cacheEntries[text] = cacheEntry

		task.spawn(function()
			local success, result = pcall(function()
				return MarketplaceService:GetProductInfoAsync(p, p2)
			end)

			if success and type(result) == "table" and result.IsForSale ~= false and tonumber(result.PriceInRobux) then
				cacheEntry.status = "ready"
				cacheEntry.text = NumberFormatting.Robux(result.PriceInRobux)
			elseif success and type(result) == "table" and result.IsForSale == false then
				cacheEntry.status = "off_sale"
				cacheEntry.text = "OFF SALE"
			else
				cacheEntry.status = "unavailable"
				cacheEntry.text = "UNAVAILABLE"
				warn(
					string.format(
						"LobbyShop could not load Marketplace price for %s %d: %s",
						p2.Name,
						p,
						tostring(result)
					)
				)
			end

			for _, listener in ipairs(cacheEntry.listeners) do
				listener(cacheEntry.text)
			end
			table.clear(cacheEntry.listeners)
			if cacheEntry.status == "unavailable" and cacheEntries[text] == cacheEntry then
				cacheEntries[text] = nil
			end
		end)
	end
	return cacheEntry
end

function MarketplacePrices.Observe(scope, data)
	local productId = tonumber(data and data.ProductId)
	if not productId or data.Currency ~= "Robux" then
		return nil
	end

	local value = scope:Value("LOADING...")
	local flag = true
	table.insert(scope, function()
		flag = false
	end)

	local cacheEntry = getCacheEntry(productId, getInfoType(data)) -- inferred equivalent call
	if cacheEntry.status == "loading" then
		table.insert(cacheEntry.listeners, function(p)
			if flag then
				value:set(p)
			end
		end)
	else
		value:set(cacheEntry.text)
	end

	return value
end

function MarketplacePrices.Resolve(p, listener)
	p = tonumber(p)
	if not p then
		listener("UNAVAILABLE")
		return
	end
	local cacheEntry = getCacheEntry(p, Enum.InfoType.Product)
	if cacheEntry.status == "loading" then
		table.insert(cacheEntry.listeners, listener)
	else
		listener(cacheEntry.text)
	end
end

return MarketplacePrices