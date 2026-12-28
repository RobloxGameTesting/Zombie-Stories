local FastCastRedux = {}
FastCastRedux.DebugLogging = false
FastCastRedux.VisualizeCasts = false
FastCastRedux.__index = FastCastRedux
FastCastRedux.__type = "FastCast"

FastCastRedux.HighFidelityBehavior = {
	Default = 1,
	Always = 3,
}

local ActiveCast = require("@self/ActiveCast")
local Signal = require("@self/Signal")
local Table = require("@self/Table")

local TypeDefinitions = require("@self/TypeDefinitions")

ActiveCast.SetStaticFastCastReference(FastCastRedux)

function FastCastRedux.new()
	return setmetatable({
		LengthChanged = Signal.new("LengthChanged"),
		RayHit = Signal.new("RayHit"),
		RayPierced = Signal.new("RayPierced"),
		CastTerminating = Signal.new("CastTerminating"),
		WorldRoot = workspace,
	}, FastCastRedux)
end

function FastCastRedux.newBehavior()
	return {
		RaycastParams = nil,
		Acceleration = Vector3.new(),
		MaxDistance = 1000,
		CanPierceFunction = nil,
		HighFidelityBehavior = FastCastRedux.HighFidelityBehavior.Default,
		HighFidelitySegmentSize = 0.5,
		CosmeticBulletTemplate = nil,
		CosmeticBulletProvider = nil,
		CosmeticBulletContainer = nil,
		AutoIgnoreContainer = true,
	}
end

local behavior = FastCastRedux.newBehavior()
function FastCastRedux:Fire(vector3: Vector3, vector3_2: Vector3, p, p2)
	if p2 == nil then p2 = behavior end

	local activeCast = ActiveCast.new(self, vector3, vector3_2, p, p2)
	activeCast.RayInfo.WorldRoot = self.WorldRoot
	return activeCast
end

return FastCastRedux