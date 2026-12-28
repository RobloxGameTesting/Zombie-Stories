local Dialogue = {}
local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")
local TextService = game:GetService("TextService")
local BottomStack = require(game.ReplicatedStorage.common.HUDService.BottomStack)
local dialogue = script:WaitForChild("Dialogue")
local frame = dialogue:WaitForChild("Frame")
local dialogueSliceFrame = frame:WaitForChild("DialogueSliceFrame")
local dialogueFrame = dialogueSliceFrame:WaitForChild("DialogueFrame")
local speach = dialogueFrame:WaitForChild("Speach")
local speaker = dialogueFrame:WaitForChild("Speaker")
local speakerPhotoFrame = frame:WaitForChild("SpeakerPhotoFrame")
local innerFrame = speakerPhotoFrame:WaitForChild("InnerFrame")
local photo = innerFrame:WaitForChild("Photo")
local PlayerGui = game.Players.LocalPlayer:WaitForChild("PlayerGui")
dialogue.Parent = PlayerGui
speach.Text = ""

local v = 0
local flag = false
local flag2 = false
local currentValue
local v2 = false

local count = 0

local udim = UDim2.new(0, 0, 0, 0)
local udim_2 = UDim2.new(-1, 0, 0, 0)
local udim_3 = UDim2.new(0.5, 0, 1, 0)

local screenInsets = dialogue.ScreenInsets
local function dialogueTarget(): UDim2
	local rooftopDialogueBottom = PlayerGui:GetAttribute("RooftopDialogueBottom")
	if rooftopDialogueBottom then
		local y = rooftopDialogueBottom - frame.Size.Y
		return UDim2.new(0.5, 0, y.Scale, y.Offset)
	end

	return UDim2.new(0.5, 0, 1, -frame.AbsoluteSize.Y - dialogue.AbsoluteSize.Y * 0.04 - v)
end

local function snapToRoof() -- 2 equivalent calls inferred from this helper
	dialogue.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets
	local position = dialogueTarget()

	frame:TweenPosition(position, Enum.EasingDirection.Out, Enum.EasingStyle.Quad, 0, true)
	frame.Position = position
end

local function fitAboveLetterbox()
	if PlayerGui:GetAttribute("RooftopDialogueBottom") then
		if flag then
			snapToRoof() -- inferred equivalent call
		else
			dialogue.ScreenInsets = Enum.ScreenInsets.DeviceSafeInsets
		end
	else
		dialogue.ScreenInsets = screenInsets
		if flag and not flag2 then
			frame:TweenPosition(dialogueTarget(), Enum.EasingDirection.Out, Enum.EasingStyle.Quad, 0.2, true)
		end
	end
end
PlayerGui:GetAttributeChangedSignal("RooftopDialogueBottom"):Connect(function()
	if flag2 and speach.MaxVisibleGraphemes > 0 and not PlayerGui:GetAttribute("RooftopDialogueBottom") then
		currentValue = nil
		speach.MaxVisibleGraphemes = 0
	end
	fitAboveLetterbox()
end)
fitAboveLetterbox()

local result = BottomStack.Register({
	Name = "LegacyDialogue",
	Layer = BottomStack.Layers.Dialogue,
	Reserve = function()
		return dialogue.AbsoluteSize.Y * 0.04 + frame.AbsoluteSize.Y
	end,
	Bottom = function()
		return dialogue.AbsoluteSize.Y * 0.04
	end,
	Apply = function(p, flag3)
		v = p
		if not flag then
			return
		end
		if PlayerGui:GetAttribute("RooftopDialogueBottom") then
			snapToRoof() -- inferred equivalent call
		elseif flag2 then
			return
		elseif flag3 then
			frame:TweenPosition(dialogueTarget(), Enum.EasingDirection.Out, Enum.EasingStyle.Quad, 0.25, true)
		else
			frame.Position = dialogueTarget()
		end
	end,
})

frame:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
	result:Invalidate()
end)
dialogue:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
	result:Invalidate()
end)

local LocalizationService = game:GetService("LocalizationService")
local success, result2 = pcall(function()
	return LocalizationService:GetTranslatorForPlayerAsync(game.Players.LocalPlayer)
end)

local frames = {}

for i = 0, 9 do
	local frame2 = Instance.new("Frame")
	frame2.BackgroundColor3 = Color3.fromRGB(10, 45, 47)
	frame2.Size = UDim2.new(1, 0, 0.05, 0)
	frame2.BorderSizePixel = 0
	frame2.BackgroundTransparency = 0.8
	frame2.BackgroundColor3 = Color3.new()
	frame2.ZIndex = 2
	frame2.Parent = innerFrame
	frames[i] = frame2
end

local startTime = tick()
local step = 1 / #frames
game:GetService("RunService").Heartbeat:connect(function()
	for i, frame in pairs(frames) do
		frame.Position = UDim2.new(0, 0, (((tick() - startTime) * 0.4 + step * i) % 1.1 - 0.2) * 1.1, 0)
	end
end)

