local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local LocalPlayer = Players.LocalPlayer

local Fusion = require(ReplicatedStorage.Packages.Fusion)
local HUDService = require("@game/ReplicatedStorage/common/HUDService")

local scoped = Fusion.scoped
local peek = Fusion.peek

local set = { Live = true }

local _ = {
	Instakill = "rbxassetid://79847861071198",
	WalkSpeed = "rbxassetid://14549056586",
}

local TurkeyHuntBoostIndicators = {}

local scope
local screenGui
local visible
local visibleState
local textState
local scopeVisibleState
local scopeTextState

local done = false
local heartbeatConnection
local connections = {}
local elapsed = 0

local function formatTime(timeLeft: number?): string
	local timeLeft2 = math.max(0, math.ceil(timeLeft or 0))
	return string.format("%ds", timeLeft2)
end

local function isTurkeyHuntActive() -- 1 equivalent call inferred from this helper
	local turkeyHuntState = Workspace:GetAttribute("TurkeyHuntState")
	return turkeyHuntState and set[turkeyHuntState] == true
end

local function updateBoostStates()
	if not visible then
		return
	end
	local turkeyHuntActive = isTurkeyHuntActive() -- inferred equivalent call
	local turkeyHuntInstantKill = turkeyHuntActive and Workspace:GetAttribute("TurkeyHuntInstantKill") == true
	visibleState:set(turkeyHuntInstantKill)
	if turkeyHuntInstantKill then
		textState:set(formatTime(Workspace:GetAttribute("TurkeyHuntInstantKillTimeLeft")))
	else
		textState:set("0s")
	end

	local turkeyHuntWalkSpeedBoostExpires = LocalPlayer and LocalPlayer:GetAttribute("TurkeyHuntWalkSpeedBoostExpires")
	local timeLeft = 0
	if typeof(turkeyHuntWalkSpeedBoostExpires) == "number" then
		local now = if Workspace.GetServerTimeNow then Workspace:GetServerTimeNow() else os.clock()

		timeLeft = turkeyHuntWalkSpeedBoostExpires - now
	end
	local v = turkeyHuntActive and timeLeft > 0
	scopeVisibleState:set(v)
	if v then
		scopeTextState:set(formatTime(timeLeft))
	else
		scopeTextState:set("0s")
	end

	local currentVisibleState = turkeyHuntActive and (peek(visibleState) or peek(scopeVisibleState))
	visible:set(currentVisibleState)
end

local function createIconElement(data)
	return scope:New("Frame")({
		Name = data.Name,
		BackgroundTransparency = 1,
		Size = UDim2.fromOffset(48, 48),
		Visible = data.VisibleState,

		[Fusion.Children] = {
			scope:New("ImageLabel")({
				Name = "Icon",
				BackgroundTransparency = 1,
				Image = data.Image,
				Size = UDim2.fromScale(1, 1),
				ZIndex = 2,
			}),
			scope:New("TextLabel")({
				Name = "Timer",
				AnchorPoint = Vector2.new(0.5, 1),
				BackgroundTransparency = 0.35,
				BackgroundColor3 = Color3.new(0, 0, 0),
				TextColor3 = Color3.new(1, 1, 1),
				Font = Enum.Font.GothamBold,
				TextScaled = true,
				Size = UDim2.new(0.85, 0, 0.35, 0),
				Position = UDim2.new(0.5, 0, 1, 0),
				ZIndex = 3,
				Visible = data.VisibleState,
				Text = data.TextState,
				TextStrokeTransparency = 0.5,
			}),
		},
	})
end

local function initialize()
	if done then
		return
	end

	scope = scoped(Fusion)
	visibleState = scope:Value(false)
	textState = scope:Value("0s")
	scopeVisibleState = scope:Value(false)
	scopeTextState = scope:Value("0s")
	visible = scope:Value(false)

	local playerGui = LocalPlayer:WaitForChild("PlayerGui")
	screenGui = scope:New("ScreenGui")({
		Name = "TurkeyHuntBoostIndicators",
		Parent = playerGui,
		IgnoreGuiInset = true,
		ResetOnSpawn = false,
		DisplayOrder = 5,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	})

	scope:New("Frame")({
		Name = "BoostContainer",
		Parent = screenGui,
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 150),
		BackgroundTransparency = 1,
		AutomaticSize = Enum.AutomaticSize.XY,
		Size = UDim2.fromOffset(48, 48),
		Visible = visible,
		ZIndex = 10,

		[Fusion.Children] = {
			scope:New("UIListLayout")({
				FillDirection = Enum.FillDirection.Horizontal,
				Padding = UDim.new(0, 8),
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				VerticalAlignment = Enum.VerticalAlignment.Top,
				SortOrder = Enum.SortOrder.LayoutOrder,
			}),
			createIconElement({
				Name = "InstaKillIcon",
				Image = "rbxassetid://79847861071198",
				VisibleState = visibleState,
				TextState = textState,
			}),
			createIconElement({
				Name = "WalkSpeedIcon",
				Image = "rbxassetid://14549056586",
				VisibleState = scopeVisibleState,
				TextState = scopeTextState,
			}),
		},
	})

	table.insert(connections, Workspace:GetAttributeChangedSignal("TurkeyHuntState"):Connect(function()
		updateBoostStates()
	end))
	table.insert(connections, Workspace:GetAttributeChangedSignal("TurkeyHuntInstantKill"):Connect(function()
		updateBoostStates()
	end))
	table.insert(connections, Workspace:GetAttributeChangedSignal("TurkeyHuntInstantKillTimeLeft"):Connect(function()
		updateBoostStates()
	end))
	if LocalPlayer then
		table.insert(
			connections,
			LocalPlayer:GetAttributeChangedSignal("TurkeyHuntWalkSpeedBoostExpires"):Connect(function()
				updateBoostStates()
			end)
		)
	end

	heartbeatConnection = RunService.Heartbeat:Connect(function(dt)
		elapsed += dt
		if elapsed >= 0.15 then
			elapsed = 0
			updateBoostStates()
		end
	end)

	updateBoostStates()
	done = true
end

function TurkeyHuntBoostIndicators:Show()
	if done then
		updateBoostStates()
	else
		initialize()
	end
end

function TurkeyHuntBoostIndicators:Hide()
	if visible then
		visible:set(false)
	end
end

return TurkeyHuntBoostIndicators