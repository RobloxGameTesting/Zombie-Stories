local Enums = {
	HumanoidControlType = {
		Default = 1,
		Locked = 2,
		Forced = 3,
		ForcedRespectCamera = 4,
	},

	PhysBallType = {
		Default = 1,
		Dive = 2,
	},
}
return setmetatable(Enums, { __index = Enum })