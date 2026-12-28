local CurrencyHandler = {}

local TweenService = game:GetService("TweenService")
local MarketplaceService = game:GetService("MarketplaceService")
local game = game
local localPlayer = game.Players.LocalPlayer
local CurrencyFormat = require(game.ReplicatedStorage.common.ZS_Framework.UI.CurrencyFormat)

local net = game.ReplicatedStorage.common:WaitForChild("Remotes"):WaitForChild("Net")
local netFunction = game.ReplicatedStorage.common:WaitForChild("Remotes"):WaitForChild("NetFunction")
local PurchasePrompt = require(game.ReplicatedStorage.common.ZS_Shared.Util.PurchasePrompt)

local items

local function getItems()
	if not items then
		local success, result = pcall(function()
			return require(game.ReplicatedStorage.common:WaitForChild("ItemData"))
		end)
		if success then
			items = result
		else
			warn("CurrencyHandler: Failed to load ItemData module:", result)
			items = { List = {} }
		end
	end
	return items
end

local v = {
	IDLE = "idle",
	PROCESSING = "processing",
	SUCCESS = "success",
	ERROR = "error",
	INSUFFICIENT_FUNDS = "insufficient_funds",
}

local transactionState = v.IDLE

local v2 = {
	ZBUCKS = "ZBucks",
	ROBUX = "Robux",
}

function CurrencyHandler.Init(playerData, uiReferences)
	CurrencyHandler.playerData = playerData
	CurrencyHandler.uiReferences = uiReferences or {}

	if CurrencyHandler.uiReferences.dataUpdateSignal then
		CurrencyHandler.uiReferences.dataUpdateSignal:Connect(function(playerData)
			CurrencyHandler.playerData = playerData
			CurrencyHandler.UpdateCurrencyDisplay()
		end)
	end
end

function CurrencyHandler.UpdateCurrencyDisplay()
	if not CurrencyHandler.playerData then return end

	local zBucks = CurrencyHandler.playerData.Progression and CurrencyHandler.playerData.Progression.ZBucks or 0

	if CurrencyHandler.uiReferences.zBucksLabel then
		CurrencyHandler.uiReferences.zBucksLabel.Text = CurrencyHandler.FormatCurrency(zBucks) .. " Z$"
	end

	if CurrencyHandler.uiReferences.robuxLabel then
	end
end

function CurrencyHandler.FormatCurrency(value)
	if not value or type(value) ~= "number" then return "0" end

	local function formatNumber(value)
		local text = tostring(value)
		local text2 = ""
		local len = #text
		for i = 1, len do
			if i > 1 and (len - i + 1) % 3 == 0 then
				text2 ..= ","
			end
			text2 ..= text:sub(i, i)
		end
		return text2
	end

	return formatNumber(value)
end

function CurrencyHandler.GetCurrencyBalance(p)
	if not CurrencyHandler.playerData then return 0 end

	if p == v2.ZBUCKS then
		return CurrencyHandler.playerData.Progression and CurrencyHandler.playerData.Progression.ZBucks or 0
	elseif p == v2.ROBUX then
		return localPlayer and localPlayer:WaitForChild("leaderstats").Robux.Value or 0
	end

	return 0
end

function CurrencyHandler.CanAfford(key, p): boolean
	local items = getItems()
	if not items.List[key] then return false end

	local price = items.List[key].Price
	local currencyBalance = CurrencyHandler.GetCurrencyBalance(p or v2.ZBUCKS)

	return price <= currencyBalance
end

function CurrencyHandler.ShowInsufficientFundsEffect(instance)
	if not instance then return end

	local insufficient = instance:FindFirstChild("Insufficient")
	if not insufficient then return end

	local textLabel = insufficient:FindFirstChild("TextLabel")
	if not textLabel then return end

	local tween = TweenService:Create(
		insufficient,
		TweenInfo.new(0, Enum.EasingStyle.Linear),
		{ ImageTransparency = 0.5 }
	)

	local textLabelTween = TweenService:Create(
		textLabel,
		TweenInfo.new(0, Enum.EasingStyle.Linear),
		{ TextTransparency = 0.2 }
	)

	local insufficientTween = TweenService:Create(
		insufficient,
		TweenInfo.new(2, Enum.EasingStyle.Linear),
		{ ImageTransparency = 1 }
	)

	local tween2 = TweenService:Create(
		textLabel,
		TweenInfo.new(2, Enum.EasingStyle.Linear),
		{ TextTransparency = 1 }
	)
	tween:Play()
	textLabelTween:Play()

	tween.Completed:Connect(function()
		insufficientTween:Play()
		tween2:Play()
	end)
