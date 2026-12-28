local RunService = game:GetService("RunService")

local Package = script.Parent.Parent
local Types = require(Package.Types)
local packType = require(Package.Animation.packType)
local springCoefficients = require(Package.Animation.springCoefficients)
local updateAll = require(Package.Dependencies.updateAll)

local SpringScheduler = {}

local stateSet = {}
local lastTime = os.clock()

function SpringScheduler.add(self)
	self._lastSchedule = lastTime
	self._startDisplacements = {}
	self._startVelocities = {}
	for i, springGoal in ipairs(self._springGoals) do
		self._startDisplacements[i] = self._springPositions[i] - springGoal
		self._startVelocities[i] = self._springVelocities[i]
	end

	stateSet[self] = true
end

function SpringScheduler.remove(key)
	stateSet[key] = nil
end

local function updateAllSprings()
	local set = {}
	lastTime = os.clock()

	for k in pairs(stateSet) do
		local v, v2, v3, v4 = springCoefficients(lastTime - k._lastSchedule, k._currentDamping, k._currentSpeed)

		local springPositions = k._springPositions
		local springVelocities = k._springVelocities
		local startDisplacements = k._startDisplacements
		local startVelocities = k._startVelocities
		local flag = false

		for i, springGoal in ipairs(k._springGoals) do
			local startDisplacement = startDisplacements[i]
			local startVelocity = startVelocities[i]
			local sum = startDisplacement * v + startVelocity * v2
			local springVelocity = startDisplacement * v3 + startVelocity * v4

			if math.abs(sum) > 0.0001 or math.abs(springVelocity) > 0.0001 then
				flag = true
			end

			springPositions[i] = sum + springGoal
			springVelocities[i] = springVelocity
		end

		if not flag then
			set[k] = true
		end
	end

	for k in pairs(stateSet) do
		k._currentValue = packType(k._springPositions, k._currentType)
		updateAll(k)
	end

	for k in pairs(set) do
		stateSet[k] = nil
	end
end

RunService:BindToRenderStep(
	"__FusionSpringScheduler",
	Enum.RenderPriority.First.Value,
	updateAllSprings
)

return SpringScheduler