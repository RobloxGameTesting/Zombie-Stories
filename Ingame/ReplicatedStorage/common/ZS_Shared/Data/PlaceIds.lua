local live = {
	Lobby = 2984072291,
	StoryVoxel = 6554938877,
	StoryFuture = 5595752541,
	Arcade = 97735511535421,
	LiveEvent = 100844610243904,
	TutorialMission = 5032519607,
	Tutorial = 5000689969,
}

local test = {
	Lobby = 5621183319,
	StoryVoxel = 9377674517,
	StoryFuture = 9377693378,
	Arcade = 120355117665363,
	LiveEvent = 94647312974854,
	TutorialMission = 71439674109676,
	Tutorial = 118422982913465,
}

local isTestUniverse = game.GameId == 1970013852
local v = if isTestUniverse then test else live
return table.freeze({
	Lobby = v.Lobby,
	StoryVoxel = v.StoryVoxel,
	StoryFuture = v.StoryFuture,
	Arcade = v.Arcade,
	LiveEvent = v.LiveEvent,
	TutorialMission = v.TutorialMission,
	Tutorial = v.Tutorial,

	IsTestUniverse = isTestUniverse,
	UniverseIds = { Live = 653118530, Testing = 1970013852 },
	Live = live,
	Test = test,
})