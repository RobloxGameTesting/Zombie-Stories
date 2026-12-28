local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Fusion = require(ReplicatedStorage.Packages.Fusion)
local fusion_utils = require(ReplicatedStorage.common.fusion_utils)
local UIKit = require(ReplicatedStorage.common.ZS_Framework.UI.UIKit)
local Theme = require(ReplicatedStorage.common.ZS_Framework.UI.Theme)

local LocalPlayer = Players.LocalPlayer
local scope = Fusion.scoped(Fusion, fusion_utils)

local list = { "Map", "centerRoom", "arcadeEntrance" }

local udim = UDim2.fromScale(6, 3)

local LobbyArcadeHologram = {}

local debounce = false
local options = {}
local billboardGui
local arcadeHologramAnchor
local scope2
local instance
local uiStroke
local scanGradient
local tween
local billboardGuiTween
local tween2
local uiStrokeTween
local thread
local renderSteppedConnection
local childAddedConnection
local childRemovedConnection
local descendantAddedConnection
local descendantRemovingConnection
local lastNormalizedChild
local lastPath
local debounce2 = false
local elapsed = 0

local function disconnect(connection) -- 7 equivalent calls inferred from this helper
	if connection then
		connection:Disconnect()
	end
end

local function cancelTween(tween) -- 4 equivalent calls inferred from this helper
	if tween then
		tween:Cancel()
		tween:Destroy()
	end
end

local function normalizeName(text): (string, number) -- 4 equivalent calls inferred from this helper
	return string.lower(text):gsub("[^%w]", "")
end

local function findNormalizedChild(parent, text)
	local name = normalizeName(text) -- inferred equivalent call
	for _, child in ipairs(parent:GetChildren()) do
		if normalizeName(child.Name) == name then -- inferred equivalent call
			return child
		end
	end
	return nil
end

local function resolvePath()
	local Workspace = workspace
	for _, text in ipairs(list) do
		Workspace = findNormalizedChild(Workspace, text)
		if not Workspace then
			return nil
		end
	end
	return Workspace
end

local function getLargestBasePart(path)
	local largestBasePart
	local maxValue = -math.huge
	for _, part in ipairs(path:GetDescendants()) do
		if part:IsA("BasePart") then
			local size = part.Size
			local product = size.X * size.Y * size.Z
			if
				not largestBasePart
				or product > maxValue
				or product == maxValue and part.Name < largestBasePart.Name
			then
				largestBasePart = part
				maxValue = product
			end
		end
	end
	return largestBasePart
end

local function resolveAnchor(path)
	local hologramOffsetY = path:GetAttribute("HologramOffsetY")
	if typeof(hologramOffsetY) ~= "number" then
		hologramOffsetY = 0
	end

	local normalizedChild = findNormalizedChild(path, "HologramAnchor")
	if normalizedChild and normalizedChild:IsA("BasePart") then
		local position = normalizedChild.Position + Vector3.new(0, hologramOffsetY, 0)
		local cframe = CFrame.new(position) * normalizedChild.CFrame.Rotation
		return normalizedChild, normalizedChild.CFrame:ToObjectSpace(cframe)
	end

	local largestBasePart = getLargestBasePart(path)
	if not largestBasePart then
		return nil
	end

	local success, boundingBox, v = pcall(path.GetBoundingBox, path)
	if not success or typeof(boundingBox) ~= "CFrame" or typeof(v) ~= "Vector3" then
		local worldPoint = largestBasePart.CFrame:PointToWorldSpace(Vector3.new(0, largestBasePart.Size.Y * 0.5, 0))
		worldPoint += Vector3.new(0, hologramOffsetY, 0)
		local cframe = CFrame.new(worldPoint) * largestBasePart.CFrame.Rotation
		return largestBasePart, largestBasePart.CFrame:ToObjectSpace(cframe)
	end

	local worldPoint = boundingBox:PointToWorldSpace(Vector3.new(0, v.Y * 0.5, 0))
	local position = worldPoint + Vector3.new(0, hologramOffsetY, 0)

	return largestBasePart, largestBasePart.CFrame:ToObjectSpace(CFrame.new(position))
end

local function createScanTransparency(): NumberSequence
	return NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.88),
		NumberSequenceKeypoint.new(0.18, 0.88),
		NumberSequenceKeypoint.new(0.2, 0.18),
		NumberSequenceKeypoint.new(0.34, 0.18),
		NumberSequenceKeypoint.new(0.36, 0.88),
		NumberSequenceKeypoint.new(0.68, 0.88),
		NumberSequenceKeypoint.new(0.7, 0.25),
		NumberSequenceKeypoint.new(0.84, 0.25),
		NumberSequenceKeypoint.new(0.86, 0.88),
		NumberSequenceKeypoint.new(1, 0.88),
	})
end

