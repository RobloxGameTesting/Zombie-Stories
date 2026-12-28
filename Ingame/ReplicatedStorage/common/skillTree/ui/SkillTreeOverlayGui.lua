local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Fusion = require(ReplicatedStorage.Packages.Fusion)
local Children = Fusion.Children
local UIKit = require(ReplicatedStorage.common.ZS_Framework.UI.UIKit)
local Theme = require(ReplicatedStorage.common.ZS_Framework.UI.Theme)
local EconomyConfig = require(ReplicatedStorage.common.skillTree.config.EconomyConfig)
local fusion_utils = require(ReplicatedStorage.common.fusion_utils)

local vector2 = Vector2.new(1280, 720)
local v = {
	Accent = Theme.Menu.Accent,
	Fill = Color3.fromRGB(48, 36, 22),
	Gradient = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(92, 68, 34)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(48, 36, 22)),
	}),
}

local function commaFormat(value: number): (string, number) -- 9 equivalent calls inferred from this helper
	local text = tostring(math.floor(value))
	return text:reverse():gsub("(%d%d%d)", "%1,"):reverse():gsub("^,", "")
end

local function actionButton(scope, props)
	return UIKit.CategoryButton({
		scope = scope,
		Name = props.Name,
		Size = UDim2.new(1, 0, 0, 42),
		LayoutOrder = props.LayoutOrder,
		Visible = props.Visible,
		Text = props.Text,
		Selected = true,
		AccentColor3 = props.Colors.Accent,
		SelectedBackgroundColor3 = props.Colors.Fill,
		SelectedTextColor3 = Theme.Menu.Text,
		SelectedStrokeColor3 = props.Colors.Accent,
		GradientColor = props.Colors.Gradient,
		TextMaxSize = 15,
		OnClick = props.OnClick,
	})
end

