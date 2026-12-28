local LobbyGameStartCutsceneConfig = {
	SlotCount = 9,
	PrepareTimeout = 8,
	DepartureLeadTime = 0.5,
	CompletionTimeout = 9.5,
	HelicopterDuration = 12,
	SlotReleasePadding = 0.5,
	SlotStreamWait = 3,
	SwitchCamTime = 2.5,
	FadeMarkerTime = 7.933333333,
	InitialFadeTime = 0.25,
	FinalFadeTime = 0.08,
	StudioBlackHoldTime = 1.5,
	ParticipantSafetyTimeout = 30,

	Animations = {
		Person1TwoPlayers = "rbxassetid://118629194200600",
		Person1ThreeOrMore = "rbxassetid://89417579999443",
		Person2 = "rbxassetid://112340599424236",
		Person3 = "rbxassetid://117673803355040",
		Helicopter = "rbxassetid://123801992343041",

		SeatedIdles = {
			"rbxassetid://138456593729774",
			"rbxassetid://107622015700798",
			"rbxassetid://120137752770811",
			"rbxassetid://136926757335614",
		},
	},

	PersonStageTimeouts = {
		TwoPlayers = 4.5,
		ThreeOrMore = 7,
	},

	Sounds = {
		TurnOn = "rbxassetid://130598569401747",
		StartupFollowup = "rbxassetid://9113417759",
		Engine = "rbxassetid://119773355244525",
		Interior = "rbxassetid://109810223981955",
		Exterior = "rbxassetid://99103708154004",
		FlybyPass = "rbxassetid://83585410834471",
	},

	Audio = {
		TurnOnVolume = 0.8,
		StartupFollowupVolume = 1,
		StartupFollowupDelay = 0.05,
		EngineVolume = 0.45,
		InteriorVolume = 0.65,
		ExteriorVolume = 4,
		FlybyPassVolume = 4,
		EngineDelay = 0.15,
		EngineFadeIn = 0.25,
		InteriorFadeIn = 0.35,
		InteriorFadeOut = 0.35,
		ExteriorFadeIn = 0.35,
		ExteriorFadeOut = 0.4,
		CameraTransitionLeadTime = 0.4,
		InteriorMinDistance = 10,
		InteriorMaxDistance = 300,
		ExteriorMinDistance = 60,
		ExteriorMaxDistance = 900,
	},

	CameraShake = {
		SwitchFadeOut = 0.12,
		Interior = {
			Magnitude = 0.65,
			Roughness = 0.85,
			FadeIn = 0.35,
			FadeOut = 0.2,
			PositionInfluence = Vector3.new(0.06, 0.1, 0.04),
			RotationInfluence = Vector3.new(1, 0.4, 1.2),
		},
		Takeoff = {
			Magnitude = 1.2,
			Roughness = 8,
			FadeIn = 0.15,
			FadeOut = 0.12,
			PositionInfluence = Vector3.new(0.12, 0.15, 0.08),
			RotationInfluence = Vector3.new(1.4, 0.7, 1.6),
		},
		Flyby = {
			Magnitude = 4.5,
			Roughness = 15,
			FadeIn = 0.05,
			FadeOut = 0.08,
			PositionInfluence = Vector3.new(0.28, 0.22, 0.18),
			RotationInfluence = Vector3.new(4.5, 2, 5),
		},
	},
}

return table.freeze(LobbyGameStartCutsceneConfig)