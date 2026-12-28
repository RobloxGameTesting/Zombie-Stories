local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Fusion = require(ReplicatedStorage.Packages.Fusion)
local UIKit = require(ReplicatedStorage.common.ZS_Framework.UI.UIKit)
local Theme = require(ReplicatedStorage.common.ZS_Framework.UI.Theme)

local LobbyPromptModal = {}

local scope
local onClose

local function closeCurrent(flag) -- 4 equivalent calls inferred from this helper
	if scope then
		local previousScope = scope
		local previousOnClose = onClose
		scope = nil
		onClose = nil
		LobbyPromptModal.DebugPrompt = nil
		previousScope:doCleanup()
		if flag and previousOnClose then
			previousOnClose()
		end
	end
end

function LobbyPromptModal.Hide()
	closeCurrent(false) -- inferred equivalent call
end

function LobbyPromptModal.IsOpen(): boolean
	return scope ~= nil
end

function LobbyPromptModal.Show(options)
	closeCurrent(true) -- inferred equivalent call

	options = options or {}
	scope = Fusion.scoped(Fusion)
	local scope2 = scope
	onClose = options.OnClose
	local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
	local screenGui = scope2:New("ScreenGui")({
		Name = "FusionLobbyPrompt",
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		DisplayOrder = options.DisplayOrder or 100,
		ZIndexBehavior = if options.Banner then Enum.ZIndexBehavior.Sibling else Enum.ZIndexBehavior.Global,
		Parent = playerGui,
	})

	local function choose(callback) -- 3 equivalent calls inferred from this helper
		task.defer(function()
			if scope == scope2 then
				closeCurrent(false) -- inferred equivalent call
			end
			if callback then
				callback()
			end
		end)
	end

	local buttons

	if options.Buttons then
		buttons = {}
		for k, button in options.Buttons do
			local button2 = {}
			for k2, v in button do
				button2[k2] = v
			end
			function button2.OnClick()
				choose(button.OnClick) -- inferred equivalent call
			end
			buttons[k] = button2
		end
	else
		buttons = {
			{
				Width = options.ButtonWidth,
				Text = options.LeftText or "LOADOUT",
				Color = Theme.Menu.NavigationColors.Loadout.Accent,
				TextColor = Theme.Menu.Text,
				StrokeColor = Theme.Menu.NavigationColors.Loadout.Accent,
				BackgroundColor = Theme.Menu.NavigationColors.Loadout.Fill,
				GradientColor = Theme.Menu.NavigationColors.Loadout.Gradient,
				OnClick = function()
					choose(options.OnLeft) -- inferred equivalent call
				end,
			},
			{
				Width = options.ButtonWidth,
				Text = options.RightText or "NOPE",
				Color = Theme.Colors.CloseButton,
				TextColor = Theme.Menu.Text,
				StrokeColor = Theme.Menu.NavigationColors.Cancel.Accent,
				BackgroundColor = Theme.Menu.NavigationColors.Cancel.Fill,
				GradientColor = Theme.Menu.NavigationColors.Cancel.Gradient,
				OnClick = function()
					choose(options.OnRight) -- inferred equivalent call
				end,
			},
		}
	end

	local v = if RunService:IsStudio() then {} else nil

	local purchaseSuccessSound = if options.PurchaseSuccess then UIKit.UISounds.PurchaseSuccessSound else nil
	local LobbyPromptModal2, debugPrompt = LobbyPromptModal, v
	if debugPrompt then
		debugPrompt = {
			Name = options.Name or "OpenLoadoutPrompt",
			Text = options.Text or "",
			Buttons = v,
			Sound = purchaseSuccessSound and purchaseSuccessSound.Name,
		}
	end

	LobbyPromptModal2.DebugPrompt = debugPrompt

	local modal = UIKit.Modal({
		scope = scope2,
		Parent = screenGui,
		Name = options.Name or "OpenLoadoutPrompt",
		DefaultOpen = true,
		Activators = v,
		Title = options.Title,
		Text = options.Text or "",
		TextColor = options.TextColor,
		Size = options.Size,
		PanelScale = options.PanelScale,
		Dismissable = options.Dismissable or false,
		ButtonSound = UIKit.UISounds.ClickSound,
		Buttons = buttons,
		OnClose = function()
			closeCurrent(false) -- inferred equivalent call
			if options.OnClose then
				options.OnClose()
			end
		end,
	})
	if options.Banner then
		local instance = options.Banner(scope2)
		local uiPadding = modal.Dialog.UIPadding
		instance.Size = UDim2.new(
			1,
			uiPadding.PaddingLeft.Offset + uiPadding.PaddingRight.Offset,
			0,
			instance.Size.Y.Offset
		)
		uiPadding.PaddingTop = UDim.new(0, 0)
		instance.Parent = modal.Dialog
		if LobbyPromptModal.DebugPrompt then
			LobbyPromptModal.DebugPrompt.Banner = instance:GetAttribute("ChristmasSlot")
		end
	end
	if purchaseSuccessSound then
		UIKit.UISounds.PurchaseSuccess()
	end
	return modal.Dialog
end

function LobbyPromptModal.Notice(options)
	options = options or {}
	LobbyPromptModal.Show({
		Name = options.Name or "LobbyNotice",
		DisplayOrder = options.DisplayOrder,
		Title = options.Title,
		Text = options.Text,
		TextColor = Theme.Menu.TextMuted,
		Size = options.Size,
		Dismissable = true,
		OnClose = options.OnDismiss,
		Buttons = {
			{
				Text = options.ButtonText or "OK",
				Color = Theme.Menu.NavigationColors.More.Accent,
				TextColor = Theme.Menu.Text,
				StrokeColor = Theme.Menu.NavigationColors.More.Accent,
				BackgroundColor = Theme.Menu.NavigationColors.More.Fill,
				GradientColor = Theme.Menu.NavigationColors.More.Gradient,
				OnClick = options.OnDismiss,
			},
		},
	})
end

return LobbyPromptModal