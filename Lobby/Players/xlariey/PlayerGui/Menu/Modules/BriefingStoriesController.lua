local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LocalPlayer = Players.LocalPlayer

local Fusion = require(ReplicatedStorage.Packages.Fusion)
local peek = Fusion.peek
local fusion_utils = require(ReplicatedStorage.common.fusion_utils)

local StorySelect = require(script.Parent.StorySelect)
local LobbyNet = require(script.Parent.LobbyNet)
local LobbyUIFlags = require(script.Parent.LobbyUIFlags)

local BriefingStoriesController = {}

local done = false
local scope
local state
local screenGui
local storySelect
local mountedSurface
local options = {}
local scopeState
local v

local function withDebounce(callback) -- 2 equivalent calls inferred from this helper
	if _G.MenuDebounce == true then
		return
	end
	_G.MenuDebounce = true
	callback()
	task.delay(1, function()
		_G.MenuDebounce = false
	end)
end

function BriefingStoriesController.SetCallbacks(options2)
	options = options2 or {}
end

function BriefingStoriesController.Init()
	if done then
		return
	end
	done = true

	scope = Fusion.scoped(Fusion, fusion_utils)
	state = scope:Value(false)
	scopeState = scope:Value(false)

	screenGui = scope:New("ScreenGui")({
		Name = "FusionBriefingStories",
		Parent = LocalPlayer:WaitForChild("PlayerGui"),
		ResetOnSpawn = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		DisplayOrder = 5,
		Enabled = state,
	})

	storySelect = StorySelect({
		scope = scope,
		Parent = nil,
		Visible = state,
		OpenState = state,
		FriendsOnly = if LobbyUIFlags.BriefingFriendsOnly then scopeState else nil,
		GetInitialSelection = function()
			local initialSelection = v
			v = nil
			return initialSelection
		end,
		onPlay = function(p, p2, p3, p4)
			withDebounce(function() -- inferred equivalent call
				state:set(false)
				if options.onPlay then
					options.onPlay(p, p2, p3, p4, peek(scopeState))
				else
					LobbyNet.createPublicQueue(p, p2, p3, p4)
				end
			end)
		end,
		onSolo = function(p, p2, p3, p4)
			withDebounce(function() -- inferred equivalent call
				state:set(false)
				if options.onSolo then
					options.onSolo(p, p2, p3, p4)
				else
					LobbyNet.playSolo(p, p2, p3, p4)
				end
			end)
		end,
		onSelectionChanged = function(p, p2, p3, p4)
			if options.onSelectionChanged then
				options.onSelectionChanged(p, p2, p3, p4)
			end
		end,
		onClose = function()
			state:set(false)
			if options.onClose then
				options.onClose()
			else
				LobbyNet.briefingCreateCancel()
			end
		end,
	})
end

function BriefingStoriesController.MountToSurface(parent): boolean
	if not done or not storySelect or not parent then
		return false
	end

	mountedSurface = parent
	storySelect.Parent = parent
	storySelect.AnchorPoint = Vector2.new(0.5, 0.5)
	storySelect.Position = UDim2.fromScale(0.5, 0.5)
	storySelect.Size = UDim2.fromScale(1, 1)
	return true
end

function BriefingStoriesController.MountToScreen(): boolean
	if not done or not storySelect or not screenGui then
		return false
	end

	mountedSurface = nil
	storySelect.Parent = screenGui
	storySelect.AnchorPoint = Vector2.new(0.5, 0.5)
	storySelect.Position = UDim2.fromScale(0.5, 0.5)
	storySelect.Size = UDim2.fromScale(0.96, 0.82)
	return true
end

function BriefingStoriesController.Detach()
	if storySelect then
		storySelect.Parent = nil
	end
	mountedSurface = nil
end

function BriefingStoriesController.Open(p)
	if state then
		v = p
		scopeState:set(p ~= nil and p.friendsOnly == true)
		if storySelect and storySelect.Parent == nil then
			BriefingStoriesController.MountToScreen()
		end
		state:set(true)
	end
end

function BriefingStoriesController.Close()
	if state then
		state:set(false)
	end
end

function BriefingStoriesController.IsOpen(): boolean
	return state ~= nil and peek(state) == true
end

function BriefingStoriesController.GetMountedSurface()
	return mountedSurface
end

return BriefingStoriesController