game.ReplicatedStorage.common:WaitForChild("Remotes")
	:WaitForChild("Net").OnClientEvent:connect(function(kind, kind2, p, text, _)
	if kind == "Dialogue" and not v2 then
		if kind2 == "Open" then
			Dialogue:Open(p, text)
		elseif kind2 == "Close" then
			Dialogue:Close()
		elseif kind2 == "Talk" then
			Dialogue:Talk(p)
		elseif kind2 == "Set" then
			Dialogue:Set(p, text)
		end
	end
end)

local scope
local function clearPortrait() -- 2 equivalent calls inferred from this helper
	if scope then
		scope:doCleanup()
		scope = nil
	end
end

function Dialogue:Set(image, text)
	clearPortrait() -- inferred equivalent call
	if type(image) == "string" and image:sub(1, 4) == "rig:" then
		photo.Image = ""
		local ReplicatedStorage = game:GetService("ReplicatedStorage")
		local chapter = ReplicatedStorage:FindFirstChild("chapter")
		local dialoguePortraits = chapter and chapter:FindFirstChild("DialoguePortraits")
		local dialoguePortrait = dialoguePortraits and dialoguePortraits:FindFirstChild(image:sub(5))
		if dialoguePortrait then
			local Fusion = require(ReplicatedStorage.Packages.Fusion)
			scope = Fusion.scoped(Fusion)
			local DialoguePortrait = require(ReplicatedStorage.common.DialogueSystem.DialoguePortrait)
			DialoguePortrait.create(scope, innerFrame, dialoguePortrait, true, photo.ZIndex)
			local npcPortrait = innerFrame:FindFirstChild("NpcPortrait")
			if npcPortrait then
				npcPortrait.AnchorPoint = photo.AnchorPoint
				npcPortrait.Position, npcPortrait.Size = photo.Position, photo.Size
			end
		end
	elseif image then
		photo.Image = image
	end
	if text then
		speaker.Text = text
	end
end

local function roofLayoutReady(): boolean
	local rooftopDialogueBottom = PlayerGui:GetAttribute("RooftopDialogueBottom")
	if not rooftopDialogueBottom then
		return not flag2
	end
	local absoluteSize = speach.AbsoluteSize
	local rooftopDialogueLetterbox = CollectionService:GetTagged("RooftopDialogueLetterbox")[1]
	if
		not rooftopDialogueLetterbox
		or not rooftopDialogueLetterbox.Parent.Enabled
		or rooftopDialogueLetterbox.AbsoluteSize.Y <= 0
	then
		return false
	end
	local y = dialogue.AbsolutePosition.Y
		+ dialogue.AbsoluteSize.Y * rooftopDialogueBottom.Scale
		+ rooftopDialogueBottom.Offset
	return frame.Position == dialogueTarget()
		and dialogue.ScreenInsets == Enum.ScreenInsets.DeviceSafeInsets
		and dialogue.AbsoluteSize.Y > 0
		and absoluteSize.X > 0
		and absoluteSize.Y > 0
		and speach.AbsolutePosition.Y + absoluteSize.Y <= math.min(y, rooftopDialogueLetterbox.AbsolutePosition.Y) + 1
end

local function textArea()
	local absoluteSize = speach.AbsoluteSize
	local uiPadding = speach:FindFirstChildOfClass("UIPadding")
	if uiPadding then
		absoluteSize -= Vector2.new(
			uiPadding.PaddingLeft.Scale * absoluteSize.X
				+ uiPadding.PaddingLeft.Offset
				+ uiPadding.PaddingRight.Scale * absoluteSize.X
				+ uiPadding.PaddingRight.Offset,
			uiPadding.PaddingTop.Scale * absoluteSize.Y
				+ uiPadding.PaddingTop.Offset
				+ uiPadding.PaddingBottom.Scale * absoluteSize.Y
				+ uiPadding.PaddingBottom.Offset
		)
	end
	return absoluteSize
end

local function textHeight(text, size, width)
	local getTextBoundsParams = Instance.new("GetTextBoundsParams")
	local fontFace = speach.FontFace
	getTextBoundsParams.Text = text
	getTextBoundsParams.Font = fontFace
	getTextBoundsParams.Size = size
	getTextBoundsParams.Width = width
	getTextBoundsParams.RichText = speach.RichText
	local success, textBoundsAsync = pcall(TextService.GetTextBoundsAsync, TextService, getTextBoundsParams)
	if success then
		return textBoundsAsync.Y
	end
	return TextService:GetTextSize(text, size, Enum.Font.GothamSemibold, Vector2.new(width, math.huge)).Y
end

local function getFontSize(text)
	local absoluteSize = textArea()
	if absoluteSize.X <= 0 or absoluteSize.Y <= 0 then
		return 6
	end
	local foundMidpoint, v = 6, 50
	while foundMidpoint < v do
		local midpoint = math.ceil((foundMidpoint + v) / 2)
		if textHeight(text, midpoint, absoluteSize.X) <= absoluteSize.Y then
			foundMidpoint = midpoint
		else
			v = midpoint - 1
		end
	end
	return foundMidpoint