return function(data)
	local scope = data.scope
	local open = scope:Value(false)
	local viewport = fusion_utils.useViewport()
	local scale = scope:Computed(function(use): number
		local currentViewport = use(viewport)
		if currentViewport.X <= 0 or currentViewport.Y <= 0 then
			return 1
		end
		return math.max(0.55, math.min(1, currentViewport.X / vector2.X, currentViewport.Y / vector2.Y))
	end)
	local computed = scope:Computed(function(use): boolean
		local currentViewport = use(viewport)
		return currentViewport.X <= 900 or currentViewport.Y <= 500
	end)
	local text = scope:Computed(function(use)
		return `SKILL POINTS: {commaFormat(use(data.SP))}` -- inferred equivalent call
	end)
	local scopeText = scope:Computed(function(use)
		return `INVESTED: {commaFormat(use(data.SPSpent))} / {commaFormat(use(data.SPCap))}` -- inferred equivalent call
	end)
	local text2 = scope:Computed(function(use): string
		local prestigeLevel = use(data.PrestigeLevel)
		return `Prestige ({commaFormat(EconomyConfig.getPrestigeZBucksCost(prestigeLevel))} Z$)` -- inferred equivalent call
	end)
	local text3 = scope:Computed(function(use)
		local prestigeLevel = use(data.PrestigeLevel)

		local rounded = math.floor(
			math.min(prestigeLevel * EconomyConfig.XP_BOOST_PER_PRESTIGE, EconomyConfig.MAX_XP_BOOST) * 100 + 0.5
		)
		local rounded2 = math.floor((use(data.XPBonusMult) - 1) * 100 + 0.5)
		local text
		if prestigeLevel == 0 then
			text = `Prestige: None ({rounded}% XP)`
		else
			text = `Prestige: {prestigeLevel} (+{rounded}% XP)`
		end
		if rounded2 > 0 then
			text ..= ` (+{rounded2}%)`
		end
		return text
	end)
	local text4 = scope:Computed(function(use): string
		local text = use(data.AtSPCap) and " (Max)" or use(data.AtDailyCap) and " (Daily Max)" or ""
		return `Skill XP: {commaFormat(use(data.XPBar))} / {commaFormat(EconomyConfig.SP_XP_PER_SP)}{text}` -- inferred equivalent call
	end)
	local text5 = scope:Computed(function(use)
		return `Daily: {commaFormat(use(data.DailyEarned))} / {commaFormat(use(data.DailyEarnCap))} SP` -- inferred equivalent call
	end)

	local screenGui = scope:New("ScreenGui")({
		Name = "SkillTreeButtonsGui",
		Parent = Players.LocalPlayer:WaitForChild("PlayerGui"),
		ResetOnSpawn = false,
		IgnoreGuiInset = false,
		DisplayOrder = 24,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		Enabled = false,
		[Children] = {
			scope:New("Frame")({
				Name = "ReferenceSurface",
				AnchorPoint = Vector2.zero,
				Position = UDim2.fromScale(0, 0),
				Size = scope:Computed(function(use): UDim2
					local currentScale = use(scale)
					return UDim2.fromScale(1 / currentScale, 1 / currentScale)
				end),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				[Children] = {
					scope:New("UIScale")({ Scale = scale }),
					scope:New("Frame")({
						Name = "Header",
						Size = UDim2.new(1, 0, 0, 58),
						Position = UDim2.fromOffset(0, 0),
						BackgroundColor3 = Theme.Menu.Panel,
						BorderSizePixel = 0,
						ZIndex = Theme.ZIndex.Header,
						[Children] = {
							scope:New("UIStroke")({ Color = Theme.Menu.HeaderStroke, Thickness = Theme.Stroke.Medium }),
							scope:New("UIGradient")({ Color = Theme.Menu.Shade, Rotation = Theme.Menu.ShadeRotation }),
							scope:New("Frame")({
								Size = UDim2.new(1, 0, 0, 2),
								Position = UDim2.new(0, 0, 1, -2),
								BackgroundColor3 = Theme.Menu.Accent,
								BorderSizePixel = 0,
							}),
							scope:New("TextLabel")({
								Name = "Title",
								Position = UDim2.fromOffset(20, 0),
								Size = UDim2.new(0, 320, 1, 0),
								BackgroundTransparency = 1,
								Text = "SKILL TREE",
								Font = Theme.Menu.Fonts.Title,
								TextSize = 30,
								TextColor3 = Theme.Menu.Text,
								TextXAlignment = Enum.TextXAlignment.Left,
								ZIndex = Theme.ZIndex.Header + 1,
							}),
							UIKit.Badge({
								scope = scope,
								Name = "BetaLabel",
								Position = scope:Computed(function(use)
									if use(computed) then
										return UDim2.new(1, -150, 0, 14)
									end
									return UDim2.fromOffset(290, 14)
								end),
								Size = scope:Computed(function(use)
									return if use(computed) then UDim2.fromOffset(72, 30) else UDim2.fromOffset(480, 30)
								end),
								Visible = EconomyConfig.IS_BETA,
								BackgroundColor3 = Theme.Colors.CloseButton,
								Text = scope:Computed(function(use): string
									if use(computed) then
										return "BETA"
									end
									return "BETA — Progress and Z$ will be refunded on release."
								end),
								TextColor3 = Theme.Menu.Text,
								TextSize = 14,
								ZIndex = Theme.ZIndex.Header + 1,
							}),
							UIKit.CloseButton({
								scope = scope,
								Name = "Close",
								Position = UDim2.new(1, -20, 0.5, 0),
								AnchorPoint = Vector2.new(1, 0.5),
								Size = UDim2.fromOffset(34, 34),
								ZIndex = Theme.ZIndex.Header + 2,
								OnClick = data.OnExit,
							}),
						},
					}),
					UIKit.Card({
						scope = scope,
						Name = "EconomyPanel",
						Position = UDim2.fromOffset(20, 76),
						Size = UDim2.fromOffset(400, 274),
						BackgroundColor3 = Theme.Menu.Panel,
						ZIndex = Theme.ZIndex.Content,
						Children = {
							scope:New("UIPadding")({
								PaddingTop = UDim.new(0, 12),
								PaddingBottom = UDim.new(0, 12),
								PaddingLeft = UDim.new(0, 14),
								PaddingRight = UDim.new(0, 14),
							}),
							scope:New("UIListLayout")({
								Padding = UDim.new(0, 6),
								SortOrder = Enum.SortOrder.LayoutOrder,
							}),
							scope:New("TextLabel")({
								LayoutOrder = 1,
								Size = UDim2.new(1, 0, 0, 24),
								BackgroundTransparency = 1,
								Text = text3,
								Font = Theme.Menu.Fonts.Header,
								TextSize = 18,
								TextColor3 = Theme.Colors.Rarity.Mythical,
								TextXAlignment = Enum.TextXAlignment.Left,
							}),
							scope:New("TextLabel")({
								LayoutOrder = 2,
								Size = UDim2.new(1, 0, 0, 24),
								BackgroundTransparency = 1,
								Text = text,
								Font = Theme.Menu.Fonts.Header,
								TextSize = 18,
								TextColor3 = Theme.Menu.AccentCyan,
								TextXAlignment = Enum.TextXAlignment.Left,
							}),
							scope:New("TextLabel")({
								LayoutOrder = 3,
								Size = UDim2.new(1, 0, 0, 22),
								BackgroundTransparency = 1,
								Text = scopeText,
								Font = Theme.Menu.Fonts.Header,
								TextSize = 16,
								TextColor3 = Theme.Menu.TextMuted,
								TextXAlignment = Enum.TextXAlignment.Left,
							}),
							UIKit.ProgressBar({
								scope = scope,
								LayoutOrder = 4,
								Size = UDim2.new(1, 0, 0, 28),
								Value = data.XPBar,
								Max = EconomyConfig.SP_XP_PER_SP,
								Text = text4,
							}),
							scope:New("TextLabel")({
								LayoutOrder = 5,
								Size = UDim2.new(1, 0, 0, 22),
								BackgroundTransparency = 1,
								Text = text5,
								Font = Theme.Menu.Fonts.Body,
								TextSize = 16,
								TextColor3 = Theme.Menu.TextMuted,
								TextXAlignment = Enum.TextXAlignment.Left,
							}),
							UIKit.Currency({
								scope = scope,
								LayoutOrder = 6,
								Amount = data.ZBucks,
								Size = UDim2.fromOffset(0, 38),
								ShowPlus = true,
								PaddingLeft = 10,
								PaddingRight = 5,
								StrokeColor3 = Theme.Menu.NavigationColors.Play.Accent,
								OnClick = data.OnZBucks,
							}),
						},
					}),
					scope:New("Frame")({
						Name = "ActionButtons",
						Position = UDim2.new(1, -20, 0, 76),
						AnchorPoint = Vector2.new(1, 0),
						Size = UDim2.fromOffset(210, 156),
						BackgroundTransparency = 1,
						[Children] = {
							scope:New("UIListLayout")({
								Padding = UDim.new(0, 8),
								SortOrder = Enum.SortOrder.LayoutOrder,
							}),
							actionButton(scope, {
								Name = "Respec",
								Text = `Respec ({commaFormat(EconomyConfig.RESPEC_ZBUCKS_COST)} Z$)`, Visible = data.RespecVisible, -- inferred equivalent call
								Colors = Theme.Menu.NavigationColors.Loadout,
								OnClick = data.OnRespec,
								LayoutOrder = 1,
							}),
							actionButton(scope, {
								Name = "Prestige",
								Text = text2,
								Visible = data.CanPrestige,
								Colors = Theme.Menu.NavigationColors.Shop,
								OnClick = data.OnPrestige,
								LayoutOrder = 2,
							}),
							UIKit.CategoryButton({
								scope = scope,
								Name = "Help",
								Size = UDim2.new(1, 0, 0, 42),
								LayoutOrder = 3,
								Text = "?  HOW TO EARN SP",
								Selected = true,
								AccentColor3 = v.Accent,
								SelectedBackgroundColor3 = v.Fill,
								SelectedTextColor3 = Theme.Menu.Text,
								SelectedStrokeColor3 = v.Accent,
								GradientColor = v.Gradient,
								TextMaxSize = 16,
								OnClick = function()
									open:set(true)
								end,
							}),
						},
					}),
				},
			}),
		},
	})

	UIKit.Modal({
		scope = scope,
		Parent = screenGui,
		Name = "SkillTreeHelp",
		Open = open,
		Dismissable = true,
		Title = "HOW TO EARN SKILL POINTS",
		Text = [[
• Play games to earn Skill XP based on your combat score. There is a daily cap.
• Some daily and weekly quests award SP.
• Quests don't count towards the daily cap.
• Prestige increases your SP cap and XP bonus.
• Reach max SP and spend it all to unlock Prestige.]],
		TextColor = Theme.Menu.TextMuted,
		Buttons = {
			{
				Text = "GOT IT",
				Color = Theme.Menu.NavigationColors.Map.Accent,
				BackgroundColor = Theme.Menu.NavigationColors.Map.Fill,
				GradientColor = Theme.Menu.NavigationColors.Map.Gradient,
			},
		},
	})
	screenGui:GetPropertyChangedSignal("Enabled"):Connect(function()
		if not screenGui.Enabled then
			open:set(false)
		end
	end)
	return screenGui
end