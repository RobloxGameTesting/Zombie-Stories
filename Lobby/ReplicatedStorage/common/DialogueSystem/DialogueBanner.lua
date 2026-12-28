local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Fusion = require(ReplicatedStorage.Packages.Fusion)
local fusion_utils = require(ReplicatedStorage.common.fusion_utils)
local UIKit = require(ReplicatedStorage.common.ZS_Framework.UI.UIKit)
local Theme = require(ReplicatedStorage.common.ZS_Framework.UI.Theme)
local DialoguePortrait = require(ReplicatedStorage.common.DialogueSystem.DialoguePortrait)
local DialogueDefaults = require(ReplicatedStorage.common.DialogueSystem.DialogueDefaults)

local DialogueBanner = {}
DialogueBanner.__index = DialogueBanner

function DialogueBanner.new(guiObject, speakers, options)
	options = options or {}
	local self = setmetatable({}, DialogueBanner)
	local scope = Fusion.scoped(Fusion, fusion_utils)
	self._scope = scope
	self._speakers = speakers
	self._destroyed = false
	self._speakerKey = scope:Value("")
	self._speakerName = scope:Value("")
	self._line = scope:Value("")
	self._visibleGraphemes = scope:Value(-1)
	self._visible = scope:Value(false)
	self._suppressed = scope:Value(false)

	local px = fusion_utils.usePx(scope, Vector2.new(1600, 900), 0.58, 0.5)
	local result = px(1)
	local computed = scope:Computed(function(use)
		return math.max(
			if options.Compact then 64 else 84,
			math.floor(use(result) * (options.Compact and 84 or 104))
		)
	end)

	local value = scope:Value(if guiObject:IsA("GuiObject") then guiObject.AbsoluteSize.X else 1600)
	if guiObject:IsA("GuiObject") then
		table.insert(
			scope,
			guiObject:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
				value:set(guiObject.AbsoluteSize.X)
			end)
		)
	end

	local scopeComputed = scope:Computed(function(use): number
		if options.Compact and use(value) < 500 then
			return 112
		end
		return math.max(
			if options.Compact then 64 else 84,
			math.floor(use(result) * (options.Compact and 84 or 104))
		)
	end)

	local computed2 = scope:Computed(function(use)
		return math.max(6, math.floor(use(result) * 8))
	end)

	local frame = scope:New("Frame")({
		Name = "DialogueBanner",
		Parent = guiObject,
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, if options.Compact then 0.78 else 0.9, -8),
		Size = scope:Computed(function(use)
			return UDim2.new(
				if options.Compact then 1 else 0.66,
				if options.Compact then -32 else 0,
				0,
				use(scopeComputed)
			)
		end),
		BackgroundTransparency = 1,
		Visible = scope:Computed(function(use)
			return use(self._visible) and not use(self._suppressed)
		end),
		ZIndex = Theme.ZIndex.Modal + 1,
		[scope.Children] = {
			scope:New("UISizeConstraint")({
				MinSize = if options.Compact then Vector2.new(240, 64) else Vector2.new(320, 84),
				MaxSize = Vector2.new(720, 160),
			}),
		},
	})

	local card = UIKit.Card({
		scope = scope,
		Name = "PortraitPanel",
		Parent = frame,
		Size = scope:Computed(function(use)
			return UDim2.fromOffset(use(computed), use(scopeComputed))
		end),
		BackgroundColor3 = Theme.Menu.PanelDeep,
		StrokeColor3 = Theme.Menu.Border,
		StrokeThickness = 2,
		ClipsDescendants = true,
		ZIndex = Theme.ZIndex.Modal + 2,
	})

	local dialoguePortraits = {}
	for k, speaker in pairs(speakers) do
		local computed3 = scope:Computed(function(use)
			return use(self._speakerKey) == k
		end)
		dialoguePortraits[k] = DialoguePortrait.create(scope, card, speaker.model, computed3, Theme.ZIndex.Modal + 3)
	end

	scope:New("TextLabel")({
		Name = "PortraitFallback",
		Parent = card,
		Position = UDim2.fromOffset(8, 8),
		Size = UDim2.new(1, -16, 1, -16),
		BackgroundColor3 = Theme.Menu.PanelInset,
		BackgroundTransparency = 0,
		Text = scope:Computed(function(use): string
			local speakerName = use(self._speakerName)
			return speakerName == "" and "?" or string.sub(speakerName, 1, 1)
		end),
		Font = Theme.Menu.Fonts.Title,
		TextColor3 = Theme.Menu.Accent,
		TextScaled = true,
		Visible = scope:Computed(function(use)
			local speakerKey = use(self._speakerKey)
			return use(self._visible) and not dialoguePortraits[speakerKey]
		end),
		ZIndex = Theme.ZIndex.Modal + 4,
		[scope.Children] = {
			scope:New("UICorner")({
				CornerRadius = UDim.new(0, math.max(2, Theme.Menu.CornerRadius - 2)),
			}),
			scope:New("UITextSizeConstraint")({ MaxTextSize = 72 }),
		},
	})

	local card2 = UIKit.Card({
		scope = scope,
		Name = "TextPanel",
		Parent = frame,
		Position = scope:Computed(function(use)
			return UDim2.fromOffset(use(computed) + use(computed2), 0)
		end),
		Size = scope:Computed(function(use)
			return UDim2.new(1, -(use(computed) + use(computed2)), 0, use(scopeComputed))
		end),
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
		Text = self._speakerName,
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
		RichText = options.RichText == true,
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

	local sound = scope:New("Sound")({
		Name = "TypewriterClick",
		Parent = guiObject,
		SoundId = DialogueDefaults.ClickSound,
		Volume = 0.12,
		PlaybackSpeed = 1.05,
	})
	self._clickSound = sound

	return self
end

function DialogueBanner:Show(key: string, p: string, flag: boolean?)
	if self._destroyed then
		return
	end
	local speaker = self._speakers and self._speakers[key]
	self._speakerKey:set(key)
	self._speakerName:set(flag and "???" or speaker and speaker.name or "???")
	self._line:set(p)
	self._visibleGraphemes:set(0)
	self._visible:set(true)
end

function DialogueBanner:SetVisibleGraphemes(visibleGraphemes: number)
	if not self._destroyed then
		self._visibleGraphemes:set(visibleGraphemes)
	end
end

function DialogueBanner:GetPreloadAssets()
	if self._clickSound and self._clickSound.Parent then
		return { self._clickSound }
	end
	return {}
end

function DialogueBanner:PlayTypeSound()
	if self._clickSound and self._clickSound.Parent then
		self._clickSound.TimePosition = 0
		self._clickSound:Play()
	end
end

function DialogueBanner:SetSuppressed(suppressed: boolean)
	if not self._destroyed then
		self._suppressed:set(suppressed)
	end
end

function DialogueBanner:Hide()
	if not self._destroyed then
		self._visible:set(false)
	end
end

function DialogueBanner:Destroy()
	if self._destroyed then
		return
	end
	self._destroyed = true
	self._scope:doCleanup()
end

return DialogueBanner