end

local count2 = 0
local function fitText()
	local text = speach.Text
	if text == "" then
		return
	end
	count2 += 1
	local thisCount = count2
	local fontSize = getFontSize(text)
	if thisCount == count2 and speach.Text == text then
		speach.TextSize = fontSize
	end
end

speach:GetPropertyChangedSignal("AbsoluteSize"):Connect(fitText)

function Dialogue:Talk(text, p)
	local v = {}
	currentValue = v
	local thisCount = count
	local function current() -- 5 equivalent calls inferred from this helper
		return currentValue == v and count == thisCount and flag
	end

	local v3
	if success and result2 then
		local translated = result2:Translate(speach, text)
		if translated then
			v3 = text ~= translated
			text = translated
		end
	end

	if not current() then -- inferred equivalent call
		return
	end

	speach.MaxVisibleGraphemes = 0
	speach.Text = text
	while not roofLayoutReady() do
		RunService.RenderStepped:Wait()
		if not current() then -- inferred equivalent call
			return
		end
	end
	count2 += 1
	local fontSize = getFontSize(text)
	if not current() then -- inferred equivalent call
		return
	end

	speach.TextSize = fontSize
	if p then
		local sums = {}
		local sum = 0
		for k, last in utf8.graphemes(text) do
			sum += 1
			table.insert(sums, sum)
			if text:sub(k, last):find("[,.!?]") or text:sub(k, last) == "…" then
				sum += 4
			end
		end
		local maxVisibleGraphemes = 0
		while current() and maxVisibleGraphemes < #sums do -- inferred equivalent call
			local progress = (workspace:GetServerTimeNow() - p.Start) / p.Duration
			local maxMaxVisibleGraphemes = maxVisibleGraphemes
			while maxVisibleGraphemes < #sums and (progress >= 1 or sums[maxVisibleGraphemes + 1] <= sum * progress) do
				maxVisibleGraphemes += 1
			end
			if maxMaxVisibleGraphemes < maxVisibleGraphemes then
				speach.MaxVisibleGraphemes = maxVisibleGraphemes
				if progress < 1 then
					script.Text:Play()
				end
			end
			if maxVisibleGraphemes < #sums then
				RunService.RenderStepped:Wait()
			end
		end
		return
	end
	for i = 1, #text do
		speach.MaxVisibleGraphemes = i
		local text2 = string.sub(string.sub(text, 1, i), -1)
		if v3 then
			local textClone = script.Text:Clone()
			textClone.Parent = workspace
			textClone:Play()
			game.Debris:AddItem(textClone, 3)
		else
			script.Text:Play()
		end
		local sum = 0
		if text2 == "," or text2 == "." or text2 == "!" or text2 == "?" then
			if v3 then
				sum += 0.03333
			else
				sum += 0.2
			end
		end

		local duration = if not v3 then sum + 0.04 else sum + 0.03333

		task.wait(duration)
		if not current() then -- inferred equivalent call
			break
		end
	end
end

function Dialogue:Open(displayOrder, p)
	if flag2 or p then
		speach.MaxVisibleGraphemes = 0
	end
	flag2 = p == true
	dialogue.DisplayOrder = displayOrder or 6
	count += 1
	local thisCount = count
	flag = true
	result:SetOccupying(true)
	fitAboveLetterbox()
	task.delay(0.2, function()
		if count ~= thisCount or not flag then
			return
		end
		dialogueFrame:TweenPosition(udim, Enum.EasingDirection.Out, Enum.EasingStyle.Quad, 0.2, true)
	end)
end

function Dialogue:Close()
	currentValue = nil
	flag2 = false
	clearPortrait() -- inferred equivalent call
	count += 1
	local thisCount = count
	flag = false
	result:SetOccupying(false)
	dialogueFrame:TweenPosition(udim_2, Enum.EasingDirection.Out, Enum.EasingStyle.Quad, 0.2, true)
	task.delay(0.2, function()
		if count ~= thisCount or flag then
			return
		end
		frame:TweenPosition(udim_3, Enum.EasingDirection.Out, Enum.EasingStyle.Quad, 0.2, true)
	end)
end

function Dialogue:Timeline(p, data)
	if p and not v2 and flag then
		self:Close()
	end
	v2 = p

	frame.Visible = not p or data ~= nil
	if not data then
		if flag then
			speach.MaxVisibleGraphemes = 0
			self:Close()
		end
		return
	end
	if not flag then
		self:Open(nil, true)
		dialogueFrame:TweenPosition(udim, Enum.EasingDirection.Out, Enum.EasingStyle.Quad, 0, true)
	end
	self:Set(data.Photo, data.Name)
	self:Talk(data.Text, data)
end

return Dialogue