local ContentProvider = game:GetService("ContentProvider")
local Players = game:GetService("Players")
local TeleportService = game:GetService("TeleportService")
local TweenService = game:GetService("TweenService")

local parent = script.Parent
local TeleportFlags = require(parent.TeleportFlags)
local CardBuilder = require(parent.CardBuilder)
local CardConfig = require(parent.CardConfig)

local TeleportPresenter = {
	Contexts = table.freeze({
		Deploy = "Deploy",
		Return = "Return",
		Arcade = "Arcade",
		NextChapter = "NextChapter",
		Generic = "Generic",
	}),
}

local teleportGui
local context = "Generic"
local childAddedConnection

local function isEnabled(): boolean -- 6 equivalent calls inferred from this helper
	return TeleportFlags.TeleportCard == true
end

local function hasArrivalCover(): boolean -- 1 equivalent call inferred from this helper
	return TeleportFlags.TeleportCard == true or TeleportFlags.ColdJoinCover == true
end

local function getPlayerGui() -- 4 equivalent calls inferred from this helper
	local localPlayer = Players.LocalPlayer
	return localPlayer and localPlayer:FindFirstChildOfClass("PlayerGui")
end

local function attachCard(p): boolean -- 2 equivalent calls inferred from this helper
	if p.Parent then
		return true
	end
	local playerGui = getPlayerGui() -- inferred equivalent call
	if not playerGui then
		return false
	end
	p.Parent = playerGui
	return true
end

local function findCard() -- 3 equivalent calls inferred from this helper
	if teleportGui and teleportGui.Parent then
		return teleportGui
	end
	teleportGui = nil
	local playerGui = getPlayerGui() -- inferred equivalent call
	teleportGui = playerGui and playerGui:FindFirstChild("ZSTeleportCard") or nil
	return teleportGui
end

local function findArrivingCard(playerGui)
	if not playerGui then
		return nil
	end
	for _, screenGui in ipairs(playerGui:GetChildren()) do
		if
			screenGui:IsA("ScreenGui")
			and screenGui.Name == "ZSTeleportCard"
			and screenGui:GetAttribute("IsArrivingTeleportCard") == true
		then
			return screenGui
		end
	end
	return nil
end

local function report(p, result) -- 1 equivalent call inferred from this helper
	warn("[TeleportPresenter] " .. p .. ": " .. tostring(result))
end

local function safely(p, callback)
	local success, result, v = xpcall(callback, debug.traceback)
	if not success then
		report(p, result) -- inferred equivalent call
		return false, result
	end
	if result == false then
		return false, v
	end
	return success, result
end

local function preload(teleportGui) -- 2 equivalent calls inferred from this helper
	task.spawn(function()
		local card = teleportGui:FindFirstChild("Card")
		local backdrop = card and card:FindFirstChild("Backdrop")
		if backdrop and backdrop:IsA("ImageLabel") and backdrop.Image ~= "" then
			pcall(ContentProvider.PreloadAsync, ContentProvider, { backdrop })
		end
	end)
end

local function suppressLegacyTeleportGui(playerGui)
	local function suppress(screenGui) -- 1 equivalent call inferred from this helper
		if screenGui:IsA("ScreenGui") and screenGui.Name == "Teleporting" then
			screenGui.Enabled = false
		end
	end

	local teleporting = playerGui:FindFirstChild("Teleporting")
	if teleporting then
		suppress(teleporting) -- inferred equivalent call
	end
	if not childAddedConnection then
		childAddedConnection = playerGui.ChildAdded:Connect(suppress)
	end
end

local function releaseLegacyTeleportGui() -- 1 equivalent call inferred from this helper
	if childAddedConnection then
		childAddedConnection:Disconnect()
		childAddedConnection = nil
	end
end

function TeleportPresenter.IsEnabled()
	return isEnabled() -- inferred equivalent call
end

