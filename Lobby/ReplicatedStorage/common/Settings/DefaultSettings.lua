local MainMenuThemes = require("./MainMenuThemes")

return {
	Graphics = {
		QualityTier = "Auto",
		Ragdolls = true,
		Flinching = true,
		HeadgearHeadshot = false,
		BulletHoles = true,
		ArmorDestroyEffect = true,
		ZombieQuality = 4,
		ParticleQuality = 4,
		BaseFOV = 70,
		AnimatedTextures = true,
		RagdollTimer = 4,
		BulletTracers = true,
		BulletShells = true,
		HideNearbyPlayers = false,
		ShowMeleeHitboxes = false,
		DisplayDamageIndicators = false,
		ProceduralAnimations = true,
	},

	Sound = {
		RagdollSounds = true,
		MusicVolume = 1,
		VoiceVolume = 1,
		MainMenuTheme = MainMenuThemes.Ambience,
	},

	Meta = { SettingsMigration = 0 },

	MainMenu = {
		TradeEnabled = true,
		ShowLevel = true,
		ShowStats = true,
	},

	Camera = {
		MaxCameraDistance = 6,
		ThirdPersonSide = 1,
		PinchToZoom = true,
		ScrollWheelZoom = true,
	},

	Controls = {
		Sensitivity = 1,
		AimingSensitivity = 1,
		AutoShoot = true,
		AutoJump = false,
		DPadSelection = false,
		ShowEditButton = false,
		DynamicStaminaUI = true,
		MobileSelectionMode = 1,
		GamepadSelectionMode = 1,
		ShowControlHints = true,
		HotbarScale = 0.95,
		Binds = {
			Reload = {
				Keyboard = Enum.KeyCode.R,
				Mouse = nil,
				Gamepad = Enum.KeyCode.ButtonX,
			},
			PrimaryAttack = {
				Keyboard = nil,
				Mouse = Enum.UserInputType.MouseButton1,
				Gamepad = Enum.KeyCode.ButtonR2,
			},
			SecondaryAttack = {
				Keyboard = nil,
				Mouse = Enum.UserInputType.MouseButton2,
				Gamepad = Enum.KeyCode.ButtonL2,
			},
			ToggleSecondaryAttack = {
				Keyboard = Enum.KeyCode.Q,
				Mouse = nil,
				Gamepad = nil,
			},
			Firemode = {
				Keyboard = Enum.KeyCode.B,
				Mouse = nil,
				Gamepad = Enum.KeyCode.ButtonY,
			},
			QuickMeleeAndBlock = {
				Keyboard = Enum.KeyCode.V,
				Mouse = nil,
				Gamepad = nil,
			},
			OffHandUse = {
				Keyboard = Enum.KeyCode.F,
				Mouse = nil,
				Gamepad = Enum.KeyCode.ButtonR1,
			},

			SprintHold = {
				Keyboard = Enum.KeyCode.LeftShift,
				Mouse = nil,
				Gamepad = nil,
			},
			SprintToggle = {
				Keyboard = nil,
				Mouse = nil,
				Gamepad = Enum.KeyCode.ButtonL3,
			},
			CrouchHold = {
				Keyboard = Enum.KeyCode.LeftControl,
				Mouse = nil,
				Gamepad = nil,
			},
			CrouchToggle = {
				Keyboard = Enum.KeyCode.C,
				Mouse = nil,
				Gamepad = nil,
			},
			ProneToggle = {
				Keyboard = Enum.KeyCode.X,
				Mouse = nil,
				Gamepad = nil,
			},
			CrouchProneToggle = {
				Keyboard = nil,
				Mouse = nil,
				Gamepad = Enum.KeyCode.ButtonB,
			},

			ToggleControlHints = {
				Keyboard = Enum.KeyCode.H,
				Mouse = nil,
				Gamepad = nil,
			},
			Thirdperson = {
				Keyboard = Enum.KeyCode.Z,
				Mouse = nil,
				Gamepad = Enum.KeyCode.ButtonR3,
			},
			PromptInteract = {
				Keyboard = Enum.KeyCode.E,
				Mouse = nil,
				Gamepad = Enum.KeyCode.ButtonX,
			},
			LeaderboardToggle = {
				Keyboard = nil,
				Mouse = nil,
				Gamepad = nil,
			},
			LeaderboardHold = {
				Keyboard = Enum.KeyCode.Tab,
				Mouse = nil,
				Gamepad = nil,
			},
			NVGToggle = {
				Keyboard = Enum.KeyCode.N,
				Mouse = nil,
				Gamepad = Enum.KeyCode.ButtonL1,
			},
			QuickChat = {
				Keyboard = Enum.KeyCode.G,
				Mouse = nil,
				Gamepad = nil,
			},
		},
	},
}