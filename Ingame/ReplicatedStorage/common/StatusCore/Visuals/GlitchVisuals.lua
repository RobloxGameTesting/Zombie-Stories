local GuiService = game:GetService("GuiService")
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local Afterimages = require(script.Parent.Afterimages)

local GlitchVisuals = {}

local color = Color3.fromRGB(255, 30, 70)
local color2 = Color3.fromRGB(0, 255, 255)
local color3 = Color3.fromRGB(255, 0, 110)
local colors = { color2, color3, Color3.fromRGB(255, 40, 40), Color3.fromRGB(255, 255, 255) }
local list = { "ERR", "0x3F9A", "//NO SIGNAL", "SYNC LOST", "NULL", "FAULT 77", "OVERHEAT", "##########" }

local white = Color3.new(1, 1, 1)

local color4 = Color3.fromRGB(12, 0, 6)

local priority = Enum.RenderPriority.Last.Value + 1

local list2 = {
	{ 0.5, "> NEURAL LOAD EXCEEDED" },
	{ 0.9, "> MOTOR CONTROL DEGRADED" },
	{ 1.3, "> COMBAT SUBROUTINES OFFLINE" },
	{ 1.7, "> REBOOTING" },
}

local dict = {}
local maxValue = 0
local v = 0
local lastTime = 0
local duration = 0
local flag = false

local state = { Until = 0, Next = 0, Frame = 0 }
local flag2 = false
local lastViewmodel
local endTime = 0
local endTime2 = 0
local flag3 = false
local guiObjects = {}

local currentGlitchVisuals
local imageLabel
local frame
local glitchTint
local frame2
local textLabels = {}
local textLabel
local frames = ({})
local frames2 = ({})
local textLabels2 = ({})
local textLabels3 = {}

local WeaponController
local random = Random.new()

local function lerp(p: number, p2: number, value: number): number -- 6 equivalent calls inferred from this helper
	return p + (p2 - p) * math.clamp(value, 0, 1)
end

local function garbage(count: number): string
	local chars = table.create(count)
	for i = 1, count do
		local integer = random:NextInteger(1, 16)
		chars[i] = string.sub("01#%&/\\<>!?$@=+*", integer, integer)
	end
	return table.concat(chars)
end

local function build(parent)
	local glitchVisuals = Instance.new("ScreenGui")
	glitchVisuals.Name = "GlitchVisuals"
	glitchVisuals.IgnoreGuiInset = true
	glitchVisuals.ResetOnSpawn = false
	glitchVisuals.DisplayOrder = 20

	imageLabel = Instance.new("ImageLabel")
	imageLabel.Size = UDim2.fromScale(1, 1)
	imageLabel.BackgroundTransparency = 1
	imageLabel.Image = "rbxassetid://12754479702"
	imageLabel.ImageColor3 = color
	imageLabel.ImageTransparency = 1
	imageLabel.Parent = glitchVisuals

	for i = 1, 40 do
		local textLabel2 = Instance.new("TextLabel")
		textLabel2.BorderSizePixel = 0
		textLabel2.BackgroundColor3 = color4
		textLabel2.BackgroundTransparency = 0.1
		textLabel2.Font = Enum.Font.Code
		textLabel2.TextScaled = true
		textLabel2.Visible = false
		textLabel2.Parent = glitchVisuals
		textLabels3[i] = textLabel2
	end

	frame = Instance.new("Frame")
	frame.Size = UDim2.fromScale(1, 1)
	frame.BorderSizePixel = 0
	frame.BackgroundColor3 = Color3.new(0, 0, 0)
	frame.BackgroundTransparency = 1
	frame.Parent = glitchVisuals

	for i = 1, 5 do
		local frame3 = Instance.new("Frame")
		frame3.Size = UDim2.new(1, 0, 0, 2)
		frame3.BorderSizePixel = 0
		frame3.BackgroundColor3 = white
		frame3.Parent = glitchVisuals
		frames2[i] = frame3
	end
	for i = 1, 8 do
		local frame3 = Instance.new("Frame")
		frame3.BorderSizePixel = 0
		frame3.Visible = false
		frame3.Parent = glitchVisuals
		frames[i] = frame3
	end
	for i = 1, 4 do
		local textLabel2 = Instance.new("TextLabel")
		textLabel2.BackgroundTransparency = 1
		textLabel2.Font = Enum.Font.Code
		textLabel2.Size = UDim2.fromOffset(0, 0)
		textLabel2.AutomaticSize = Enum.AutomaticSize.XY
		textLabel2.Visible = false
		textLabel2.Parent = glitchVisuals
		textLabels2[i] = textLabel2
	end

	frame2 = Instance.new("Frame")
	frame2.AnchorPoint = Vector2.new(0.5, 0.5)
	frame2.Position = UDim2.fromScale(0.5, 0.45)
	frame2.Size = UDim2.fromScale(0.6, 0.3)
	frame2.BackgroundTransparency = 1
	frame2.Visible = false
	frame2.Parent = glitchVisuals

	for i, textColor in { color2, color3, color } do
		local textLabel2 = Instance.new("TextLabel")
		textLabel2.Size = UDim2.fromScale(1, 0.45)
		textLabel2.BackgroundTransparency = 1
		textLabel2.Font = Enum.Font.Code
		textLabel2.TextScaled = true
		textLabel2.TextColor3 = textColor
		textLabel2.Text = "SYSTEM CRASH"
		textLabel2.Parent = frame2
		textLabels[4 - i] = textLabel2
	end
	textLabel = Instance.new("TextLabel")
	textLabel.Position = UDim2.fromScale(0.1, 0.5)
	textLabel.Size = UDim2.fromScale(0.8, 0.5)
	textLabel.BackgroundTransparency = 1
	textLabel.Font = Enum.Font.Code
	textLabel.TextSize = 18
	textLabel.TextColor3 = white
	textLabel.TextXAlignment = Enum.TextXAlignment.Left
	textLabel.TextYAlignment = Enum.TextYAlignment.Top
	textLabel.Parent = frame2

	glitchTint = Instance.new("ColorCorrectionEffect")
	glitchTint.Name = "GlitchTint"
	glitchTint.Parent = Lighting

	glitchVisuals.Parent = parent
	currentGlitchVisuals = glitchVisuals
