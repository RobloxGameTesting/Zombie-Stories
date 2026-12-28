local ContentProvider = game:GetService("ContentProvider")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Fusion = require(ReplicatedStorage.Packages.Fusion)
local fusion_utils = require(ReplicatedStorage.common.fusion_utils)
local BindUtil = require(ReplicatedStorage.common.BindUtil)
local Icons = require(ReplicatedStorage.common.ControlHints.Icons)
local BottomStack = require(ReplicatedStorage.common.HUDService.BottomStack)
local UIKit = require(ReplicatedStorage.common.ZS_Framework.UI.UIKit)
local Theme = require(ReplicatedStorage.common.ZS_Framework.UI.Theme)
local DialoguePortrait = require(script.Parent.DialoguePortrait)

local OnEvent = Fusion.OnEvent

local DialogueUI = {}
DialogueUI.__index = DialogueUI

local function selectedBackground(flag, style)
	if style == "cancel" then
		local fill = Theme.Menu.NavigationColors.Cancel.Fill
		return if flag then fill:Lerp(Color3.new(1, 1, 1), 0.08) else fill
	elseif flag then
		return Theme.Menu.Selected
	elseif style == "positive" then
		return Theme.Menu.NavigationColors.Play.Fill
	end
	return Theme.Menu.Panel
end

local function selectedStroke(flag, style) -- 1 equivalent call inferred from this helper
	if style == "cancel" then
		return Theme.Menu.NavigationColors.Cancel.Accent
	elseif flag then
		return Theme.Menu.Accent
	elseif style == "positive" then
		return Theme.Menu.Positive
	end
	return Theme.Menu.Border
end

