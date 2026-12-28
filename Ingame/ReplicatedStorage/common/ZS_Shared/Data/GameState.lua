local RunService = game:GetService("RunService")

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Signal = require("@game/ReplicatedStorage/common/Signal")
local TutorialProgressionPolicy = require(script.Parent.TutorialProgressionPolicy)

local GameState = {}

local isTestUniverse = game.GameId == 1970013852

RunService:IsStudio()

local result = os.date("*t")
local christmasActive = result.month == 12 and result.day >= 20

local placeType = workspace:GetAttribute("PlaceType")
local isLobby = placeType == "Lobby"
local isArcade = placeType == "Arcade"
local isStory = placeType == "Story"
local resolved = TutorialProgressionPolicy.Resolve(placeType)

GameState.Data = {
	IsLobby = isLobby,
	IsArcade = isArcade,
	IsStory = isStory,
	IsTutorial = resolved.IsTutorial,
	IsTutorialMission = resolved.IsTutorialMission,
	IsTutorialPlace = resolved.IsTutorialPlace,
	ServerLoaded = false,
	SkipSpecialAwards = false,
	EasyModifiersActive = false,
	ModifiersActive = false,

	ClassXpActive = resolved.ClassXpActive,
	PersistentProgressionActive = resolved.PersistentProgressionActive,
	QuestSystemActive = resolved.QuestSystemActive,

	Events = { ChristmasActive = christmasActive },

	IsTestUniverse = isTestUniverse,
	Variables = {
		ZBucksMultiplier = 1,
		XPMultiplier = 1,

		PlayerDamageTaken = 1,
		PlayerDowns = 3,
		ZombieHealth = 1,
		ZombieSpeed = 1,
		ZombieDamage = 1,
		ZombieSpawnRate = 1,
		ZombieSlowdown = 1,
		ZombieSlowdownEnabled = true,
		ZombiesExplodeOnDeath = false,
		ZombieExplodeDamage = 1,
		ZombieExplodeRadius = 1,
		ZombieAttackSpeed = 1,
		ZombieAttackDelay = 1,

		HeadshotOnly = false,
		TurkeyZombieChance = 0,

		DefaultMusicEnabled = true,

		WallhackEnabled = false,
		MotionSicknessEnabled = false,
		HalfBlindEnabled = false,
		BreakdancingZombiesEnabled = false,
		PartyModeEnabled = false,

		PlayerSpeed = 1,
		FireRate = 1,
		WeaponSpread = 1,
		SlidingEnabled = true,
		JumpingEnabled = true,

		GivePrimary = true,
		GiveSecondary = true,
		GiveMelee = true,
		GiveAbility = true,

		ForcePrimary = "",
		ForceSecondary = "",
		ForceMelee = "",
		ForceAbility = "",
	},

	ActiveModifiers = {},
}

GameState.LocalState = {
	NPCRotation = CFrame.Angles(0, 0, 0),
	RotationAxis = {
		X = 0,
		Y = 0,
		Z = 0,
	},
}

GameState.Signals = {}

local set = { ActiveModifiers = true }

local function deepTraverse(items, signals)
	for k, item in items do
		if type(item) == "table" and not set[k] then
			signals[k] = {}
			deepTraverse(item, signals[k])
		else
			signals[k] = Signal.new()
		end
	end
end

deepTraverse(GameState.Data, GameState.Signals)

return GameState