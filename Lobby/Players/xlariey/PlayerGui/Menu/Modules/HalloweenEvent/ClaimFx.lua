local ContentProvider = game:GetService("ContentProvider")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")

local Fusion = require(ReplicatedStorage.Packages.Fusion)
local ItemData = require(ReplicatedStorage.common.ItemData)
local Theme = require(ReplicatedStorage.common.ZS_Framework.UI.Theme)
local ButtonFeedback = require(ReplicatedStorage.common.ZS_Framework.UI.UIKit.ButtonFeedback)
local UISounds = require(ReplicatedStorage.common.ZS_Framework.UI.UIKit.UISounds)
local Art = require(script.Parent.Art)
local Palette = require(script.Parent.Palette)
local Parts = require(script.Parent.Parts)

local peek = Fusion.peek

local ClaimFx = {}

local white = Color3.new(1, 1, 1)

local tweenInfo = TweenInfo.new(0.55, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
local tweenInfo2 = TweenInfo.new(0.6, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
local tweenInfo3 = TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
local tweenInfo4 = TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local tweenInfo5 = TweenInfo.new(0.18, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
local tweenInfo6 = TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In)
local tweenInfo7 = TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local tweenInfo8 = TweenInfo.new(0.6, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local tweenInfo9 = TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.In, 0, false, 0.25)
local tweenInfo10 = TweenInfo.new(0.4, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, 0, false, 0.35)
local tweenInfo11 = TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, 0, false, 0.35)
local tweenInfo12 = TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out, 0, false, 0.45)
local tweenInfo13 = TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, 0, false, 0.45)
local tweenInfo14 = TweenInfo.new(0.3, Enum.EasingStyle.Sine, Enum.EasingDirection.In)
local tweenInfo15 = TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, 0, false, 0.2)

ClaimFx.SOUNDS = {
	Pop = { Id = "rbxassetid://4612378086", Volume = 0.5 },
	Count = { Id = "rbxassetid://107834321746027", Volume = 0.45, Looped = true },
	Land = { Id = "rbxassetid://115309388464514", Volume = 0.5 },
}
local sounds

ClaimFx.CountSeconds = tweenInfo.Time

function ClaimFx.Target(reward)
	local kind = type(reward) == "table" and reward.Kind
	return if kind == "Candy" or kind == "ZBucks" then kind else nil
end

function ClaimFx.CurvePoint(layer, layer2, p, value: number?)
	local difference = (layer + layer2) / 2 - Vector2.new(0, value or 0)
	local remaining = 1 - p
	return layer * (remaining * remaining) + difference * (2 * remaining * p) + layer2 * (p * p)
end

function ClaimFx.SparkleOffsets(p, sparkleRadius, value: number?)
	local vectors = {}
	for i = 0, p - 1 do
		local angle = math.rad(-90) + i * 2 * math.pi / p
		table.insert(
			vectors,
			Vector2.new(math.cos(angle) * sparkleRadius, math.sin(angle) * sparkleRadius * (value or 1))
		)
	end
	return vectors
end

function ClaimFx.ShouldAnimate(p, claiming): boolean
	return type(claiming) == "table"
		and type(p) == "table"
		and claiming.Id == p.Id
		and claiming.Kind == p.Kind
		and claiming.Shown ~= true
end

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
		for k, sound2 in ClaimFx.SOUNDS do
			local sound3 = SoundService:FindFirstChild("HW26Claim" .. k)
			if not sound3 or not sound3:IsA("Sound") then
				sound3 = Instance.new("Sound")
				sound3.Name = "HW26Claim" .. k
				sound3.Parent = SoundService
			end
			sound3.SoundId = sound2.Id
			sound3.Volume = sound2.Volume
			sound3.Looped = sound2.Looped == true
			sound3.SoundGroup = effectsGroup()
			sounds[k] = sound3
		end
	end
	return sounds[key]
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

local function child(className, items, parent) -- 5 equivalent calls inferred from this helper
	local instance = Instance.new(className)
	for k, item in items do
		instance[k] = item
	end
	instance.Parent = parent
	return instance
end

local function centre(guiObject) -- 3 equivalent calls inferred from this helper
	return guiObject.AbsolutePosition + guiObject.AbsoluteSize / 2
end