function DialogueUI:_initialize()
	local callbacks = self._callbacks
	local scope = self._scope
	self._speaker = scope:Value("")
	self._portrait = scope:Value("")
	self._line = scope:Value("")
	self._visibleGraphemes = scope:Value(-1)
	self._options = scope:Value({})
	self._optionCount = scope:Value(0)
	self._selectedIndex = scope:Value(0)
	self._inputMethod = scope:Value(BindUtil.getInputMethod())
	self._stackOffset = scope:Value(0)

	local tween = scope:Tween(self._stackOffset, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out))

	local px = fusion_utils.usePx(scope, Vector2.new(1600, 900), 0.58, 0.5)
	local state = px(1)
	local computed = scope:Computed(function(use)
		return math.max(84, math.floor(use(state) * 104))
	end)
	local scopeComputed = scope:Computed(function(use)
		return math.max(84, math.floor(use(state) * 104))
	end)
	local computed2 = scope:Computed(function(use)
		return math.max(6, math.floor(use(state) * 8))
	end)
	local computed3 = scope:Computed(function(use)
		return math.max(32, math.floor(use(state) * 34))
	end)
	local computed4 = scope:Computed(function(use)
		local optionCount = use(self._optionCount)
		if optionCount == 0 then
			return 0
		end
		local clampedOptionCount = math.min(optionCount, 4)
		return clampedOptionCount * use(computed3) + math.max(clampedOptionCount - 1, 0) * 4 + 4
	end)
	local computed5 = scope:Computed(function(use): number
		if use(self._optionCount) == 0 or use(self._inputMethod) ~= "Gamepad" then
			return 0
		end
		return math.max(22, math.floor(use(state) * 26)) + 6
	end)
	local computed6 = scope:Computed(function(use)
		return use(scopeComputed) + use(computed4) + use(computed5)
	end)

	local children = scope:ForValues(self._options, function(_, scope, value)
		local computed = scope:Computed(function(use)
			return use(self._selectedIndex) == value.index
		end)

		local button = UIKit.Card({
			scope = scope,
			Name = "Option_" .. tostring(value.index),
			Size = scope:Computed(function(use)
				return UDim2.new(1, -2, 0, use(computed3))
			end),
			LayoutOrder = value.index,
			BackgroundColor3 = scope:Computed(function(use)
				return selectedBackground(use(computed), value.style)
			end),
			StrokeColor3 = scope:Computed(function(use)
				return selectedStroke(use(computed), value.style) -- inferred equivalent call
			end),
			StrokeHoverColor3 =
				if value.style == "cancel" then Theme.Menu.NavigationColors.Cancel.Accent else Theme.Menu.Accent,
			StrokeThickness = 2,
			GradientColor = if value.style == "cancel" then Theme.Menu.NavigationColors.Cancel.Gradient else nil,
			ZIndex = Theme.ZIndex.Modal + 6,
			OnClick = function()
				self:ActivateOption(value.index)
			end,
			Children = {
				scope:New("TextLabel")({
					Name = "Label",
					Size = UDim2.new(1, -20, 1, -8),
					Position = UDim2.fromOffset(10, 4),
					BackgroundTransparency = 1,
					Text = scope:Computed(function(use)
						if use(self._inputMethod) == "Gamepad" then
							return value.text
						end
						return string.format("%d. %s", value.index, value.text)
					end),
					Font = Theme.Menu.Fonts.Button,
					TextColor3 = Theme.Menu.Text,
					TextScaled = true,
					TextWrapped = true,
					TextXAlignment = Enum.TextXAlignment.Left,
					ZIndex = Theme.ZIndex.Modal + 7,
					[scope.Children] = {
						scope:New("UITextSizeConstraint")({
							MinTextSize = 11,
							MaxTextSize = 16,
						}),
					},
				}),
			},
		})
		button.Selectable = false
		self._buttons[value.index] = button
		table.insert(
			scope,
			button.Destroying:Connect(function()
				if self._buttons[value.index] == button then
					self._buttons[value.index] = nil
				end
			end)
		)

		return button
	end)

	local screenGui = scope:New("ScreenGui")({
		Name = "FusionDialogue",
		Parent = Players.LocalPlayer:WaitForChild("PlayerGui"),
		ResetOnSpawn = false,
		ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets,
		ClipToDeviceSafeArea = true,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		DisplayOrder = 30,
	})
	self.ScreenGui = screenGui

	scope:New("TextButton")({
		Name = "InputShield",
		Parent = screenGui,
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Text = "",
		AutoButtonColor = false,
		Selectable = false,
		ZIndex = Theme.ZIndex.Modal,
		[OnEvent("Activated")] = function()
			if self._callbacks.OnAdvance then
				self._callbacks.OnAdvance()
			end
		end,
	})

	fusion_utils.useEventListener(scope, BindUtil.InputMethodChanged, function(kind)
		if self._destroyed then
			return
		end
		self._inputMethod:set(kind)
		if Fusion.peek(self._optionCount) == 0 then
			return
		end
		self._selectedIndex:set(if kind == "Gamepad" then 1 else 0)
	end)

	local frame = scope:New("Frame")({
		Name = "DialogueBanner",
		Parent = screenGui,
		AnchorPoint = Vector2.new(0.5, 1),
		Position = scope:Computed(function(use): UDim2
			local clamped = math.max(48, math.floor(use(state) * 64))
			return UDim2.new(0.5, 0, 1, -(clamped + use(tween)))
		end),
		Size = scope:Computed(function(use)
			return UDim2.new(0.66, 0, 0, use(computed6))
		end),
		BackgroundTransparency = 1,
		ZIndex = Theme.ZIndex.Modal + 1,
		[scope.Children] = {
			scope:New("UISizeConstraint")({
				MinSize = Vector2.new(320, 84),
				MaxSize = Vector2.new(720, 340),
			}),
		},
	})
	self._bottomStack = BottomStack.Register({
		Name = "LobbyDialogue",
		Layer = BottomStack.Layers.Dialogue,
		Reserve = function()
			local clamped = math.max(48, math.floor(Fusion.peek(state) * 64))
			return clamped + frame.AbsoluteSize.Y
		end,
		Bottom = function(): number
			return math.max(48, math.floor(Fusion.peek(state) * 64))
		end,
		Apply = function(p)
			self._stackOffset:set(p)
		end,
	})
	table.insert(scope, function()
		if self._bottomStack then
			self._bottomStack:Destroy()
			self._bottomStack = nil
		end
	end)
	self._bottomStack:SetOccupying(true)
	table.insert(
		scope,
		frame:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
			if not self._destroyed and self._bottomStack then
				self._bottomStack:Invalidate()
			end
		end)
	)

	local card = UIKit.Card({
		scope = scope,
		Name = "PortraitPanel",
		Parent = frame,
		Position = UDim2.fromScale(0, 0),
		Size = scope:Computed(function(use)
			return UDim2.fromOffset(use(computed), use(scopeComputed))
		end),
		BackgroundColor3 = Theme.Menu.PanelDeep,
		StrokeColor3 = Theme.Menu.Border,
		StrokeThickness = 2,
		ClipsDescendants = true,
		ZIndex = Theme.ZIndex.Modal + 2,
	})

	scope:New("ImageLabel")({
		Name = "Portrait",
		Parent = card,
		Position = UDim2.fromOffset(8, 8),
		Size = UDim2.new(1, -16, 1, -16),
		BackgroundColor3 = Theme.Menu.PanelInset,
		BackgroundTransparency = 0,
		Image = self._portrait,
		ScaleType = Enum.ScaleType.Crop,
		Visible = scope:Computed(function(use)
			return use(self._portrait) ~= ""
		end),
		ZIndex = Theme.ZIndex.Modal + 4,
		[scope.Children] = {
			scope:New("UICorner")({
				CornerRadius = UDim.new(0, math.max(2, Theme.Menu.CornerRadius - 2)),
			}),
		},
	})
	local computed7 = scope:Computed(function(use)
		return use(self._portrait) == ""
	end)

	local dialoguePortrait = DialoguePortrait.create(scope, card, callbacks.Npc, computed7, Theme.ZIndex.Modal + 3)

	scope:New("TextLabel")({
		Name = "PortraitFallback",
		Parent = card,
		Position = UDim2.fromOffset(8, 8),
		Size = UDim2.new(1, -16, 1, -16),
		BackgroundColor3 = Theme.Menu.PanelInset,
		BackgroundTransparency = 0,
		Text = scope:Computed(function(use): string
			local speaker = use(self._speaker)
			return speaker == "" and "?" or string.sub(speaker, 1, 1)
		end),
		Font = Theme.Menu.Fonts.Title,
		TextColor3 = Theme.Menu.Accent,
		TextScaled = true,
		Visible = scope:Computed(function(use)
			return use(self._portrait) == "" and not dialoguePortrait
		end),
		ZIndex = Theme.ZIndex.Modal + 4,
		[scope.Children] = {
			scope:New("UICorner")({
				CornerRadius = UDim.new(0, math.max(2, Theme.Menu.CornerRadius - 2)),
			}),
			scope:New("UITextSizeConstraint")({ MaxTextSize = 72 }),
		},
	})

	local position = scope:Computed(function(use)
		return UDim2.fromOffset(use(computed) + use(computed2), 0)
	end)
	local size = scope:Computed(function(use)
		return UDim2.new(1, -(use(computed) + use(computed2)), 0, use(scopeComputed))
	end)
	local card2 = UIKit.Card({
		scope = scope,
		Name = "TextPanel",
		Parent = frame,
		Position = position,
		Size = size,
		BackgroundColor3 = Theme.Menu.PanelDeep,
		StrokeColor3 = Theme.Menu.Border,
		StrokeThickness = 2,
		ClipsDescendants = true,
		ZIndex = Theme.ZIndex.Modal + 2,
	})

	scope:New("TextLabel")({
		Name = "Speaker",
		Parent = card2,
		Position = UDim2.fromScale(0.055, 0.08),
		Size = UDim2.fromScale(0.89, 0.25),
		BackgroundTransparency = 1,
		Text = self._speaker,
		Font = Theme.Menu.Fonts.Title,
		TextColor3 = Theme.Menu.Accent,
		TextScaled = true,
		TextStrokeColor3 = Theme.Menu.HeaderStroke,
		TextStrokeTransparency = 0.1,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Center,
		ZIndex = Theme.ZIndex.Modal + 5,
		[scope.Children] = {
			scope:New("UITextSizeConstraint")({ MinTextSize = 12, MaxTextSize = 26 }),
		},
	})

	scope:New("TextLabel")({
		Name = "Body",
		Parent = card2,
		Position = UDim2.fromScale(0.055, 0.32),
		Size = UDim2.fromScale(0.89, 0.58),
		BackgroundTransparency = 1,
		Text = self._line,
		MaxVisibleGraphemes = self._visibleGraphemes,
		Font = Theme.Menu.Fonts.Body,
		TextColor3 = Theme.Menu.Text,
		TextScaled = true,
		TextWrapped = true,
		TextStrokeColor3 = Theme.Menu.HeaderStroke,
		TextStrokeTransparency = 0.1,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		ZIndex = Theme.ZIndex.Modal + 5,
		[scope.Children] = {
			scope:New("UITextSizeConstraint")({ MinTextSize = 11, MaxTextSize = 19 }),
		},
	})

	self._optionsFrame = UIKit.ScrollList({
		scope = scope,
		Name = "Options",
		Parent = frame,
		Position = scope:Computed(function(use)
			return UDim2.fromOffset(use(computed) + use(computed2), use(scopeComputed) + 4)
		end),
		Size = scope:Computed(function(use)
			return UDim2.new(1, -(use(computed) + use(computed2)), 0, use(computed4))
		end),
		Visible = scope:Computed(function(use)
			return use(self._optionCount) > 0
		end),
		Padding = UDim.new(0, 4),
		CanvasPadding = 0,
		ContentPadding = 2,
		ScrollBarThickness = 3,
		ZIndex = Theme.ZIndex.Modal + 6,
		Children = children,
	})
	self._optionsFrame.Selectable = false

	local function hintIcon(p, xOffset)
		return scope:New("ImageLabel")({
			Name = "Icon",
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, xOffset, 0.5, 0),
			Size = UDim2.new(0, 22, 1, -4),
			BackgroundTransparency = 1,
			Image = scope:Computed(function(use)
				use(self._inputMethod)
				return Icons.Resolve(p, false)
			end),
			ScaleType = Enum.ScaleType.Fit,
			ZIndex = Theme.ZIndex.Modal + 7,
		})
	end

	local function hintLabel(text, xOffset)
		return scope:New("TextLabel")({
			Name = "Text",
			Position = UDim2.fromOffset(xOffset, 0),
			Size = UDim2.new(1, -xOffset, 1, 0),
			BackgroundTransparency = 1,
			Text = text,
			Font = Theme.Menu.Fonts.Body,
			TextColor3 = Theme.Menu.Text,
			TextScaled = true,
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = Theme.ZIndex.Modal + 7,
			[scope.Children] = {
				scope:New("UITextSizeConstraint")({ MinTextSize = 10, MaxTextSize = 14 }),
			},
		})
	end

	local function hintItem(p, text, layoutOrder)
		return scope:New("Frame")({
			BackgroundTransparency = 1,
			Size = UDim2.new(1 / 3, -4, 1, 0),
			LayoutOrder = layoutOrder,
			[scope.Children] = {
				hintIcon(p, 0),
				hintLabel(text, 26),
			},
		})
	end

	local function navigationHint()
		return scope:New("Frame")({
			BackgroundTransparency = 1,
			Size = UDim2.new(1 / 3, -4, 1, 0),
			LayoutOrder = 1,
			[scope.Children] = {
				hintIcon(Enum.KeyCode.DPadUp, 0),
				hintIcon(Enum.KeyCode.DPadDown, 24),
				hintLabel("Navigate", 50),
			},
		})
	end

	scope:New("Frame")({
		Name = "GamepadHints",
		Parent = frame,
		Position = scope:Computed(function(use)
			return UDim2.fromOffset(use(computed) + use(computed2), use(scopeComputed) + use(computed4) + 6)
		end),
		Size = scope:Computed(function(use)
			return UDim2.new(1, -(use(computed) + use(computed2)), 0, math.max(0, use(computed5) - 6))
		end),
		BackgroundTransparency = 1,
		Visible = scope:Computed(function(use)
			return use(self._optionCount) > 0 and use(self._inputMethod) == "Gamepad"
		end),
		ZIndex = Theme.ZIndex.Modal + 6,
		[scope.Children] = {
			scope:New("UIListLayout")({
				FillDirection = Enum.FillDirection.Horizontal,
				HorizontalAlignment = Enum.HorizontalAlignment.Left,
				SortOrder = Enum.SortOrder.LayoutOrder,
			}),
			navigationHint(),
			hintItem(Enum.KeyCode.ButtonA, "Select", 2),
			hintItem(Enum.KeyCode.ButtonB, "Leave", 3),
		},
	})

	local sound = scope:New("Sound")({
		Name = "TypewriterClick",
		Parent = screenGui,
		SoundId = callbacks.ClickSound,
		Volume = 0.12,
		PlaybackSpeed = 1.05,
	})
	self._clickSound = sound
	task.spawn(function()
		pcall(function()
			ContentProvider:PreloadAsync({ sound })
		end)
	end)
