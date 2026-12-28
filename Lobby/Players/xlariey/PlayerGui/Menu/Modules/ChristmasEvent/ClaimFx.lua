local Fusion = require(game:GetService("ReplicatedStorage").Packages.Fusion)
local TweenService = game:GetService("TweenService")
local HalloweenEvent = script.Parent.Parent.HalloweenEvent
local ClaimFx = require(HalloweenEvent.ClaimFx)
local Art = require(HalloweenEvent.Art)
local Art2 = require(script.Parent.Art)
local Colors = require(script.Parent.Theme).Colors

local ClaimFx2 = {}

local tweenInfo = TweenInfo.new(0.6, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

local function translate(p) -- 2 equivalent calls inferred from this helper
	if p.Reward.Kind ~= "Snowflakes" then
		return p
	end
	local clone = table.clone(p)
	clone.Reward = table.clone(p.Reward)
	clone.Reward.Kind = "Candy"
	return clone
end

function ClaimFx2.Create(p, state)
	state.Art = { Candy = Art2.Snowflake, ZGlyph = Art.ZGlyph }
	state.Palette = { Accent = Colors.Ice, Gold = Colors.Gold, ZText = Colors.ZText, ZStroke = Colors.ZStroke }
	state.StampFadeSeconds = 0.2
	state.CancelPendingOnHide = true
	function state.IsShown(p)
		return Fusion.peek(state.Open) and (not p.Spend or Fusion.peek(state.Tab) == "Path")
	end

	local shownGain = state.ShownGain
	local count = 0
	local function clearGain() -- 5 equivalent calls inferred from this helper
		count += 1
		if shownGain then
			shownGain:set(nil)
		end
	end
	local function countGain(p) -- 1 equivalent call inferred from this helper
		local gain = p.Gain
		if not shownGain or not gain or not gain.Before then
			return
		end
		count += 1
		local thisCount = count

		task.delay(ClaimFx.CountSeconds or tweenInfo.Time, function()
			if count ~= thisCount then
				return
			end
			if not state.IsShown(p) then
				clearGain() -- inferred equivalent call
				return
			end
			local numberValue = Instance.new("NumberValue")
			numberValue.Value = gain.Before
			numberValue.Changed:Connect(function(x)
				if count == thisCount then
					shownGain:set(math.floor(x + 0.5))
				end
			end)
			local tween = TweenService:Create(numberValue, tweenInfo, { Value = gain.Before + gain.Amount })
			tween.Completed:Connect(function()
				numberValue:Destroy()
				if count == thisCount then
					clearGain() -- inferred equivalent call
				end
			end)
			tween:Play()
			if state.Debug then
				state.Debug.Log("ClaimFx", { Phase = "Gain", Id = p.Id, Target = "ZBucks", Amount = gain.Amount })
			end
		end)
	end
	local onLand = state.OnLand
	function state.OnLand(p)
		onLand(p)
		if p.Gain then
			countGain(p) -- inferred equivalent call
		end
	end

	local claimFx = ClaimFx.Create(p, state)
	local press = claimFx.press
	local play = claimFx.play
	local fail = claimFx.fail
	local cancel = claimFx.cancel
	local mountPill = claimFx.mountPill
	function claimFx.press(p, p2)
		press(translate(p), p2) -- inferred equivalent call
		clearGain() -- inferred equivalent call
		if shownGain and p.Gain and p.Gain.Before then
			shownGain:set(p.Gain.Before)
		end
	end
	function claimFx.play(p, p2, p3)
		play(translate(p), p2, p3) -- inferred equivalent call
	end
	function claimFx.fail(message)
		fail(message)
		clearGain() -- inferred equivalent call
	end
	function claimFx.cancel()
		cancel()
		clearGain() -- inferred equivalent call
	end
	function claimFx.mountPill(kind: string, ...)
		mountPill(kind == "Snowflakes" and "Candy" or kind, ...)
	end
	return claimFx
end
return ClaimFx2