local EventShop = {}

local ItemData = require(game.ReplicatedStorage.common:WaitForChild("ItemData"))
function commaFormatNumber(price)
	local match, match2, match3 = tostring(price):match("(%-?%d?)(%d*)(%.?.*)")
	return match .. match2:reverse():gsub("(%d%d%d)", "%1,"):reverse() .. match3
end

function EventShop.Setup(p, p2, callback, object, object2, callback2, callback3, callback4, callback5, callback6)
	local mainMenu = p.Event:WaitForChild("MainMenu")
	local result = callback(mainMenu)
	result:connect(function()
		if _G.MenuDebounce == true then return end
		p2.button:Play()
		object2:Open()
		object:Close()
	end)

	local innerItemsScrollingFrame = p.Event
		:WaitForChild("EventFrame")
		:WaitForChild("InnerFrame")
		:WaitForChild("ItemsFrame")
		:WaitForChild("Items")
		:WaitForChild("ItemsScrollingFrame")
		:WaitForChild("InnerItemsScrollingFrame")
	local itemButton1 = innerItemsScrollingFrame:WaitForChild("ItemButton1")

	local list = {
		"1282",
		"1283",
		"1284",
		"1285",
		"1286",
	}

	local list2 = {}

	for i, item in list do
		if i > 1 then
			local itemButton1Clone = itemButton1:Clone()
			itemButton1Clone.Parent = innerItemsScrollingFrame
			table.insert(list2, { item, itemButton1Clone })
		else
			table.insert(list2, { item, itemButton1 })
		end
	end

	for _, list3 in pairs(list2) do
		local v, instance = unpack(list3)
		callback2(v, instance:WaitForChild("ViewportFrame"))

		local rarity = ItemData.List[v].Rarity
		local price = ItemData.List[v].Price
		instance:WaitForChild("NameLabel").Text = ItemData.List[v].Name
		instance:WaitForChild("PriceLabel").Text = commaFormatNumber(price) .. " Z$"
		instance.NameLabel.TextColor3 = ItemData.RarityColors[rarity].Main
		instance.ImageColor3 = ItemData.RarityColors[rarity].Main
		instance:WaitForChild("Fill").ImageColor3 = ItemData.RarityColors[rarity].Back

		local model = instance:WaitForChild("ViewportFrame"):FindFirstChildOfClass("Model")
		if model then model:Destroy() end

		local v2, _, fn = callback2(v, instance:WaitForChild("ViewportFrame"))
		local heartbeatConnection
		heartbeatConnection = game:GetService("RunService").Heartbeat:Connect(function()
			if not v2.Parent then
				heartbeatConnection:Disconnect()
				fn()
			end
		end)

		local v3, _, v4, v5 = callback(instance)

		v3:connect(function()
			callback3(instance, v)
		end)

		local result2
		v4:Connect(function()
			callback4(v)
			result2 = callback5()
		end)
		v5:Connect(function()
			callback6(result2)
		end)
	end
end

return EventShop