end

function DialogueUI.new(callbacks)
	local self = setmetatable({
		_callbacks = callbacks or {},
		_destroyed = false,
		_buttons = {},
		_scope = Fusion.scoped(Fusion, fusion_utils),
	}, DialogueUI)
	local success, result = pcall(self._initialize, self)
	if not success then
		local success2, result2 = pcall(self.Destroy, self)
		if not success2 then
			warn("[DialogueUI] Failed to clean up initialization:", result2)
		end
		error(result, 0)
	end
	return self
end

function DialogueUI:SetSpeaker(value: string?)
	self._speaker:set(value or "")
end

function DialogueUI:SetPortrait(value: string?)
	self._portrait:set(value or "")
end

function DialogueUI:SetLine(value: string?, p)
	self._line:set(value or "")
	self._visibleGraphemes:set(if p == nil then -1 else p)
end

function DialogueUI:SetVisibleGraphemes(visibleGraphemes)
	self._visibleGraphemes:set(visibleGraphemes)
end

function DialogueUI:PlayTypeSound()
	if self._clickSound and self._clickSound.Parent then
		self._clickSound.TimePosition = 0
		self._clickSound:Play()
	end
end

function DialogueUI:SetOptions(list, optionCallback)
	self._buttons = {}
	self._optionCallback = optionCallback
	self._selectedIndex:set(0)
	self._optionsFrame.CanvasPosition = Vector2.new(0, 0)
	self._optionCount:set(#list)
	self._options:set(list)
end

function DialogueUI:ClearOptions()
	self._optionCallback = nil
	self._buttons = {}
	self._selectedIndex:set(0)
	self._optionCount:set(0)
	self._options:set({})
end

function DialogueUI:SetSelectedIndex(selectedIndex)
	if self._destroyed then
		return
	end
	self._selectedIndex:set(selectedIndex)
	if selectedIndex < 1 then
		return
	end
	task.defer(function()
		if self._destroyed then
			return
		end
		local optionsFrame = self._optionsFrame
		local button = self._buttons[selectedIndex]
		if not (optionsFrame and optionsFrame.Parent and button and button.Parent) then
			return
		end
		local y = button.AbsolutePosition.Y - optionsFrame.AbsolutePosition.Y + optionsFrame.CanvasPosition.Y
		local y2 = y + button.AbsoluteSize.Y
		local y3 = optionsFrame.CanvasPosition.Y + optionsFrame.AbsoluteWindowSize.Y
		if y < optionsFrame.CanvasPosition.Y then
			optionsFrame.CanvasPosition = Vector2.new(0, math.max(0, y))
		elseif y2 > y3 then
			optionsFrame.CanvasPosition = Vector2.new(0, math.max(0, y2 - optionsFrame.AbsoluteWindowSize.Y))
		end
	end)
end

function DialogueUI:GetSelectedIndex()
	return Fusion.peek(self._selectedIndex)
end

function DialogueUI:ActivateOption(index)
	if self._destroyed or index < 1 or index > Fusion.peek(self._optionCount) then
		return
	end
	if self._optionCallback then
		self._optionCallback(index)
	end
end

function DialogueUI:Destroy()
	if self._destroyed then
		return
	end
	self._destroyed = true
	self._callbacks = {}
	self._optionCallback = nil
	if self.ScreenGui then
		self.ScreenGui.Enabled = false
	end
	self._scope:doCleanup()
end

return DialogueUI