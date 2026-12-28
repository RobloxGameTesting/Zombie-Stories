local RobuxStore = {}

local flag = false
local flag2 = false

local MonetizationCatalog = require(game.ReplicatedStorage.common.ZS_Shared.Data.MonetizationCatalog)
local PurchasePrompt = require(game.ReplicatedStorage.common.ZS_Shared.Util.PurchasePrompt)

function RobuxStore.Init(instance, p, object, callback, p2, p3, instance2)
	local buyZBucks = instance2:WaitForChild("BuyZBucks")
	local buyGamepasses = instance2:WaitForChild("BuyGamepasses")

	local zBuckClipFrame = instance:WaitForChild("ZBuckClipFrame")
	local zBuckFrame = zBuckClipFrame:WaitForChild("ZBuckFrame")
	local buttonFrame = zBuckFrame:WaitForChild("ButtonFrame")
	local object2 = p.new(zBuckFrame, true, "CenterFront")
	object:AddSubMenu(object2)

	local products = {
		[1] = MonetizationCatalog.GetProductForPreview("ZBucks1000"),
		[2] = MonetizationCatalog.GetProductForPreview("ZBucks3300"),
		[3] = MonetizationCatalog.GetProductForPreview("ZBucks9200"),
		[4] = MonetizationCatalog.GetProductForPreview("ZBucks24000"),
		[5] = MonetizationCatalog.GetProductForPreview("ZBucks58500"),
	}

	object2:SetOpenFunction(function()
		zBuckFrame:TweenPosition(UDim2.new(0, 0, 0, 0), Enum.EasingDirection.Out, Enum.EasingStyle.Quad, 0.3, true)
	end)

	object2:SetCloseFunction(function()
		zBuckFrame:TweenPosition(UDim2.new(-1, 0, 0, 0), Enum.EasingDirection.Out, Enum.EasingStyle.Quad, 0.3, true)
	end)

	local gamepassClipFrame = instance:WaitForChild("GamepassClipFrame")
	local gamepassFrame = gamepassClipFrame:WaitForChild("GamepassFrame")
	local scrollingFrame = gamepassFrame:WaitForChild("ButtonFrame")
		:WaitForChild("ButtonFrameA")
		:WaitForChild("ScrollingFrame")
	local infoFrame = gamepassFrame.ButtonFrame:WaitForChild("InfoFrame")
	local object3 = p.new(gamepassFrame, true, "CenterFront")
	object:AddSubMenu(object3)

	local name = "Wasteland"

	local byName = {
		RevivePlus = {
			ProductId = MonetizationCatalog.GetPassForPreview("RevivePlus"),
			ImageId = 74987541515085,
			Desc = "An AED that allows you to have 1 free revive a game.",
			Price = "399 Robux",
		},
		NightVision = {
			ProductId = MonetizationCatalog.GetPassForPreview("NightVision"),
			ImageId = 121124368009733,
			Desc = "Handy dandy pair of night vision goggles that helps you see in the dark.",
			Price = "49 Robux",
		},
		DarkOps = {
			ProductId = MonetizationCatalog.GetPassForPreview("DarkOps"),
			ImageId = 5384650929,
			Desc = [[
Items included: 
			-Dark Ops Assassin Uniform [ALL CLASSES]
			-Dark Ops Infantry Uniform [ALL CLASSES]
			-Dark Ops Shock Trooper Uniform [ALL CLASSES]
			-Dark Ops MP7A2 [ASSAULT, MEDIC, SUPPORT]
			-1,500 Z$]],
			Price = "499 Robux",
		},

		Wasteland = {
			ProductId = MonetizationCatalog.GetPassForPreview("Wasteland"),
			ImageId = 5384482223,
			Desc = [[
Items included: 
			-Nuclear Hazmat Suit [ALL CLASSES]
			-Wasteland AK-47 [ASSAULT]
			-Wasteland M1 Carbine [SNIPER]
			-2,000 Z$]],
			Price = "399 Robux",
		},

		PinkPack = {
			ProductId = MonetizationCatalog.GetPassForPreview("PinkPack"),
			ImageId = 5785135699,
			Desc = [[
Items included: 
			-Pink version of all original outfits!
			-Pink Thompson [SUPPORT, MEDIC]
			-Pink M1 Carbine [SNIPER]
			-Pink M4 Carbine [ASSAULT]
			-1,500 Z$]],
			Price = "499 Robux",
		},

		GhillieSuit = {
			ProductId = MonetizationCatalog.GetPassForPreview("GhilliePack"),
			ImageId = 6909781937,
			Desc = [[
Items included: 
			-Ghillie M14 EBR (Sniper Only)
			-Ghillie Suit (Sniper Only)
			-2,000 Z$]],
			Price = "299 Robux",
		},

		FadeSet = {
			ProductId = MonetizationCatalog.GetPassForPreview("FadeSet"),
			ImageId = 95739961094723,
			Desc = [[
Items included: 
			-Fade GM6 [SNIPER]
			-Fade M1014 [MEDIC, SUPPORT]
			-Fade G17 [ALL CLASSES]
			-Fade M9 Bayonet [ALL CLASSES]
			-Fade Hatchet [ALL CLASSES]
			-2,000 Z$]],
			Price = "699 Robux",
		},
	}

	object3:SetOpenFunction(function()
		gamepassFrame:TweenPosition(UDim2.new(0, 0, 0, 0), Enum.EasingDirection.Out, Enum.EasingStyle.Quad, 0.3, true)
	end)

	object3:SetCloseFunction(function()
		gamepassFrame:TweenPosition(UDim2.new(-1, 0, 0, 0), Enum.EasingDirection.Out, Enum.EasingStyle.Quad, 0.3, true)
	end)

	local result = callback(buyZBucks)
	result:connect(function()
		if _G.MenuDebounce == true then return end
		p2.button:Play()
		if not flag and not flag2 then
			flag = true
			object2:Open()
		elseif not flag2 then
			flag = true
			flag2 = false
			object2:Open()
			object3:Close()
		elseif flag2 and not flag then
			flag = true
			flag2 = false
			object2:Open()
			object3:Close()
		end
	end)

	local result2 = callback(zBuckFrame:WaitForChild("Back"))
	result2:connect(function()
		if _G.MenuDebounce == true then return end
		flag = false
		p2.button:Play()
		object2:Close()
	end)

	for _, child in pairs(buttonFrame:GetChildren()) do
		local number = tonumber(string.sub(child.Name, 5))
		local result3 = callback(child)
		result3:connect(function()
			if _G.MenuDebounce == true then return end
			p2.button:Play()
			local product = products[number]
			if product then
				PurchasePrompt.Product(game.Players.LocalPlayer, product)
			end
		end)
	end

	p3.MouseEnterLeaveEvent(zBuckFrame)

	local result3 = callback(buyGamepasses)
	result3:connect(function()
		if _G.MenuDebounce == true then return end
		p2.button:Play()
		if not flag and not flag2 then
			flag2 = true
			object3:Open()
		elseif not flag then
			flag2 = true
			flag = false
			object3:Open()
			object2:Close()
		elseif flag and not flag2 then
			flag2 = true
			flag = false
			object3:Open()
			object2:Close()
		end
	end)

	local result4 = callback(gamepassFrame:WaitForChild("Back"))
	result4:connect(function()
		if _G.MenuDebounce == true then return end
		flag2 = false
		p2.button:Play()
		object3:Close()
	end)

	for _, image in pairs(scrollingFrame:GetChildren()) do
		if image:IsA("ImageLabel") then
			local _ = tonumber(string.sub(image.Name, 5))
			local result5 = callback(image)
			result5:connect(function()
				if _G.MenuDebounce == true then return end
				p2.button:Play()
				name = image.Name
				infoFrame:WaitForChild("Image").Image = "http://www.roblox.com/asset/?id=" .. byName[name].ImageId
				infoFrame:WaitForChild("InfoLabel").Text = byName[name].Desc
				infoFrame:WaitForChild("PriceLabel").Text = byName[name].Price
			end)
		end
	end

	local result5 = callback(infoFrame:WaitForChild("Purchase"))
	result5:connect(function()
		if _G.MenuDebounce == true then return end
		local productId = byName[name].ProductId
		if productId then
			PurchasePrompt.GamePass(game.Players.LocalPlayer, productId)
		end
	end)

	p3.MouseEnterLeaveEvent(gamepassFrame)

	local buttonFrameB = gamepassFrame:WaitForChild("ButtonFrame"):WaitForChild("ButtonFrameB")
	local plusOne = buttonFrameB:WaitForChild("PlusOne")
	local bulk = buttonFrameB:WaitForChild("Bulk")

	local nfo = buttonFrameB:WaitForChild("Nfo")
	function RobuxStore.updateSelfReviveAmt(p)
		nfo.Amt.Text = "You have: " .. (p.SelfRevives or 0)
	end

	local result6 = callback(plusOne)
	result6:connect(function()
		if _G.MenuDebounce == true then return end
		local product = MonetizationCatalog.GetProductForPreview("Revive1")
		if product then
			PurchasePrompt.Product(game.Players.LocalPlayer, product)
		end
	end)

	local result7 = callback(bulk)
	result7:connect(function()
		if _G.MenuDebounce == true then return end
		local product = MonetizationCatalog.GetProductForPreview("Revive3")
		if product then
			PurchasePrompt.Product(game.Players.LocalPlayer, product)
		end
	end)
end

return RobuxStore