end

function CurrencyHandler.PurchaseWithZBucks(key, callback, callback2)
	if transactionState ~= v.IDLE then
		if callback2 then callback2("Transaction already in progress") end
		return
	end

	local items = getItems()
	if not items.List[key] then
		if callback2 then callback2("Item not found") end
		return
	end

	local price = items.List[key].Price
	local currencyBalance = CurrencyHandler.GetCurrencyBalance(v2.ZBUCKS)

	if price > currencyBalance then
		transactionState = v.INSUFFICIENT_FUNDS
		if callback2 then callback2("Insufficient funds") end
		transactionState = v.IDLE
		return
	end

	transactionState = v.PROCESSING

	local success, result = pcall(function(): boolean
		net:FireServer("PurchaseItem", key)
		return true
	end)

	if success then
		transactionState = v.SUCCESS
		if callback then callback(result) end
	else
		transactionState = v.ERROR
		if callback2 then callback2("Purchase failed: " .. tostring(result)) end
	end

	transactionState = v.IDLE
end

function CurrencyHandler.PurchaseGamepass(player, callback, callback2)
	if transactionState ~= v.IDLE then
		if callback2 then callback2("Transaction already in progress") end
		return
	end

	transactionState = v.PROCESSING

	local gamePass, v3 = PurchasePrompt.GamePass(localPlayer, player)

	if not gamePass then
		transactionState = v.ERROR
		if callback2 then callback2("Failed to prompt gamepass purchase: " .. tostring(v3)) end
		transactionState = v.IDLE
		return
	end

	local promptGamePassPurchaseFinishedConnection
	promptGamePassPurchaseFinishedConnection = MarketplaceService.PromptGamePassPurchaseFinished:Connect(function(
		player2,
		gamePassId,
		wasPurchased
	)
		if player2 == localPlayer.UserId and gamePassId == player then
			promptGamePassPurchaseFinishedConnection:Disconnect()
			transactionState = v.IDLE
			if wasPurchased then
				if callback then callback("Gamepass purchased successfully") end
			else
				transactionState = v.IDLE
				if callback2 then callback2("Gamepass purchase was cancelled or failed") end
			end
		end
	end)

	task.delay(1, function()
		if transactionState == v.PROCESSING then
			transactionState = v.IDLE
			print("CurrencyHandler: Reset transaction state after 1 second (likely cancelled)")
		end
	end)

	task.delay(30, function()
		if transactionState == v.PROCESSING then
			transactionState = v.IDLE
			if promptGamePassPurchaseFinishedConnection then
				promptGamePassPurchaseFinishedConnection:Disconnect()
			end
		end
	end)
end

function CurrencyHandler.PurchaseZBucks(player, callback, callback2)
	if transactionState ~= v.IDLE then
		if callback2 then callback2("Transaction already in progress") end
		return
	end

	transactionState = v.PROCESSING

	local product, v3 = PurchasePrompt.Product(localPlayer, player)

	if not product then
		transactionState = v.ERROR
		if callback2 then
			callback2("Failed to prompt ZBucks purchase: " .. tostring(v3), "PromptFailed")
		end
		transactionState = v.IDLE
		return
	end

	local promptProductPurchaseFinishedConnection
	promptProductPurchaseFinishedConnection = MarketplaceService.PromptProductPurchaseFinished:Connect(function(
		userId,
		productId,
		isPurchased
	)
		if userId == localPlayer.UserId and productId == player then
			promptProductPurchaseFinishedConnection:Disconnect()
			if isPurchased then
				transactionState = v.SUCCESS
				if callback then callback("ZBucks purchased successfully") end
			else
				transactionState = v.ERROR
				if callback2 then callback2("ZBucks purchase was cancelled or failed") end
			end
			transactionState = v.IDLE
		end
	end)