function ClaimFx.Create(scope, data)
	local art = data.Art or Art
	local palette = data.Palette or Palette
	local functions = {}
	local tweens = tweenSet()
	local count = 0
	local v
	local guiObject
	local valuesByKey = {}
	local v2
	local scope2
	local list = {}

	local function log(a, b) -- 5 equivalent calls inferred from this helper
		if data.Debug then
			data.Debug.Log(a, b)
		end
	end

	local function playSound(name) -- 3 equivalent calls inferred from this helper
		local sound2 = sound(name)
		sound2:Play()
		log("Sound", { Name = name, SoundId = sound2.SoundId }) -- inferred equivalent call
	end

	local function shown(gui) -- 1 equivalent call inferred from this helper
		if data.IsShown then
			return data.IsShown(gui)
		end
		return peek(data.Open) == true and peek(data.Tab) == (data.ShownTab or "Challenges")
	end

	local function track(p) -- 4 equivalent calls inferred from this helper
		table.insert(list, p)
		return p
	end

	local function stop()
		count += 1
		tweens.Cancel()
		if sounds then
			sounds.Count:Stop()
		end
		for i = #list, 1, -1 do
			list[i]:Destroy()
			list[i] = nil
		end
		if scope2 then
			scope2:doCleanup()
			scope2 = nil
		end
		for _, value in valuesByKey do
			if value.Scale.Parent then
				value.Scale.Scale = 1
			end
			if value.Stroke and value.Stroke.Parent then
				value.Stroke.Color = value.StrokeColor
			end
		end
	end

	local function settle(phase)
		stop()
		if v2 and phase then
			log("ClaimFx", { Phase = phase, Id = v2.Id, Target = v2.Target }) -- inferred equivalent call
		end
		v2, v = nil, nil
		data.ShownCandy:set(nil)
		data.ShownZBucks:set(nil)
		data.ClaimLanded:set(false)
		data.Claiming:set(nil)
	end

	function functions.press(data2, p)
		if v2 or peek(data.Claiming) ~= nil then
			settle("Cancel")
		end
		local target = ClaimFx.Target(data2.Reward)
		if target == "Candy" then
			data.ShownCandy:set(p)
		elseif target == "ZBucks" then
			data.ShownZBucks:set(p)
		end
		data.Claiming:set({ Kind = data2.Kind, Id = data2.Id, Target = target, Pressed = true })
	end

	function functions.fail(p)
		UISounds.Error()
		log("Sound", { Name = "UISounds.Error", SoundId = UISounds.ErrorSound.SoundId }) -- inferred equivalent call
		local claiming = peek(data.Claiming)
		if claiming and claiming.Id == p.Id and claiming.Kind == p.Kind then
			claiming.Failed = true
			if not peek(data.Pending) then
				settle(nil)
			end
		end
	end

	function functions.mountLayer(p)
		guiObject = p
	end

	function functions.mountPill(key, scale, stroke, target)
		valuesByKey[key] = {
			Scale = scale,
			Stroke = stroke,
			StrokeColor = stroke and stroke.Color,
			Target = target,
		}
	end

	function functions.mount(holder, p)
		local claiming = peek(data.Claiming)
		if not ClaimFx.ShouldAnimate(p, claiming) then
			return
		end
		local row = holder:FindFirstChild("Row")
		local rewardSlot = row and row:FindFirstChild("RewardSlot")
		local claim = holder:FindFirstChild("Claim", true)
		local claimedOverlay = holder:FindFirstChild("ClaimedOverlay")
		local check = holder:FindFirstChild("Check")
		v = {
			Holder = holder,
			Row = row,
			Stroke = row and row:FindFirstChildOfClass("UIStroke"),
			Reward = rewardSlot and rewardSlot:FindFirstChild("Reward"),
			Button = claim,
			ButtonScale = claim and claim:FindFirstChild("Squash"),
			Overlay = claimedOverlay,
			OverlayStroke = claimedOverlay and claimedOverlay:FindFirstChildOfClass("UIStroke"),
			Check = check,
			CheckGlyph = check and check:FindFirstChild("Glyph"),
			CheckRing = check and check:FindFirstChildOfClass("UIStroke"),
			Fx = holder:FindFirstChild("Fx"),
		}
		if claiming.Pressed and v.ButtonScale then
			claiming.Pressed = nil

			local buttonScale = v.ButtonScale
			local thisCount = count
			tweens.Play(buttonScale, tweenInfo4, { Scale = 0.9 }).Completed:Connect(function(playbackState)
				if playbackState == Enum.PlaybackState.Completed and count == thisCount and buttonScale.Parent then
					tweens.Play(buttonScale, tweenInfo5, { Scale = 1 })
				end
			end)
		end
	end

	local function toLayer(p, p2) -- 2 equivalent calls inferred from this helper
		local absoluteSize = guiObject.AbsoluteSize
		local v = if absoluteSize.X > 0 then absoluteSize.X / p2.Window.X else 1
		return (p - guiObject.AbsolutePosition) / v
	end

	local function shine(row)
		local frame = child("Frame", { -- inferred equivalent call
			Name = "Shine",
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = white,
			BorderSizePixel = 0,
			ZIndex = Theme.ZIndex.Content + 5,
		}, v.Fx or row)
		track(frame) -- inferred equivalent call
		child("UICorner", { CornerRadius = UDim.new(0, Theme.Menu.CornerRadius) }, frame) -- inferred equivalent call
		local uiGradient = child("UIGradient", { -- inferred equivalent call
			Rotation = 15,
			Offset = Vector2.new(-1, 0),
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(0.4, 1),
				NumberSequenceKeypoint.new(0.5, 0.45),
				NumberSequenceKeypoint.new(0.6, 1),
				NumberSequenceKeypoint.new(1, 1),
			}),
		}, frame)
		tweens.Play(uiGradient, tweenInfo2, { Offset = Vector2.new(1, 0) })
	end

	local function burst(gui, target, data2, layer)
		local reward = v.Reward
		local accent = (data.Palette or palette).Accent
		if gui.Reward.Kind == "Item" then
			local item = ItemData.List[gui.Reward.ItemId]
			local stock = ItemData.RarityColors[item and item.Rarity] or ItemData.RarityColors.Stock
			accent = stock and stock.Main or accent
		end
		ButtonFeedback.Ripple(reward, centre(reward), accent, 0.6, { -- inferred equivalent call
			Outer = data2.RingOuter,
			Inner = data2.RingInner,
		}, guiObject)
		if target == "Candy" then
			for _, vector in ClaimFx.SparkleOffsets(6, data2.SparkleRadius, 0.62) do
				local image = art.Candy(scope2, {
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.fromOffset(layer.X, layer.Y),
					Size = UDim2.fromOffset(data2.SparkleSize, data2.SparkleSize),
					ZIndex = 3,
				})
				image.Parent = guiObject
				tweens.Play(image, tweenInfo7, {
					Position = UDim2.fromOffset(layer.X + vector.X, layer.Y + vector.Y),
					Size = UDim2.fromOffset(data2.SparkleSize * 0.6, data2.SparkleSize * 0.6),
				})
				if image:IsA("ImageLabel") then
					tweens.Play(image, tweenInfo7, { ImageTransparency = 1 })
				end
			end
		end
		if target then
			local isZBucks = target == "ZBucks"
			local instance = Parts.Text(scope2, {
				Name = "ClaimAmount",
				AnchorPoint = Vector2.new(0.5, 1),
				Position = UDim2.fromOffset(layer.X, layer.Y),
				Text = if gui.Spend
					then "-" .. gui.Reward.Text .. (isZBucks and " Z$" or "")
					elseif isZBucks then "+" .. gui.Reward.Text .. " Z$"
					else gui.Reward.Text,
				TextSize = math.floor(data2.RewardAmount * 1.3 + 0.5),
				TextColor3 = if isZBucks then palette.ZText else palette.Accent,
				Outline = 2,
				OutlineColor = if isZBucks then palette.ZStroke else nil,
				ZIndex = 4,
			})
			instance.Parent = guiObject
			local uiStroke = instance:FindFirstChildOfClass("UIStroke")
			tweens.Play(instance, tweenInfo8, { Position = UDim2.fromOffset(layer.X, layer.Y - data2.RowH * 0.4) })
			tweens.Play(instance, tweenInfo9, { TextTransparency = 1 })
			if uiStroke then
				tweens.Play(uiStroke, tweenInfo9, { Transparency = 1 })
			end
		end
	end

	local function flight(target, data, layer, count2)
		local value = valuesByKey[target]
		if not value or not value.Target or not value.Target.Parent then
			return
		end
		local layer2 = toLayer(centre(value.Target), data) -- inferred equivalent call
		local value2 = (layer2 - layer).Magnitude * 0.12
		local v = if target == "Candy" then data.PillIcon else data.PillSize + 4
		for i = 0, 3 do
			task.delay(i * 0.05 + 0.15, function()
				if count ~= count2 then
					return
				end
				local guiObject2 = if target == "Candy"
					then art.Candy(scope2, {
						AnchorPoint = Vector2.new(0.5, 0.5),
						Position = UDim2.fromOffset(layer.X, layer.Y),
						Size = UDim2.fromOffset(data.FlyIcon, data.FlyIcon),
						ZIndex = 5,
					})
					else art.ZGlyph(scope2, {
						AnchorPoint = Vector2.new(0.5, 0.5),
						Position = UDim2.fromOffset(layer.X, layer.Y),
						Size = UDim2.fromOffset(data.FlyIcon * 1.4, data.FlyIcon),
						TextSize = data.FlyIcon,
						ZIndex = 5,
					})
				guiObject2.Parent = guiObject
				local numberValue = Instance.new("NumberValue")
				track(numberValue) -- inferred equivalent call
				numberValue.Changed:Connect(function(p)
					local curvePoint = ClaimFx.CurvePoint(layer, layer2, p, value2)
					local textSize = data.FlyIcon + (v - data.FlyIcon) * p
					guiObject2.Position = UDim2.fromOffset(curvePoint.X, curvePoint.Y)
					guiObject2.Size = UDim2.fromOffset(if target == "Candy" then textSize else textSize * 1.4, textSize)
					if target ~= "Candy" then
						guiObject2.TextSize = textSize
					end
				end)
				tweens.Play(numberValue, tweenInfo14, { Value = 1 }).Completed:Connect(function()
					guiObject2.Visible = false
				end)
			end)
		end
	end

	local function land(gui, target, value, value2, count2)
		data.ClaimLanded:set(true)
		data.OnLand(gui)
		local value3 = valuesByKey[target]
		if not (target and value3 and value and value2) then
			return 0.2
		end
		if value3.Scale.Parent then
			local numberValue = Instance.new("NumberValue")
			track(numberValue) -- inferred equivalent call
			numberValue.Value = 1
			numberValue.Changed:Connect(function(x)
				if value3.Scale.Parent then
					value3.Scale.Scale = 1 + 0.15 * x
				end
			end)
			value3.Scale.Scale = 1.15
			tweens.Play(numberValue, tweenInfo3, { Value = 0 })
		end
		if value3.Stroke and value3.Stroke.Parent then
			value3.Stroke.Color = palette.Gold
			tweens.Play(value3.Stroke, tweenInfo15, { Color = value3.StrokeColor })
		end
		local v = if target == "Candy" then data.ShownCandy else data.ShownZBucks
		local numberValue = Instance.new("NumberValue")
		track(numberValue) -- inferred equivalent call
		numberValue.Value = value
		numberValue.Changed:Connect(function(x)
			if count == count2 then
				v:set(math.floor(x + 0.5))
			end
		end)
		tweens.Play(numberValue, tweenInfo, { Value = value2 })
		playSound("Count") -- inferred equivalent call
		task.delay(tweenInfo.Time, function()
			if count == count2 then
				sound("Count"):Stop()
				playSound("Land") -- inferred equivalent call
			end
		end)
		return tweenInfo.Time
	end

	function functions.play(gui, value, value2)
		local claiming = peek(data.Claiming)
		local target = ClaimFx.Target(gui.Reward)
		local dims = data.Dims()
		local v3 = v

		if
			not (
				ClaimFx.ShouldAnimate(gui, claiming)
				and v3
				and v3.Holder.Parent
				and v3.Reward
				and guiObject
				and guiObject.Parent
				and shown(gui) -- inferred equivalent call
			)
		then
			log("ClaimSkipped", { Id = gui.Id, Target = target }) -- inferred equivalent call
			data.OnLand(gui)
			settle(nil)
			return
		end
		claiming.Shown = true
		count += 1
		local thisCount = count
		v2 = { Id = gui.Id, Target = target }
		scope2 = Fusion.scoped(Fusion)
		log("ClaimFx", { Phase = "Start", Id = gui.Id, Target = target }) -- inferred equivalent call

		local layer = toLayer(centre(v3.Reward), dims) -- inferred equivalent call
		shine(v3.Row)
		if v3.Stroke then
			v3.Stroke.Color, v3.Stroke.Thickness = palette.Gold, 3.5
			tweens.Play(v3.Stroke, tweenInfo3, { Thickness = 2 })
			tweens.Play(v3.Stroke, tweenInfo10, { Color = Theme.Menu.AccentSoft })
		end

		v3.Reward.AnchorPoint = Vector2.new(0.5, 0.5)
		v3.Reward.Position = UDim2.fromScale(0.5, 0.5)
		local uiScale = child("UIScale", { Scale = 1.12 }, v3.Reward) -- inferred equivalent call
		tweens.Play(uiScale, tweenInfo3, { Scale = 1 })
		burst(gui, target, dims, layer)
		playSound("Pop") -- inferred equivalent call
		if v3.Button and data.KeepButton then
			v3.Button.Active = false
			local label = v3.Button:FindFirstChild("Label")
			if label then
				label.Text = data.KeepButton
			end
			if v3.ButtonScale then
				v3.ButtonScale.Scale = 1.08
				tweens.Play(v3.ButtonScale, tweenInfo3, { Scale = 1 })
			end
		elseif v3.Button then
			v3.Button.Active = false
			if v3.ButtonScale then
				tweens.Play(v3.ButtonScale, tweenInfo6, { Scale = 0 })
			end
			local label = v3.Button:FindFirstChild("Label")
			if label then
				tweens.Play(label, tweenInfo6, { TextTransparency = 1 })
			end
			task.delay(tweenInfo6.Time, function()
				if count == thisCount and v3.Button.Parent then
					v3.Button.Visible = false
				end
			end)
		end

		if target and not gui.Spend then
			flight(target, dims, layer, thisCount)
		end

		if v3.Overlay then
			v3.Overlay.BackgroundTransparency = 1
			v3.Overlay.Visible = true
			tweens.Play(v3.Overlay, tweenInfo11, { BackgroundTransparency = 0.3 })
			if v3.OverlayStroke then
				v3.OverlayStroke.Transparency = 1
				tweens.Play(v3.OverlayStroke, tweenInfo11, { Transparency = 0 })
			end
		end

		if v3.Check then
			local uiScale2 = child("UIScale", { Name = "Stamp", Scale = 1.6 }, v3.Check) -- inferred equivalent call
			v3.Check.BackgroundTransparency = 1
			if v3.CheckGlyph then
				v3.CheckGlyph.ImageTransparency = 1
			end
			v3.Check.Visible = true
			tweens.Play(uiScale2, tweenInfo12, { Scale = 1 })
			tweens.Play(v3.Check, tweenInfo13, { BackgroundTransparency = 0 })
			if v3.CheckGlyph then
				tweens.Play(v3.CheckGlyph, tweenInfo13, { ImageTransparency = 0 })
			end
			if v3.CheckRing then
				v3.CheckRing.Transparency = 1
				tweens.Play(v3.CheckRing, tweenInfo13, { Transparency = 0 })
			end
		end

		task.delay(0.6, function()
			if count ~= thisCount then
				return
			end
			local land2 = land(gui, target, value, value2, thisCount)
			if data.StampFadeSeconds and v3.Check then
				local tweenInfo = TweenInfo.new(data.StampFadeSeconds)
				task.delay(math.max(0, land2 - tweenInfo.Time), function()
					if count ~= thisCount or not v3.Check.Parent then
						return
					end
					tweens.Play(v3.Check, tweenInfo, { BackgroundTransparency = 1 })
					if v3.CheckGlyph then
						tweens.Play(v3.CheckGlyph, tweenInfo, { ImageTransparency = 1 })
					end
					if v3.CheckRing then
						tweens.Play(v3.CheckRing, tweenInfo, { Transparency = 1 })
					end
				end)
			end
			task.delay(land2 + 0.05, function()
				if count == thisCount then
					settle("End")
				end
			end)
		end)
	end

	function functions.cancel()
		local claiming = peek(data.Claiming)
		if v2 or claiming and (claiming.Failed or data.CancelPendingOnHide) then
			settle("Cancel")
		end
	end

	table.insert(
		scope,
		scope:Observer(data.Pending):onChange(function()
			local claiming = peek(data.Claiming)
			if not peek(data.Pending) and claiming and claiming.Failed then
				settle(nil)
			end
		end)
	)

	table.insert(scope, function()
		stop()
		v2, v, guiObject = nil, nil, nil
	end)
	task.spawn(function()
		pcall(ContentProvider.PreloadAsync, ContentProvider, { sound("Pop"), sound("Count"), sound("Land") })
	end)
	return functions
end

return ClaimFx