local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Fusion = require(ReplicatedStorage.Packages.Fusion)
local Children = Fusion.Children

local PlayerDatabase = require("../../Data/PlayerDatabase")
local AnnouncementToast = require("../Components/AnnouncementToast")
local zap = require("@game/ReplicatedStorage/common/zap")

local AnnouncementController = {}

local scope = Fusion.scoped(Fusion)
local frame = scope:New("Frame")({
	Name = "ToastContainer",
	Size = UDim2.new(0.42, 0, 0, 0),
	AutomaticSize = Enum.AutomaticSize.Y,
	Position = UDim2.new(0.5, 0, 0, 56),
	AnchorPoint = Vector2.new(0.5, 0),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,

	[Children] = {
		scope:New("UISizeConstraint")({
			MinSize = Vector2.new(300, 0),
			MaxSize = Vector2.new(520, 10000),
		}),
		scope:New("UIListLayout")({
			FillDirection = Enum.FillDirection.Vertical,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, 8),
		}),
	},
})

scope:New("ScreenGui")({
	Name = "AdminAnnouncements",
	Parent = PlayerDatabase.PlayerGui,
	DisplayOrder = 50,
	ResetOnSpawn = false,
	IgnoreGuiInset = false,

	[Children] = { frame },
})

local states = {}
local layoutOrder = 0

local function removeActive(state)
	for index, state2 in states do
		if state2 == state then
			table.remove(states, index)
			return
		end
	end
end

local function dismiss(state)
	if state.closing then
		return
	end

	state.closing = true
	removeActive(state)
	state.transparency:set(1)

	task.delay(0.35, function()
		state.scope:doCleanup()
	end)
end

function AnnouncementController.Push(data)
	if type(data) ~= "table" then
		return
	end
	if type(data.userId) ~= "number" or type(data.username) ~= "string" or type(data.message) ~= "string" then
		return
	end

	while #states >= 3 do
		dismiss(states[1])
	end
	layoutOrder += 1

	local scope2 = scope:innerScope()
	local state = {
		scope = scope2,
		transparency = scope2:Value(1),
		closing = false,
	}
	table.insert(states, state)

	local announcementToast = AnnouncementToast({
		scope = scope2,
		UserId = data.userId,
		Username = data.username,
		Message = data.message,
		Transparency = state.transparency,
		LayoutOrder = layoutOrder,
	})
	announcementToast.Parent = frame

	task.defer(function()
		if not state.closing then
			state.transparency:set(0)
		end
	end)

	local duration = if type(data.duration) == "number" then math.clamp(data.duration, 3, 30) else 8

	task.delay(duration, function()
		dismiss(state)
	end)
end

zap.AdminAnnouncement.On(function(data)
	AnnouncementController.Push(data)
end)

return AnnouncementController