end

function CurrencyHandler.PurchaseRevive(player, callback, callback2)
	if transactionState ~= v.IDLE then
		if callback2 then callback2("Transaction already in progress") end
		return
	end

	transactionState = v.PROCESSING

	local product, v3 = PurchasePrompt.Product(localPlayer, player)

	if not product then
		transactionState = v.ERROR
		if callback2 then
			callback2("Failed to prompt Revive purchase: " .. tostring(v3), "PromptFailed")
		end
		transactionState = v.IDLE
		return
	end

	local promptProductPurchaseFinishedConnection
	promptProductPurchaseFinishedConnection = MarketplaceService.PromptProductPurchaseFinished:Connect(function(
		userId,
		productId,
		isPurchased
	)
		if userId == localPlayer.UserId and productId == player then
			promptProductPurchaseFinishedConnection:Disconnect()
			transactionState = v.IDLE
			if isPurchased then
				if callback then callback("Revive purchased successfully") end
			elseif callback2 then
				callback2("Revive purchase was cancelled or failed")
			end
		end
	end)

	task.delay(1, function()
		if transactionState == v.PROCESSING then
			transactionState = v.IDLE
			print("CurrencyHandler: Reset revive transaction state after 1 second (likely cancelled)")
		end
	end)

	task.delay(30, function()
		if transactionState == v.PROCESSING then
			transactionState = v.IDLE
			if promptProductPurchaseFinishedConnection then
				promptProductPurchaseFinishedConnection:Disconnect()
			end
		end
	end)
end

function CurrencyHandler.PurchaseDeveloperProduct(player, callback, callback2)
	if transactionState ~= v.IDLE then
		if callback2 then callback2("Transaction already in progress") end
		return
	end

	transactionState = v.PROCESSING

	local product, v3 = PurchasePrompt.Product(localPlayer, player)

	if not product then
		transactionState = v.ERROR
		if callback2 then
			callback2("Failed to prompt purchase: " .. tostring(v3), "PromptFailed")
		end
		transactionState = v.IDLE
		return
	end

	local promptProductPurchaseFinishedConnection
	promptProductPurchaseFinishedConnection = MarketplaceService.PromptProductPurchaseFinished:Connect(function(
		userId,
		productId,
		isPurchased
	)
		if userId == localPlayer.UserId and productId == player then
			promptProductPurchaseFinishedConnection:Disconnect()
			transactionState = v.IDLE
			if isPurchased then
				if callback then callback("Purchase completed") end
			elseif callback2 then
				callback2("Purchase was cancelled or failed")
			end
		end
	end)

	task.delay(1, function()
		if transactionState == v.PROCESSING then
			transactionState = v.IDLE
		end
	end)

	task.delay(30, function()
		if transactionState == v.PROCESSING then
			transactionState = v.IDLE
			if promptProductPurchaseFinishedConnection then
				promptProductPurchaseFinishedConnection:Disconnect()
			end
		end
	end)
end

function CurrencyHandler.GetTransactionState()
	return transactionState
end

function CurrencyHandler.CreatePurchasePrompt(key, zbucks, callback, callback2)
	local items = getItems()
	if not items.List[key] then return end

	local item = items.List[key]
	local price = item.Price
	local v = zbucks == v2.ZBUCKS and "Z$" or CurrencyFormat.RobuxSymbol

	return {
		Text = string.format('Buy a "%s" for %s %s?', item.Name, CurrencyHandler.FormatCurrency(price), v),
		LeftText = "BUY",
		RightText = "CANCEL",
		LeftColor = Color3.fromRGB(74, 255, 249),
		RightColor = Color3.fromRGB(255, 82, 82),
	}, function()
		if callback then callback() end
	end, function()
		if callback2 then callback2() end
	end
end

CurrencyHandler.CURRENCY_TYPES = v2
CurrencyHandler.TRANSACTION_STATES = v

return CurrencyHandler