local ContentProvider = game:GetService("ContentProvider")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")

local Fusion = require(ReplicatedStorage.Packages.Fusion)
local Palette = require(script.Parent.Palette)
local View = require(script.Parent.View)

local peek = Fusion.peek

local RankFx = {}

local white = Color3.new(1, 1, 1)
local color = Color3.fromRGB(62, 142, 71)
local tweenInfo = TweenInfo.new(0.55, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
local tweenInfo2 = TweenInfo.new(0.8, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local tweenInfo3 = TweenInfo.new(0.6, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
local tweenInfo4 = TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
local tweenInfo5 = TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

local tweenInfo6 = TweenInfo.new(3, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true)
local tweenInfo7 = TweenInfo.new(1.4, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, false, 1.6)
local tweenInfo8 = TweenInfo.new(1.1, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true)

local v = {
	Count = { Id = "rbxassetid://107834321746027", Volume = 0.45, Looped = true },
	Land = { Id = "rbxassetid://115309388464514", Volume = 0.5 },
	RankUp = { Id = "rbxassetid://92245187249918", Volume = 0.6 },
}
local sounds

local function effectsGroup(): Instance?
	local primary = SoundService:FindFirstChild("Primary")
	for _, childName in { "Interface", "SFX", "Effects" } do
		local soundGroup = primary and primary:FindFirstChild(childName)
		if soundGroup and soundGroup:IsA("SoundGroup") then
			return soundGroup
		end
	end
	return nil
end

local function sound(key)
	if not sounds then
		sounds = {}
		for k, v2 in v do
			local sound2 = SoundService:FindFirstChild("HW26Rank" .. k)
			if not sound2 or not sound2:IsA("Sound") then
				sound2 = Instance.new("Sound")
				sound2.Name = "HW26Rank" .. k
				sound2.Parent = SoundService
			end
			sound2.SoundId = v2.Id
			sound2.Volume = v2.Volume
			sound2.Looped = v2.Looped == true
			sound2.SoundGroup = effectsGroup()
			sounds[k] = sound2
		end
	end
	return sounds[key]
end

local function log(p, p2, p3) -- 7 equivalent calls inferred from this helper
	if p.Debug then
		p.Debug.Log(p2, p3)
	end
end

local function tweenStats(list)
	local count = 0
	for _, item in ipairs(list) do
		local playbackState = item.PlaybackState
		if playbackState == Enum.PlaybackState.Playing or playbackState == Enum.PlaybackState.Delayed then
			count += 1
		end
	end
	return #list, count
end

local function shown(p): boolean -- 4 equivalent calls inferred from this helper
	return peek(p.Open) == true and peek(p.Tab) == "Rank"
end

local function tweenSet()
	local tweens = {}
	function tweens.Play(instance, tweenInfo, goal)
		local tween = TweenService:Create(instance, tweenInfo, goal)
		table.insert(tweens, tween)
		tween:Play()
		return tween
	end
	function tweens.Cancel()
		for i = #tweens, 1, -1 do
			tweens[i]:Cancel()
			tweens[i]:Destroy()
			tweens[i] = nil
		end
	end
	return tweens
end

local function child(className, items, parent) -- 6 equivalent calls inferred from this helper
	local instance = Instance.new(className)
	for k, item in items do
		instance[k] = item
	end
	instance.Parent = parent
	return instance
end

function RankFx.Bar(list, p)
	local config = p.Config
	local numberValues = {}
	for _, key in { "Amount", "Glow", "Sweep", "Pop", "Flash" } do
		numberValues[key] = Instance.new("NumberValue")
		table.insert(list, numberValues[key])
	end
	numberValues.Sweep.Value = -1
	local tweens = tweenSet()
	local v, rank, v2
	local count = 0

	local function render()
		if not v or not v.Fill.Parent then
			return
		end
		local barDisplay = View.BarDisplay(config, rank, numberValues.Amount.Value)
		local pop = numberValues.Pop.Value
		v.Fill.Size = UDim2.fromScale(barDisplay.Fraction, 1)
		v.Fill.Visible = barDisplay.Fraction > 0
		v.Fill.BackgroundColor3 = (if barDisplay.Max then color else Palette.Accent):Lerp(
			white,
			0.4 * numberValues.Glow.Value
		)
		v.Text.Text = barDisplay.Text
		v.Shine.Offset = Vector2.new(numberValues.Sweep.Value, 0)
		v.ShineFrame.Visible = numberValues.Sweep.Value > -1 and numberValues.Sweep.Value < 1
		v.Scale.Scale = 1 + 0.12 * pop
		v.Stroke.Thickness = math.max(pop, 0) * 1.5 + 1
		v.Stroke.Color = Palette.Border:Lerp(Palette.Accent, math.clamp(pop, 0, 1))
		v.Flash.BackgroundTransparency = 1 - 0.75 * numberValues.Flash.Value
		v.Flash.Visible = numberValues.Flash.Value > 0
	end
	for _, numberValue in numberValues do
		table.insert(list, numberValue.Changed:Connect(render))
	end

	local function settle() -- 2 equivalent calls inferred from this helper
		tweens.Cancel()
		local count = sounds and sounds.Count
		if count then
			count:Stop()
		end
		numberValues.Glow.Value, numberValues.Pop.Value, numberValues.Flash.Value, numberValues.Sweep.Value = 0, 0, 0, -1
	end

	local function finish() -- 2 equivalent calls inferred from this helper
		rank = v2.Rank
		numberValues.Amount.Value = v2.Contributed
		render()
		log(p, "BarSettled", { Rank = v2.Rank, Contributed = v2.Contributed }) -- inferred equivalent call
	end

	local function playSound(name) -- 3 equivalent calls inferred from this helper
		local sound2 = sound(name)
		sound2:Play()
		log(p, "Sound", { Name = name, SoundId = sound2.SoundId }) -- inferred equivalent call
	end

	local function play(items) -- 1 equivalent call inferred from this helper
		count += 1
		local thisCount = count
		settle() -- inferred equivalent call

		if items then
			task.spawn(function()
				for k, item in items do
					rank = item.Rank
					numberValues.Amount.Value = item.From
					numberValues.Glow.Value, numberValues.Pop.Value, numberValues.Sweep.Value = 1, 1, -1
					render()
					log(p, "BarTween", { -- inferred equivalent call
						Rank = item.Rank,
						From = item.From,
						To = item.To,
						RankUp = item.RankUp == true,
					})
					tweens.Play(numberValues.Amount, tweenInfo, { Value = item.To })
					tweens.Play(numberValues.Glow, tweenInfo2, { Value = 0 })
					tweens.Play(numberValues.Pop, tweenInfo4, { Value = 0 })
					tweens.Play(numberValues.Sweep, tweenInfo3, { Value = 1 })
					if k == 1 then
						playSound("Count") -- inferred equivalent call
					end
					task.wait(tweenInfo.Time)
					if count ~= thisCount then
						return
					end
					sound("Count"):Stop()
					log(p, "BarTweenEnd", { Rank = item.Rank, Value = numberValues.Amount.Value }) -- inferred equivalent call
					if item.RankUp then
						numberValues.Flash.Value, numberValues.Pop.Value = 1, 1.6
						tweens.Play(numberValues.Flash, tweenInfo5, { Value = 0 })
						tweens.Play(numberValues.Pop, tweenInfo4, { Value = 0 })
						log(p, "RankUpFlash", { Rank = item.Rank }) -- inferred equivalent call

						playSound("RankUp") -- inferred equivalent call
						task.wait(0.4)
						if count ~= thisCount then
							return
						end
					elseif k == 1 then
						playSound("Land") -- inferred equivalent call
					end
				end
				finish() -- inferred equivalent call
			end)
		else
			finish() -- inferred equivalent call
		end
	end

	table.insert(list, function()
		count += 1
		settle() -- inferred equivalent call
		v = nil
	end)
	if p.Debug then
		p.Debug.Register("RankFx", "Bar", function()
			local tweens2, playing = tweenStats(tweens)
			return {
				Tweens = tweens2,
				Playing = playing,
				Rank = rank,
				Amount = numberValues.Amount.Value,
				Target = v2 and { Rank = v2.Rank, Contributed = v2.Contributed },
			}
		end)
	end
	task.spawn(function()
		pcall(ContentProvider.PreloadAsync, ContentProvider, { sound("Count"), sound("Land"), sound("RankUp") })
	end)

	return function(instance, rank2, contributed)
		local fill = instance:FindFirstChild("Fill")
		local label = instance:FindFirstChild("Label")
		if not fill or not label then
			return
		end

		label.AnchorPoint = Vector2.new(0.5, 0.5)
		label.Position = UDim2.fromScale(0.5, 0.5)
		local shineFrame = child("Frame", { -- inferred equivalent call
			Name = "Shine",
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = white,
			BorderSizePixel = 0,
			Visible = false,
			ZIndex = fill.ZIndex,
		}, fill)
		child("UICorner", { CornerRadius = UDim.new(0, 6) }, shineFrame) -- inferred equivalent call
		v = {
			Fill = fill,
			Text = label:FindFirstChild("Text"),
			Stroke = instance:FindFirstChildOfClass("UIStroke"),
			ShineFrame = shineFrame,
			Shine = child("UIGradient", { -- inferred equivalent call
				Rotation = 15,
				Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 1),
					NumberSequenceKeypoint.new(0.4, 1),
					NumberSequenceKeypoint.new(0.5, 0.45),
					NumberSequenceKeypoint.new(0.6, 1),
					NumberSequenceKeypoint.new(1, 1),
				}),
			}, shineFrame),
			Scale = child("UIScale", {}, label), -- inferred equivalent call
			Flash = child("Frame", { -- inferred equivalent call
				Name = "Flash",
				Size = UDim2.fromScale(1, 1),
				BackgroundColor3 = white,
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Visible = false,
				ZIndex = fill.ZIndex,
			}, instance),
		}
		child("UICorner", { CornerRadius = UDim.new(0, 6) }, v.Flash) -- inferred equivalent call
		if not v.Text or not v.Stroke then
			v = nil
			return
		end
		local v3 = { Rank = rank2, Contributed = contributed }
		if v2 and v2.Rank == v3.Rank and v2.Contributed == v3.Contributed then
			render()
			return
		end
		local v4 = if rank then { Rank = rank, Contributed = numberValues.Amount.Value } else nil
		v2 = v3
		play(if shown(p) then View.BarSteps(config, v4, v3) else nil) -- inferred equivalent call
	end
