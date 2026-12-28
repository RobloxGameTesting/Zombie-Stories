local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Fusion = require(ReplicatedStorage.Packages.Fusion)
local LobbyUISpring = require(ReplicatedStorage.common.LobbyUISpring)
local Children = Fusion.Children

local PlayerDatabase = require("../../Data/PlayerDatabase")
local SkillTreeData = require("@game/ReplicatedStorage/common/skillTree/SkillTreeData")
local EconomyConfig = require("@game/ReplicatedStorage/common/skillTree/config/EconomyConfig")

local SP_XP_PER_SP = EconomyConfig.SP_XP_PER_SP

local udim = UDim2.new(0, -280, 0.45, 0)
local udim_2 = UDim2.new(0, 16, 0.45, 0)

local color = Color3.fromRGB(20, 20, 30)
local color2 = Color3.fromRGB(40, 40, 50)
local color3 = Color3.fromRGB(38, 175, 255)
local color4 = Color3.fromRGB(180, 180, 200)
local color5 = Color3.fromRGB(38, 175, 255)
local color6 = Color3.fromRGB(100, 210, 255)
local color7 = Color3.fromRGB(255, 200, 100)

local scope = Fusion.scoped(Fusion)
local list = {}
local debounce = false

local text = scope:Value(`0 / {SP_XP_PER_SP}`)
local value = scope:Value(0)
local scopeText = scope:Value("")
local visible = scope:Value(false)
local text2 = scope:Value("")
local scopeVisible = scope:Value(false)

local lobbyUISpring = LobbyUISpring(scope, value, 20, 1)

local frame = scope:New("Frame")({
	Name = "SkillXPPopup",
	Size = UDim2.new(0, 250, 0, 76),
	Position = udim,
	AnchorPoint = Vector2.new(0, 0.5),
	BackgroundColor3 = color,
	BackgroundTransparency = 0.15,
	BorderSizePixel = 0,

	[Children] = {
		scope:New("UICorner")({ CornerRadius = UDim.new(0, 8) }),
		scope:New("UIPadding")({
			PaddingTop = UDim.new(0, 8),
			PaddingBottom = UDim.new(0, 8),
			PaddingLeft = UDim.new(0, 12),
			PaddingRight = UDim.new(0, 12),
		}),

		scope:New("Frame")({
			Name = "HeaderRow",
			Size = UDim2.new(1, 0, 0, 16),
			Position = UDim2.new(0, 0, 0, 0),
			BackgroundTransparency = 1,

			[Children] = {
				scope:New("TextLabel")({
					Name = "Header",
					Size = UDim2.new(0.5, 0, 1, 0),
					BackgroundTransparency = 1,
					Font = Enum.Font.GothamBold,
					Text = "SKILL XP",
					TextColor3 = color4,
					TextSize = 12,
					TextXAlignment = Enum.TextXAlignment.Left,
				}),

				scope:New("TextLabel")({
					Name = "GainLabel",
					Size = UDim2.new(0.5, 0, 1, 0),
					Position = UDim2.new(0.5, 0, 0, 0),
					BackgroundTransparency = 1,
					Font = Enum.Font.GothamBold,
					Text = scopeText,
					TextColor3 = color6,
					TextSize = 12,
					TextXAlignment = Enum.TextXAlignment.Right,
					Visible = visible,
				}),
			},
		}),

		scope:New("TextLabel")({
			Name = "Counter",
			Size = UDim2.new(1, 0, 0, 18),
			Position = UDim2.new(0, 0, 0, 18),
			BackgroundTransparency = 1,
			Font = Enum.Font.GothamBold,
			Text = text,
			TextColor3 = color5,
			TextSize = 16,
			TextXAlignment = Enum.TextXAlignment.Left,
		}),

		scope:New("Frame")({
			Name = "BarBG",
			Size = UDim2.new(1, 0, 0, 8),
			Position = UDim2.new(0, 0, 0, 40),
			BackgroundColor3 = color2,
			BorderSizePixel = 0,

			[Children] = {
				scope:New("UICorner")({ CornerRadius = UDim.new(0.5, 0) }),

				scope:New("Frame")({
					Name = "Fill",
					Size = scope:Computed(function(use)
						return UDim2.new(use(lobbyUISpring), 0, 1, 0)
					end),
					BackgroundColor3 = color3,
					BorderSizePixel = 0,

					[Children] = {
						scope:New("UICorner")({ CornerRadius = UDim.new(0.5, 0) }),
					},
				}),
			},
		}),

		scope:New("TextLabel")({
			Name = "SPLabel",
			Size = UDim2.new(1, 0, 0, 16),
			Position = UDim2.new(0, 0, 0, 52),
			BackgroundTransparency = 1,
			Font = Enum.Font.GothamBlack,
			Text = text2,
			TextColor3 = color7,
			TextSize = 14,
			TextXAlignment = Enum.TextXAlignment.Center,
			Visible = scopeVisible,
		}),
	},
})