local function buildBillboard(parent, cframe)
	scope2 = scope:innerScope(fusion_utils)

	arcadeHologramAnchor = Instance.new("Attachment")
	arcadeHologramAnchor.Name = "ArcadeHologramAnchor"
	arcadeHologramAnchor.CFrame = cframe
	arcadeHologramAnchor.Parent = parent

	billboardGui = scope2:New("BillboardGui")({
		Name = "LobbyArcadeHologram",
		Parent = LocalPlayer:WaitForChild("PlayerGui"),
		Adornee = arcadeHologramAnchor,
		Size = udim,
		AlwaysOnTop = false,
		LightInfluence = 0,
		MaxDistance = 120,
		ResetOnSpawn = false,
		StudsOffsetWorldSpace = Vector3.new(0, -0.15, 0),
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
	})

	instance = UIKit.Panel({
		scope = scope2,
		Name = "ArcadePanel",
		Size = UDim2.fromScale(0.92, 0.72),
		Position = UDim2.new(0.5, 0, 0.38, 0),
		BackgroundColor3 = Theme.Menu.PanelInset,
		BackgroundTransparency = 0.45,
		CornerRadius = UDim.new(0, Theme.Menu.CornerRadius),
		StrokeColor3 = Theme.Menu.AccentCyan,
		StrokeThickness = 1,
		StrokeTransparency = 0.08,
		ZIndex = 2,
		Parent = billboardGui,
		Children = {
			scope2:New("Frame")({
				Name = "Scanlines",
				Size = UDim2.fromScale(1, 1),
				BackgroundColor3 = Theme.Menu.AccentCyan,
				BackgroundTransparency = 0.5,
				BorderSizePixel = 0,
				ZIndex = 3,
				[scope2.Children] = {
					scope2:New("UIGradient")({
						Name = "ScanGradient",
						Transparency = createScanTransparency(),
						Rotation = 90,
					}),
				},
			}),
			scope2:New("TextLabel")({
				Name = "TitleGhost",
				Position = UDim2.new(0, 2, 0.25, 1),
				Size = UDim2.new(1, 0, 0.5, 0),
				BackgroundTransparency = 1,
				Text = "ARCADE",
				Font = Theme.Menu.Fonts.Title,
				TextColor3 = Theme.Menu.AccentCyan,
				TextTransparency = 0.72,
				TextScaled = true,
				TextXAlignment = Enum.TextXAlignment.Center,
				TextYAlignment = Enum.TextYAlignment.Center,
				ZIndex = 4,
			}),
			scope2:New("TextLabel")({
				Name = "Title",
				Position = UDim2.new(0, -1, 0.25, -1),
				Size = UDim2.new(1, 0, 0.5, 0),
				BackgroundTransparency = 1,
				Text = "ARCADE",
				Font = Theme.Menu.Fonts.Title,
				TextColor3 = Theme.Menu.AccentCyan,
				TextScaled = true,
				TextXAlignment = Enum.TextXAlignment.Center,
				TextYAlignment = Enum.TextYAlignment.Center,
				ZIndex = 5,
			}),
		},
	})
	instance.ClipsDescendants = true
	uiStroke = instance:FindFirstChildOfClass("UIStroke")
	scanGradient = instance:FindFirstChild("Scanlines") and instance.Scanlines:FindFirstChild("ScanGradient")
end

local function setAnimationPaused(animationPaused) -- 1 equivalent call inferred from this helper
	if animationPaused then
		if tween then
			tween:Pause()
		end
		if billboardGuiTween then
			billboardGuiTween:Pause()
		end
		if tween2 then
			tween2:Pause()
		end
		if uiStrokeTween then
			uiStrokeTween:Pause()
		end
	else
		if tween then
			tween:Play()
		end
		if billboardGuiTween then
			billboardGuiTween:Play()
		end
		if tween2 then
			tween2:Play()
		end
		if uiStrokeTween then
			uiStrokeTween:Play()
		end
	end
end