end

local function setJitter(cframe: CFrame?)
	if WeaponController == nil then
		local success, WeaponController2 = pcall(
			require,
			game.ReplicatedStorage.common.ZS_Framework.Modules.Controllers.WeaponController
		)
		WeaponController = if success then WeaponController2 else false
	end
	local currentWeapon = WeaponController and WeaponController:GetCurrentWeapon()

	local viewmodel
	if cframe and currentWeapon and currentWeapon.Config.GlitchViewmodel then
		viewmodel = currentWeapon.Viewmodel
	end

	if lastViewmodel and lastViewmodel ~= viewmodel and lastViewmodel.Offsets then
		lastViewmodel:RemoveOffset("GlitchJitter")
	end
	lastViewmodel = viewmodel
	if viewmodel and viewmodel.Offsets then
		viewmodel:ApplyOffset("GlitchJitter", cframe)
	end
end

local function fragment() -- 1 equivalent call inferred from this helper
	if random:NextNumber() < 0.5 then
		return list[random:NextInteger(1, #list)]
	end
	return garbage(random:NextInteger(4, 12))
end

local function advance(now: number, p: number?): (boolean, boolean)
	if p then
		state.Until = math.max(state.Until, p)
		state.Next = math.max(state.Next, state.Until + random:NextNumber(0.2, 0.6))
	elseif state.Next <= now then
		state.Until = now + lerp(0.12, 0.45, v) * random:NextNumber(0.4, 1) -- inferred equivalent call
		state.Next = state.Until + lerp(3.5, 0.6, v) * random:NextNumber(0.4, 1.5) -- inferred equivalent call
	end
	if state.Until <= now then
		return false, false
	end
	if now < state.Frame then
		return true, false
	end
	state.Frame = now + 1 / 15 * random:NextNumber(0.6, 1.5)
	return true, true
end

local function glitchFrame()
	flag2 = true
	local rounded = math.ceil(v * 8 * random:NextNumber(0.4, 1))
	for i, frame in frames do
		frame.Visible = i <= rounded
		if frame.Visible then
			frame.Size = UDim2.fromScale(random:NextNumber(0.08, 0.6), random:NextNumber(0.004, 0.045))
			frame.Position = UDim2.fromScale(random:NextNumber(-0.1, 0.9), random:NextNumber())
			frame.BackgroundColor3 = colors[random:NextInteger(1, #colors)]
			frame.BackgroundTransparency = random:NextNumber(0.35, 0.75)
		end
	end
	local rounded2 = math.floor(v * 4 * random:NextNumber(0.3, 1.2))
	for i, textLabel in textLabels2 do
		textLabel.Visible = i <= rounded2
		if textLabel.Visible then
			textLabel.Text = fragment() -- inferred equivalent call
			textLabel.TextSize = random:NextInteger(14, 30)
			textLabel.TextColor3 = colors[random:NextInteger(1, #colors)]
			textLabel.TextTransparency = random:NextNumber(0.15, 0.5)
			textLabel.Position = UDim2.fromScale(random:NextNumber(0.05, 0.85), random:NextNumber(0.05, 0.9))
		end
	end
	glitchTint.TintColor = white:Lerp(colors[random:NextInteger(1, #colors)], v * 0.12)
	glitchTint.Brightness = if random:NextNumber() < 0.5 then v * 0.05 else 0
end

local function jitterFrame()
	local lerped = lerp(0.4, 1, v) -- inferred equivalent call
	local vector = Vector3.new(0.08, 0.06, 0.05) * lerped
	local max = lerped * math.rad(4)
	setJitter(
		CFrame.new(
			random:NextNumber(-vector.X, vector.X),
			random:NextNumber(-vector.Y, vector.Y),
			random:NextNumber(-vector.Z, vector.Z)
		) * CFrame.Angles(
			random:NextNumber(-max, max),
			random:NextNumber(-max, max),
			random:NextNumber(-max, max)
		)
	)
end

local function endBurst() -- 2 equivalent calls inferred from this helper
	flag2 = false
	for _, frame in frames do
		frame.Visible = false
	end
	for _, textLabel in textLabels2 do
		textLabel.Visible = false
	end
end

local function endJitter() -- 2 equivalent calls inferred from this helper
	if WeaponController == nil then
		local success, WeaponController2 = pcall(
			require,
			game.ReplicatedStorage.common.ZS_Framework.Modules.Controllers.WeaponController
		)
		WeaponController = if success then WeaponController2 else false
	end
	if WeaponController then local _currentWeapon = WeaponController:GetCurrentWeapon() end

	if lastViewmodel and lastViewmodel ~= nil and lastViewmodel.Offsets then
		lastViewmodel:RemoveOffset("GlitchJitter")
	end
	lastViewmodel = nil
end

local function isShown(guiObject, screenGui): boolean
	if guiObject.AbsoluteSize.X < 4 or guiObject.AbsoluteSize.Y < 4 then
		return false
	end
	local guiObject2 = guiObject
	while guiObject2 and guiObject2 ~= screenGui do
		if guiObject2:IsA("GuiObject") and not guiObject2.Visible then
			return false
		end
		guiObject2 = guiObject2.Parent
	end
	return true
end

local function collectMaskTargets()
	table.clear(guiObjects)
	local parent = currentGlitchVisuals.Parent
	if not parent then
		return
	end
	for _, screenGui in parent:GetChildren() do
		if screenGui:IsA("ScreenGui") and screenGui.Enabled and screenGui ~= currentGlitchVisuals then
			for _, guiObject in screenGui:GetDescendants() do
				if #guiObjects >= 40 then
					return
				end

				if
					(guiObject:IsA("TextLabel") or guiObject:IsA("TextButton"))
					and guiObject.Text ~= ""
					and guiObject.TextTransparency < 1
					and isShown(guiObject, screenGui)
				then
					table.insert(guiObjects, guiObject)
				end
			end
		end
	end
end

local function maskFrame()
	flag3 = true
	local guiInset = GuiService:GetGuiInset()
	for k, textLabel in textLabels3 do
		local guiObject = guiObjects[k]
		textLabel.Visible = guiObject ~= nil and guiObject.Parent ~= nil
		if textLabel.Visible then
			local position = guiObject.AbsolutePosition + guiInset
			textLabel.Position = UDim2.fromOffset(position.X, position.Y)
			textLabel.Size = UDim2.fromOffset(guiObject.AbsoluteSize.X, guiObject.AbsoluteSize.Y)
			textLabel.Text = garbage(math.clamp(#guiObject.Text, 2, 14))
			textLabel.TextColor3 = colors[random:NextInteger(1, #colors)]
		end
	end
end

local function endMasks() -- 2 equivalent calls inferred from this helper
	flag3 = false
	for _, textLabel in textLabels3 do
		textLabel.Visible = false
	end
end

local function crashFrameAt(elapsed: number)
	local clamped = math.clamp((duration - elapsed) / 0.8, 0, 1)

	if elapsed < 1.5 then
		frame.BackgroundTransparency = lerp(1, 0.08, elapsed / 0.15) -- inferred equivalent call
	else
		local ratio = (elapsed - 1.5) / math.max(0.01, duration - 1.5)
		frame.BackgroundTransparency = lerp(0.08, 0.55, (elapsed - 1.5) / 0.6) + ratio * 0.44999999999999996 -- inferred equivalent call
	end

	frame2.Visible = true
	local textTransparency = 1 - clamped * (elapsed < 1.5 and 1 or 0.75)

	local number = if flag2 then random:NextNumber(2, 9) else 1

	for k, textLabel2 in textLabels do
		if k == 1 then
			textLabel2.TextTransparency = textTransparency
		else
			textLabel2.TextTransparency = textTransparency + (1 - textTransparency) * 0.4
		end
		textLabel2.Position = UDim2.fromOffset(if k == 2 then -number elseif k == 3 then number else 0, 0)
	end
	local list = {}
	for _, item in list2 do
		if item[1] <= elapsed then
			table.insert(list, item[2])
		end
	end
	if #list == #list2 then
		local progress = math.clamp(elapsed / duration, 0, 1)
		local count = math.floor(progress * 20)
		list[#list] ..= ("  [%s%s] %d%%"):format(
			string.rep("#", count),
			string.rep("-", 20 - count),
			math.floor(progress * 100)
		)
	end
	textLabel.Text = table.concat(list, "\n")
	textLabel.TextTransparency = textTransparency

	if elapsed < 1.5 then return 1 end

	return lerp(0.6, 0, (elapsed - 1.5) / (duration - 1.5)) -- inferred equivalent call
end

local function endCrash() -- 2 equivalent calls inferred from this helper
	duration = 0
	if currentGlitchVisuals then
		frame.BackgroundTransparency = 1
		frame2.Visible = false
	end
end

local stop

local function step()
	local now = os.clock()
	local flag = duration > 0
	local elapsed = now - lastTime
	if flag and elapsed >= duration then
		endCrash() -- inferred equivalent call
		flag = false
		if maxValue <= 0 then
			stop()
			return
		end
	end
	local v2 = if flag then crashFrameAt(elapsed) else 0
	v = math.max(maxValue, v2)

	imageLabel.ImageTransparency = 1 - v * (math.sin(now * 3) * 0.15 + 0.55)
	for i, frame in frames2 do
		frame.Position = UDim2.fromScale(0, (now * 0.05 * (i + 1) + i / 5) % 1)
		frame.BackgroundTransparency = 1 - v * 0.2
	end

	local remaining = if flag then math.clamp(1 - (elapsed - 1.5) / (duration - 1.5), 0, 1) else 0
	glitchTint.Saturation = -math.max(v * 0.25, remaining)
	glitchTint.Contrast = v * 0.15

	local v3 = if flag and elapsed < 1.5 then lastTime + 1.5 else nil
	local v4, v5 = advance(now, v3)
	if v5 then
		glitchFrame()
		jitterFrame()
	elseif not v4 then
		if flag2 then
			endBurst() -- inferred equivalent call
			endJitter() -- inferred equivalent call
		end
		glitchTint.TintColor = white:Lerp(color, v * 0.06)
		glitchTint.Brightness = 0
	end

	if maxValue >= 1 then
		if now >= endTime then
			endTime = now + 1
			collectMaskTargets()
		end
		if now >= endTime2 then
			endTime2 = now + 1 / 15
			maskFrame()
		end
	elseif flag3 then
		endMasks() -- inferred equivalent call
	end

	Afterimages.update(v >= 0.6 and v4, v)
end

local function start()
	local playerGui = Players.LocalPlayer and Players.LocalPlayer:FindFirstChildOfClass("PlayerGui")
	if not playerGui then
		return
	end
	if not currentGlitchVisuals then
		build(playerGui)
	end
	currentGlitchVisuals.Enabled = true
	glitchTint.Enabled = true
	glitchTint.TintColor = white

	state.Until, state.Frame = 0, 0
	state.Next = os.clock() + 0.3
	endTime, endTime2 = 0, 0
	flag = true
	RunService:BindToRenderStep("GlitchVisuals", priority, step)
end

function stop()
	if flag then
		flag = false
		RunService:UnbindFromRenderStep("GlitchVisuals")
	end
	Afterimages.clear()
	endJitter() -- inferred equivalent call
	if currentGlitchVisuals then
		endBurst() -- inferred equivalent call
		endMasks() -- inferred equivalent call
		endCrash() -- inferred equivalent call
		currentGlitchVisuals.Enabled = false
		glitchTint.Enabled = false
	end
end

function GlitchVisuals.set(key: string, value: number)
	if RunService:IsServer() then
		return
	end
	dict[key] = if value > 0 then math.clamp(value, 0, 1) else nil
	maxValue = 0
	for _, value2 in dict do
		maxValue = math.max(maxValue, value2)
	end
	if maxValue > 0 and not flag then
		start()
	elseif maxValue <= 0 and duration <= 0 then
		stop()
	end
end

function GlitchVisuals.isScrambling(): boolean
	return maxValue >= 1 or duration > 0
end

function GlitchVisuals.scramble(text: string)
	return (string.gsub(text, "%w", function(p)
		if random:NextNumber() >= 0.7 then
			return p
		end
		local integer = random:NextInteger(1, 11)
		return string.sub("01#%!?$@=+*", integer, integer)
	end))
end

function GlitchVisuals.crash(p: number)
	if RunService:IsServer() or p <= 0 then
		return
	end
	lastTime = os.clock()
	duration = p
	if not flag then
		start()
	end
	if not flag then
		duration = 0
	end
end

return GlitchVisuals