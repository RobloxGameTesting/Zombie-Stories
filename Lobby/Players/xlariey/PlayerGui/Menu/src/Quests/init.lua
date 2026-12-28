local ReplicatedStorage = game:GetService("ReplicatedStorage")

local parent = script.Parent.Parent
local common = game.ReplicatedStorage.common
local modules = game.ReplicatedStorage.place.Modules
local uiElements = parent:WaitForChild("UIElements")
local modules2 = parent:WaitForChild("Modules")
local resources = parent:WaitForChild("Resources")

local Players = game:GetService("Players")

local Fusion = require(ReplicatedStorage.Packages.Fusion)
local fusion_utils = require(ReplicatedStorage.common.fusion_utils)

local MouseModule = require(modules.MouseModule)
require(common:WaitForChild("Romarkable"):WaitForChild("Renderer"))
local Fusion2 = require(common:WaitForChild("Fusion"))
local New = Fusion2.New
local Children = Fusion2.Children
local OnEvent = Fusion2.OnEvent
local OnChange = Fusion2.OnChange
local Out = Fusion2.Out
local Ref = Fusion2.Ref
local Value = Fusion2.Value
local Observer = Fusion2.Observer
local Computed = Fusion2.Computed
local ForPairs = Fusion2.ForPairs
local Spring = Fusion2.Spring

local ZS_Framework = game:GetService("ReplicatedStorage").common.ZS_Framework

local QuestsMenu = require(
	ZS_Framework:WaitForChild("UI"):WaitForChild("Components"):WaitForChild("Quests"):WaitForChild("QuestsMenu")
)
local PlayerDatabase = require(ZS_Framework:WaitForChild("Data"):WaitForChild("PlayerDatabase"))

local GameState = require(ReplicatedStorage.common.ZS_Shared.Data.GameState)

local scope

local v = false
local frame
local currentQuestsButtonUI
local fn
local flag = false
local currentCloseCallback

local Quests = {}

local function questsButtonPressed()
	resources.button:Play()
	Quests:SetOpened(not v)
end

local visible = Value(true)

function init()
	local questsButtonUI, v = require(script:WaitForChild("QuestsButtonUI"))(questsButtonPressed)
	fn = v
	currentQuestsButtonUI = questsButtonUI
	fn(not flag)

	frame = New("Frame")({
		Parent = uiElements,
		Name = "Quests",
		Size = UDim2.fromScale(1, 1),
		Position = Computed(function()
			return visible:get() and UDim2.fromScale(0, 0) or UDim2.fromScale(0, 3)
		end),
		BackgroundTransparency = 1,
		ZIndex = 15,
		Visible = visible,
		[Children] = { questsButtonUI },
	})
end

function Quests:SetOpened(opened: boolean): boolean
	if opened and not GameState.Data.QuestSystemActive then
		return false
	end

	v = opened

	local menu = Players.LocalPlayer:WaitForChild("PlayerGui"):FindFirstChild("Menu")
	if menu then
		menu.Enabled = not v
	end

	if scope then
		scope:doCleanup()
		scope = nil
	end

	if not opened then
		return true
	end

	scope = Fusion.scoped(Fusion, fusion_utils)

	local screenGui = scope:New("ScreenGui")({
		IgnoreGuiInset = true,
		ResetOnSpawn = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		Parent = Players.LocalPlayer:WaitForChild("PlayerGui"),
		DisplayOrder = 10,
	})

	local v2 = {
		OnClickClose = function()
			Quests:SetOpened(false)
			if currentCloseCallback then
				currentCloseCallback()
			end
		end,

		QuestCategories = PlayerDatabase.QuestList,

		scope = scope,
		Parent = screenGui,
	}

	QuestsMenu(v2)
	return true
end

function Quests:Show()
	visible:set(true)
	if currentQuestsButtonUI then
		if fn then
			fn(not flag)
		else
			currentQuestsButtonUI.Visible = not flag
		end
	end
end

function Quests:Hide()
	visible:set(false)
end

function Quests:SetCloseCallback(closeCallback)
	currentCloseCallback = closeCallback
end

function Quests:SetTriggerVisible(visible: boolean)
	flag = not visible
	if currentQuestsButtonUI then
		if fn then
			fn(visible)
		else
			currentQuestsButtonUI.Visible = visible
		end
	end
end

task.defer(init)

return Quests