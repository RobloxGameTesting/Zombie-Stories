local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Fusion = require(ReplicatedStorage.Packages.Fusion)
local scope = Fusion.scoped(Fusion)

local Signal = require("@game/ReplicatedStorage/common/Signal")

local PlayerDatabase = {}

PlayerDatabase.PlayerGui = scope:Value(nil)
PlayerDatabase.Loaded = scope:Value(false)
PlayerDatabase.EnableCursor = scope:Value(0)

PlayerDatabase.State = {}
PlayerDatabase.Data = {}
PlayerDatabase.Game = {}
PlayerDatabase.LocalState = { PlayerGui = PlayerDatabase.PlayerGui }

PlayerDatabase.QuitSignal = Signal.new()
PlayerDatabase.UIOpenSignal = Signal.new()

PlayerDatabase.Signals = {
	Quit = PlayerDatabase.QuitSignal,
	UIOpen = PlayerDatabase.UIOpenSignal,
	StatusMessage = Signal.new(),
	BannerMessage = Signal.new(),
	CloseSummary = Signal.new(),
}

PlayerDatabase.QuestList = {}

PlayerDatabase.Scope = scope

return PlayerDatabase