function TeleportPresenter.Arm(context2, p)
	if not isEnabled() then -- inferred equivalent call
		return false, "disabled"
	end
	return safely("Arm", function()
		context2 = TeleportPresenter.Contexts[context2] and context2 or "Generic"
		if not teleportGui then
			teleportGui = CardBuilder.Build()
		end
		p = if type(p) == "table" then table.clone(p) else {}
		p.context = context2
		CardBuilder.Update(teleportGui, p)
		teleportGui:SetAttribute("IsArrivingTeleportCard", false)
		teleportGui:SetAttribute("ArmedAt", os.time())
		teleportGui:SetAttribute("HandoffReady", false)
		context = context2
		if not attachCard(teleportGui) then -- inferred equivalent call
			return false, "playergui-unavailable"
		end
		preload(teleportGui) -- inferred equivalent call
		TeleportService:SetTeleportGui(teleportGui)
		return true
	end)
end

function TeleportPresenter.Update(p)
	if not isEnabled() then -- inferred equivalent call
		return false, "disabled"
	end
	return safely("Update", function(): boolean
		if not teleportGui then
			teleportGui = CardBuilder.Build()
		end
		p = if type(p) == "table" then table.clone(p) else {}
		p.context = context
		CardBuilder.Update(teleportGui, p)
		TeleportService:SetTeleportGui(teleportGui)
		preload(teleportGui) -- inferred equivalent call
		return true
	end)
end

function TeleportPresenter.Present(p)
	if not isEnabled() then -- inferred equivalent call
		return false, "disabled"
	end
	return safely("Present", function()
		if not teleportGui then
			TeleportPresenter.Arm(context)
		end

		local card = findCard() or teleportGui -- inferred equivalent call
		if not card then
			return false, "unavailable"
		end
		local playerGui = getPlayerGui() -- inferred equivalent call
		if not playerGui then
			return false, "playergui-unavailable"
		end
		suppressLegacyTeleportGui(playerGui)
		if card.Parent == playerGui and card.Enabled then
			return true
		elseif not attachCard(card) then -- inferred equivalent call
			return false, "playergui-unavailable"
		end
		card.DisplayOrder = 10004
		card.Enabled = true
		card.Parent = playerGui
		local card2 = card:FindFirstChild("Card")
		if card2 and card2:IsA("CanvasGroup") then
			card2.GroupTransparency = 1
			local duration = tonumber(p) or CardConfig.FadeInSeconds or 0.25
			TweenService:Create(
				card2,
				TweenInfo.new(duration, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
				{ GroupTransparency = 0 }
			):Play()
		end

		CardBuilder.StartAccentAnimation(card)
		TeleportService:SetTeleportGui(card)
		return true
	end)
end

function TeleportPresenter.Dismiss(value)
	if not isEnabled() then -- inferred equivalent call
		return false, "disabled"
	end
	return safely("Dismiss(" .. tostring(value or "Unknown") .. ")", function(): boolean
		releaseLegacyTeleportGui() -- inferred equivalent call
		local card = findCard() -- inferred equivalent call
		if card then
			card:Destroy()
		end
		teleportGui = nil
		context = "Generic"
		TeleportPresenter.Arm("Generic")
		return true
	end)
end

function TeleportPresenter.SignalHandoffReady()
	if not hasArrivalCover() then -- inferred equivalent call
		return false, "disabled"
	end
	local playerGui = getPlayerGui() -- inferred equivalent call
	local arrivingCard = findArrivingCard(playerGui) or findCard() -- inferred equivalent call
	if arrivingCard then
		arrivingCard:SetAttribute("HandoffReady", true)
		return true
	end
	return false, "arrival-card-unavailable"
end

function TeleportPresenter.Preview(context, p)
	if not isEnabled() then -- inferred equivalent call
		return false, "disabled"
	end
	local arm, v = TeleportPresenter.Arm(context, p)
	if not arm then
		return arm, v
	end
	return TeleportPresenter.Present()
end

function TeleportPresenter.IsArmed()
	return teleportGui ~= nil, context
end

return TeleportPresenter