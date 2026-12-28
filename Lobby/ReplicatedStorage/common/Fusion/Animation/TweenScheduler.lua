local RunService = game:GetService("RunService")

local Package = script.Parent.Parent
local Types = require(Package.Types)
local lerpType = require(Package.Animation.lerpType)
local getTweenRatio = require(Package.Animation.getTweenRatio)
local updateAll = require(Package.Dependencies.updateAll)

local TweenScheduler = {}

local v = { __mode = "k" }
local set = {}
setmetatable(set, v)

function TweenScheduler.add(key)
	set[key] = true
end

function TweenScheduler.remove(key)
	set[key] = nil
end

local function updateAllTweens()
	local now = os.clock()

	for k in pairs(set) do
		local elapsed = now - k._currentTweenStartTime

		if elapsed > k._currentTweenDuration then
			if k._currentTweenInfo.Reverses then
				k._currentValue = k._prevValue
			else
				k._currentValue = k._nextValue
			end
			k._currentlyAnimating = false
			updateAll(k)
			TweenScheduler.remove(k)
		else
			local tweenRatio = getTweenRatio(k._currentTweenInfo, elapsed)
			k._currentValue = lerpType(k._prevValue, k._nextValue, tweenRatio)

			k._currentlyAnimating = true
			updateAll(k)
		end
	end
end

RunService:BindToRenderStep(
	"__FusionTweenScheduler",
	Enum.RenderPriority.First.Value,
	updateAllTweens
)

return TweenScheduler