local _screenGui = scope:New("ScreenGui")({
	Parent = PlayerDatabase.PlayerGui,
	Name = "SkillXPPopupGui",
	DisplayOrder = 8,
	ResetOnSpawn = false,
	IgnoreGuiInset = true,
	[Children] = { frame },
})

local function tweenPosition(position: UDim2, duration: number, easingDirection)
	local tween = TweenService:Create(frame, TweenInfo.new(duration, Enum.EasingStyle.Quad, easingDirection), {
		Position = position,
	})
	tween:Play()
	tween.Completed:Wait()
end

local function animateSegment(p: number, p2: number, p3: number)
	local v = p
	while v < p2 do
		v = math.min(v + p3, p2)
		text:set(`{math.floor(v)} / {SP_XP_PER_SP}`)
		value:set(v / SP_XP_PER_SP)
		task.wait(0.03)
	end
end

local function animateXP(oldXP: number, newXP: number, count: number)
	local v
	if count > 0 then
		v = SP_XP_PER_SP - oldXP + newXP + (count - 1) * SP_XP_PER_SP
	else
		v = newXP - oldXP
	end

	local clamped = math.max(1, v / 40)

	if count > 0 then
		local currentOldXP = oldXP

		for i = 1, count do
			animateSegment(currentOldXP, SP_XP_PER_SP, clamped)

			text2:set(count == 1 and "+1 SP!" or `+{i} SP!`)
			scopeVisible:set(true)
			task.wait(0.6)
			scopeVisible:set(false)

			currentOldXP = 0
			value:set(0)
			text:set(`0 / {SP_XP_PER_SP}`)
		end

		if newXP > 0 then
			animateSegment(0, newXP, clamped)
		end
	else
		animateSegment(oldXP, newXP, clamped)
	end
end

local function showPopup(oldXP: number, newXP: number, oldSP: number, newSP: number)
	local count = newSP - oldSP

	local v
	if count > 0 then
		v = SP_XP_PER_SP - oldXP + newXP + (count - 1) * SP_XP_PER_SP
	else
		v = newXP - oldXP
	end

	if v <= 0 then
		return
	end

	text:set(`{oldXP} / {SP_XP_PER_SP}`)
	value:set(oldXP / SP_XP_PER_SP)
	scopeText:set(`+{v} XP`)
	visible:set(true)
	scopeVisible:set(false)

	tweenPosition(udim_2, 0.35, Enum.EasingDirection.Out)

	task.wait(0.2)

	animateXP(oldXP, newXP, count)

	task.wait(1.5)

	visible:set(false)
	scopeVisible:set(false)
	tweenPosition(udim, 0.3, Enum.EasingDirection.In)
end

local function processQueue()
	if debounce then
		return
	end

	debounce = true

	while #list > 0 do
		local v = table.remove(list, 1)
		showPopup(v.oldXP, v.newXP, v.oldSP, v.newSP)

		if #list > 0 then
			task.wait(0.3)
		end
	end

	debounce = false
end

SkillTreeData.XPChanged:Connect(function(oldXP: number, newXP: number, oldSP: number, newSP: number)
	table.insert(list, {
		oldXP = oldXP,
		newXP = newXP,
		oldSP = oldSP,
		newSP = newSP,
	})

	task.spawn(processQueue)
end)

return {}