local function startAnimations()
	scanGradient.Offset = Vector2.new(0, -1)
	tween = TweenService:Create(
		scanGradient,
		TweenInfo.new(2.5, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, -1, false),
		{ Offset = Vector2.new(0, 1) }
	)
	tween:Play()

	billboardGuiTween = TweenService:Create(
		billboardGui,
		TweenInfo.new(3, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
		{ StudsOffsetWorldSpace = Vector3.new(0, 0.15, 0) }
	)
	billboardGuiTween:Play()

	thread = task.spawn(function()
		while debounce and instance and instance.Parent do
			task.wait(math.random(3, 6))
			if debounce and billboardGui.Enabled then
				tween2 = TweenService:Create(instance, TweenInfo.new(0.06), { BackgroundTransparency = 0.7 })
				uiStrokeTween = uiStroke and TweenService:Create(uiStroke, TweenInfo.new(0.06), { Transparency = 0.35 })
				tween2:Play()
				if uiStrokeTween then
					uiStrokeTween:Play()
				end
				tween2.Completed:Wait()
				tween2:Destroy()
				tween2 = nil
				if uiStrokeTween then
					uiStrokeTween:Destroy()
					uiStrokeTween = nil
				end
				instance.BackgroundTransparency = 0.45
				if uiStroke then
					uiStroke.Transparency = 0.08
				end
			end
		end
	end)
end

local function updateVisibility()
	if not billboardGui or not arcadeHologramAnchor then
		return
	end
	if options.UsePerfCulling ~= true then
		billboardGui.Enabled = true
		setAnimationPaused(false) -- inferred equivalent call
		return
	end

	local character = LocalPlayer.Character
	local humanoidRootPart = character and character:FindFirstChild("HumanoidRootPart")
	local v = humanoidRootPart and (humanoidRootPart.Position - arcadeHologramAnchor.WorldPosition).Magnitude <= 120
	billboardGui.Enabled = v == true
	setAnimationPaused(not v)
end

local function unmountPresentation()
	if thread then
		task.cancel(thread)
		thread = nil
	end
	cancelTween(tween) -- inferred equivalent call
	cancelTween(billboardGuiTween) -- inferred equivalent call
	cancelTween(tween2) -- inferred equivalent call
	cancelTween(uiStrokeTween) -- inferred equivalent call
	tween = nil
	billboardGuiTween = nil
	tween2 = nil
	uiStrokeTween = nil
	if scope2 then
		scope2:doCleanup()
		scope2 = nil
	end
	billboardGui = nil
	if arcadeHologramAnchor then
		arcadeHologramAnchor:Destroy()
		arcadeHologramAnchor = nil
	end
	instance = nil
	uiStroke = nil
	scanGradient = nil
	lastPath = nil
end

local fn

local function queueRemount() -- 4 equivalent calls inferred from this helper
	if debounce2 then
		return
	end
	debounce2 = true
	task.defer(function()
		if debounce then
			fn()
		end
		debounce2 = false
	end)
end

local function watchMapChildren(normalizedChild)
	if lastNormalizedChild == normalizedChild then
		return
	end
	lastNormalizedChild = normalizedChild
	disconnect(descendantAddedConnection) -- inferred equivalent call
	disconnect(descendantRemovingConnection) -- inferred equivalent call
	descendantAddedConnection = nil
	descendantRemovingConnection = nil
	if not normalizedChild then
		return
	end
	descendantAddedConnection = normalizedChild.DescendantAdded:Connect(function()
		queueRemount() -- inferred equivalent call
	end)
	descendantRemovingConnection = normalizedChild.DescendantRemoving:Connect(function()
		queueRemount() -- inferred equivalent call
	end)
end

fn = function(): boolean
	if not debounce then
		return false
	end

	local normalizedChild = findNormalizedChild(workspace, "Map")
	watchMapChildren(normalizedChild)

	local path = resolvePath()
	if billboardGui then
		local isDescendant = arcadeHologramAnchor
			and arcadeHologramAnchor.Parent
			and path
			and lastPath == path
			and arcadeHologramAnchor.Parent:IsDescendantOf(path)
		local hasParent = billboardGui.Parent ~= nil
		if isDescendant and hasParent then
			return true
		end
		unmountPresentation()
	end

	if not path then
		return false
	end

	local anchor, cframe = resolveAnchor(path)
	if not anchor then
		return false
	end

	buildBillboard(anchor, cframe)
	lastPath = path
	startAnimations()
	updateVisibility()
	return true
end

function LobbyArcadeHologram.Init(options2)
	if debounce then
		return
	end
	debounce = true
	options = options2 or {}

	childAddedConnection = workspace.ChildAdded:Connect(function(child)
		if normalizeName(child.Name) == "map" then -- inferred equivalent call
			queueRemount() -- inferred equivalent call
		end
	end)
	childRemovedConnection = workspace.ChildRemoved:Connect(function(child)
		if normalizeName(child.Name) == "map" then -- inferred equivalent call
			queueRemount() -- inferred equivalent call
		end
	end)
	fn()

	renderSteppedConnection = RunService.RenderStepped:Connect(function(dt)
		elapsed += dt
		if elapsed < 0.125 then
			return
		end
		elapsed = 0
		updateVisibility()
	end)
end

function LobbyArcadeHologram.Destroy()
	debounce = false
	options = {}
	disconnect(renderSteppedConnection) -- inferred equivalent call
	disconnect(childAddedConnection) -- inferred equivalent call
	disconnect(childRemovedConnection) -- inferred equivalent call
	disconnect(descendantAddedConnection) -- inferred equivalent call
	disconnect(descendantRemovingConnection) -- inferred equivalent call
	renderSteppedConnection = nil
	childAddedConnection = nil
	childRemovedConnection = nil
	descendantAddedConnection = nil
	descendantRemovingConnection = nil
	lastNormalizedChild = nil
	debounce2 = false
	unmountPresentation()
	elapsed = 0
end

return LobbyArcadeHologram