end

function RankFx.Capstone(scope, data)
	local tweens = tweenSet()
	local v

	local function sync()
		tweens.Cancel()
		local v2 = v
		if not (v2 and v2.Animated and v2.Gradient.Parent and shown(data)) then -- inferred equivalent call
			if v2 and v2.Animated then
				v2.Gradient.Offset = Vector2.zero
				v2.Stroke.Thickness, v2.Stroke.Color, v2.Stroke.Transparency = 3, Palette.Accent, 0
				v2.Shimmer.Visible = false
			end
			log(data, "RankFx", { Running = false, Animated = v2 ~= nil and v2.Animated, Shown = shown(data) }) -- inferred equivalent call
			return
		end
		v2.Gradient.Offset = Vector2.new(-0.25, 0)
		v2.Stroke.Thickness, v2.Stroke.Color, v2.Stroke.Transparency = 3, Palette.Accent, 0
		v2.ShimmerGradient.Offset = Vector2.new(-1, 0)
		v2.Shimmer.Visible = true
		tweens.Play(v2.Gradient, tweenInfo6, { Offset = Vector2.new(0.25, 0) })
		tweens.Play(v2.ShimmerGradient, tweenInfo7, { Offset = Vector2.new(1, 0) })
		tweens.Play(v2.Stroke, tweenInfo8, { Thickness = 4.5, Color = Palette.Gold, Transparency = 0.15 })
		log(data, "RankFx", { Running = true, Animated = true, Shown = true, Tweens = #tweens }) -- inferred equivalent call
	end

	table.insert(scope, scope:Observer(data.Open):onChange(sync))
	table.insert(scope, scope:Observer(data.Tab):onChange(sync))
	table.insert(scope, function()
		tweens.Cancel()
		v = nil
	end)
	if data.Debug then
		data.Debug.Register("RankFx", "Capstone", function()
			local tweens2, playing = tweenStats(tweens)
			return {
				Running = playing > 0,
				Tweens = tweens2,
				Playing = playing,
				Animated = v ~= nil and v.Animated,
				Shown = shown(data), -- inferred equivalent call
			}
		end)
	end

	return function(instance, shimmer, flag)
		local uiGradient = instance:FindFirstChildOfClass("UIGradient")
		local uiStroke = instance:FindFirstChildOfClass("UIStroke")
		local v2

		if uiGradient and uiStroke then
			v2 = {
				Gradient = uiGradient,
				Stroke = uiStroke,
				Shimmer = shimmer,
				ShimmerGradient = shimmer and shimmer:FindFirstChildOfClass("UIGradient"),
				Animated = flag and shimmer ~= nil,
			}
		else
			v2 = nil
		end

		v = v2

		sync()
	end
end

return RankFx