local MarketplaceService = game:GetService("MarketplaceService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local net = ReplicatedStorage.common:WaitForChild("Remotes"):WaitForChild("Net")

local PurchasePrompt = { SfxEventName = "PlayPurchasePromptSfx" }

local v

local function playPurchasePromptSfx(player)
	if RunService:IsClient() then
		if not v then
			local success, result = pcall(function()
				return require(ReplicatedStorage.common.ZS_Framework.UI.UIKit.UISounds)
			end)
			if not success then
				warn("PurchasePrompt: Failed to load UISounds:", result)
				return
			end
			v = result
		end
		v.Purchase()
	else
		pcall(function()
			net:FireClient(player, PurchasePrompt.SfxEventName)
		end)
	end
end

function PurchasePrompt.Product(player, productId: number?, p: number?)
	if player == nil or productId == nil then
		warn("PurchasePrompt.Product:", "Player and product id are required")
		return false, "Player and product id are required"
	end

	if RunService:IsClient() and RunService:IsStudio() and p == nil then
		local success, result = pcall(function()
			return ReplicatedStorage.common.Remotes.DataRemote:InvokeServer("StudioTestPurchase", productId)
		end)
		if success and result then
			playPurchasePromptSfx(player)
			return true
		end
	end

	if RunService:IsClient() then
		local success, result, v = pcall(function()
			return ReplicatedStorage.common.Remotes.DataRemote:InvokeServer(
				"PrepareProductPrompt",
				productId,
				p
			)
		end)
		if not success or not result then
			return false, v or "This product has a pending purchase. Please try again later."
		end
	end

	local success, result = pcall(function()
		MarketplaceService:PromptProductPurchase(player, productId)
	end)
	if not success then
		result = tostring(result)
		warn("PurchasePrompt.Product failed:", result)
		return false, result
	end

	playPurchasePromptSfx(player)
	return true
end

function PurchasePrompt.GamePass(player, gamePassId: number?)
	if player == nil or gamePassId == nil then
		warn("PurchasePrompt.GamePass:", "Player and game pass id are required")
		return false, "Player and game pass id are required"
	end

	local success, result = pcall(function()
		MarketplaceService:PromptGamePassPurchase(player, gamePassId)
	end)
	if not success then
		result = tostring(result)
		warn("PurchasePrompt.GamePass failed:", result)
		return false, result
	end

	playPurchasePromptSfx(player)
	return true
end

return PurchasePrompt