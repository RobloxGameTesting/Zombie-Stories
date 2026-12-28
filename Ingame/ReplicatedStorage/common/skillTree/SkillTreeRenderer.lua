local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Packages = ReplicatedStorage.Packages
local Fusion = require(Packages.Fusion)

local assets = require(ReplicatedStorage.common.Assets.assets)
local SkillConfig = require(ReplicatedStorage.common.skillTree.config.SkillConfig)
local layout = SkillConfig.layout
local SkillSquareGui = require(ReplicatedStorage.common.skillTree.ui.SkillSquareGui.SkillSquareGui)
local BoundingBoxOverlay = require(ReplicatedStorage.common.skillTree.ui.BoundingBoxOverlay.BoundingBoxOverlay)
local SkillTreeCamera = require("./SkillTreeCamera")

local treeOrigin = SkillTreeCamera.getTreeOrigin()

local vector2 = Vector2.new(4, 1)

local function getSkillIcon(name: string)
	local skillTree = assets.Images and assets.Images.SkillTree
	if not skillTree then
		return nil
	end

	local text = name:lower()

	for k, v in skillTree do
		if type(v) == "string" and k:lower() == text then
			return v
		elseif type(v) == "table" then
			for k2, v2 in v do
				if k2:lower() == text then
					return v2
				end
			end
		end
	end

	return nil
end

local SkillTreeRenderer = {}
SkillTreeRenderer.__index = SkillTreeRenderer

function SkillTreeRenderer.new()
	local self = setmetatable({}, SkillTreeRenderer)

	self.scope = Fusion.scoped(Fusion)
	self.squares = {}
	self.skillStates = {}
	self.tierStates = {}
	self.branchStates = {}
	self.skillBoundingBoxes = {}
	self.tierBoundingBoxes = {}
	self.branchBoundingBoxes = {}
	self.connectionLines = {}
	self.skillConnectionLines = {}
	self.branchConnectionLines = {}
	self.tierConnectionLines = {}
	self.container = Instance.new("Model")
	self.container.Name = "SkillTreeSquares"
	self.guiContainer = nil
	self.onSkillClicked = nil

	return self
end

function SkillTreeRenderer.gridToWorld(row: number, column: number)
	local x = -row * 65
	return treeOrigin + Vector3.new(x, 0, column * 65)
end

function SkillTreeRenderer:createSkillBoundingBox(key: string, vector: Vector3)
	local part = Instance.new("Part")
	part.Name = key .. "_BoundingBox"
	part.Size = Vector3.new(50, 1, 50)
	part.Position = vector + Vector3.new(0, 6, 0)
	part.Anchored = true
	part.CanCollide = false
	part.Transparency = 1
	part.CastShadow = false

	local lockOverlay = Instance.new("SurfaceGui")
	lockOverlay.Name = "LockOverlay"
	lockOverlay.Face = Enum.NormalId.Top
	lockOverlay.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	lockOverlay.Parent = part

	self.skillBoundingBoxes[key] = part
	return part
end

function SkillTreeRenderer:createTierBoundingBox(kind: string, size: number, tier): Instance?
	if #tier == 0 then
		return nil
	end

	local minX, v = math.huge, -math.huge
	local minZ, v2 = math.huge, -math.huge

	for _, item in tier do
		local position = layout.getPosition(item)
		if position then
			local gridToWorld = SkillTreeRenderer.gridToWorld(position.row, position.column)
			minX = math.min(minX, gridToWorld.X - 25)
			v = math.max(v, gridToWorld.X + 25)
			minZ = math.min(minZ, gridToWorld.Z - 25)
			v2 = math.max(v2, gridToWorld.Z + 25)
		end
	end

	minX -= 1
	v += 1
	minZ -= 1
	v2 += 1

	local x = (minX + v) / 2
	local z = (minZ + v2) / 2

	local isCore = kind == "Core"
	local y = isCore and treeOrigin.Y - 8 or treeOrigin.Y - 5

	local part = Instance.new("Part")
	part.Name = `{kind}_Tier{size}_BoundingBox`
	part.Size = Vector3.new(v - minX, 1, v2 - minZ)
	part.Position = Vector3.new(x, y, z)
	part.Anchored = true
	part.CanCollide = false
	part.Transparency = 1
	part.CastShadow = false
	part.CFrame *= CFrame.Angles(0, math.pi, 0)

	local text = `{kind}_Tier{size}`

	local text2 = ""
	if size >= 2 then
		local tierRequiredCount = SkillConfig.getTierRequiredCount(kind, size - 1)
		text2 = `Upgrade {tierRequiredCount} Tier {size - 1} skill{tierRequiredCount > 1 and "s" or ""}`
	end

	local alwaysOnTop = if isCore then nil else self.scope:Value(true)

	local tierState = {
		locked = self.scope:Value(true),
		requiresText = self.scope:Value(text2),
		alwaysOnTop = alwaysOnTop,
	}
	self.tierStates[text] = tierState

	local boundingBoxOverlay = BoundingBoxOverlay({
		scope = self.scope,
		Locked = tierState.locked,
		CornerRadius = 128,
		StrokeThickness = 50,
		RequiresText = tierState.requiresText,
		ShowLockIcon = not isCore,
		AlwaysOnTop = not isCore and alwaysOnTop,
		Adornee = part,
	})
	boundingBoxOverlay.Parent = self.guiContainer

	self.tierBoundingBoxes[text] = part
	return part
end

function SkillTreeRenderer:createAllTierBoundingBoxes()
	for k, combatTier in layout.combatTiers do
		local tierBoundingBox = self:createTierBoundingBox("Combat", k, combatTier)
		if tierBoundingBox then
			tierBoundingBox.Parent = self.container
		end
	end

	for k, survivalTier in layout.survivalTiers do
		local tierBoundingBox = self:createTierBoundingBox("Survival", k, survivalTier)
		if tierBoundingBox then
			tierBoundingBox.Parent = self.container
		end
	end

	local tierBoundingBox = self:createTierBoundingBox("Core", 0, layout.coreTiers[1])
	if tierBoundingBox then
		tierBoundingBox.Parent = self.container
	end
end

function SkillTreeRenderer:createBranchBoundingBox(kind: string, tiers): Instance?
	local list = {}
	for _, tier in tiers do
		for _, v in tier do
			table.insert(list, v)
		end
	end

	if #list == 0 then
		return nil
	end

	local minX, v = math.huge, -math.huge
	local minZ, v2 = math.huge, -math.huge

	for _, item in list do
		local position = layout.getPosition(item)
		if position then
			local gridToWorld = SkillTreeRenderer.gridToWorld(position.row, position.column)
			minX = math.min(minX, gridToWorld.X - 25)
			v = math.max(v, gridToWorld.X + 25)
			minZ = math.min(minZ, gridToWorld.Z - 25)
			v2 = math.max(v2, gridToWorld.Z + 25)
		end
	end

	minX -= 6
	v += 6
	minZ -= 6
	v2 += 6

	local x = (minX + v) / 2
	local z = (minZ + v2) / 2

	local part = Instance.new("Part")
	part.Name = `{kind}_BoundingBox`
	part.Size = Vector3.new(v - minX, 1, v2 - minZ)
	part.Position = Vector3.new(x, treeOrigin.Y - 8, z)
	part.Anchored = true
	part.CanCollide = false
	part.Transparency = 1
	part.CastShadow = false
	part.CFrame *= CFrame.Angles(0, math.pi, 0)

	local branchState = { locked = self.scope:Value(true) }
	self.branchStates[kind] = branchState

	local requiresText = ""
	local coreTier = layout.coreTiers[1]
	if kind == "Combat" then
		local skill = SkillConfig.getSkill(coreTier[3])
		local name = skill and skill.name or "Core 3"
		requiresText = `Unlock {name} to access the Combat tree`
	elseif kind == "Survival" then
		local skill = SkillConfig.getSkill(coreTier[2])
		local name = skill and skill.name or "Core 2"
		requiresText = `Unlock {name} to access the Survival tree`
	end

	local boundingBoxOverlay = BoundingBoxOverlay({
		scope = self.scope,
		Locked = branchState.locked,
		CornerRadius = 255,
		StrokeThickness = 100,
		RequiresText = requiresText,
		ZOffset = 25,
		TextMaxSize = Vector2.new(5000, 1000),
		Adornee = part,
	})
	boundingBoxOverlay.Parent = self.guiContainer

	self.branchBoundingBoxes[kind] = part
	return part
end

function SkillTreeRenderer:createAllBranchBoundingBoxes()
	local branchBoundingBox = self:createBranchBoundingBox("Combat", layout.combatTiers)
	if branchBoundingBox then
		branchBoundingBox.Parent = self.container
	end

	local branchBoundingBox2 = self:createBranchBoundingBox("Survival", layout.survivalTiers)
	if branchBoundingBox2 then
		branchBoundingBox2.Parent = self.container
	end
end

function SkillTreeRenderer:createLine(parent, vector: Vector3, parent2, vector_2: Vector3, black: Color3?)
	local lineStart = Instance.new("Attachment")
	lineStart.Name = "LineStart"
	lineStart.Parent = parent

	local lineEnd = Instance.new("Attachment")
	lineEnd.Name = "LineEnd"
	lineEnd.Parent = parent2

	lineStart.WorldPosition = Vector3.new(vector.X, parent.Position.Y, vector.Z)
	lineEnd.WorldPosition = Vector3.new(vector_2.X, parent2.Position.Y, vector_2.Z)

	local connectionLine = Instance.new("RopeConstraint")
	connectionLine.Name = "ConnectionLine"
	connectionLine.Attachment0 = lineStart
	connectionLine.Attachment1 = lineEnd
	connectionLine.Visible = true
	connectionLine.Thickness = vector2.X
	connectionLine.Color = BrickColor.new(black or Color3.fromRGB(100, 100, 100))
	connectionLine.Parent = parent

	table.insert(self.connectionLines, connectionLine)
	return connectionLine
end

function SkillTreeRenderer:getTierCenter(p: string, p2: number)
	local text = `{p}_Tier{p2}`
	local tierBoundingBox = self.tierBoundingBoxes[text]
	if tierBoundingBox then
		return tierBoundingBox.Position
	end
	return nil
end

function SkillTreeRenderer:getTierEdge(p: string, p2: number, kind: string)
	local text = `{p}_Tier{p2}`
	local tierBoundingBox = self.tierBoundingBoxes[text]
	if not tierBoundingBox then
		return nil
	end

	local position = tierBoundingBox.Position
	local size = tierBoundingBox.Size

	if kind == "left" then
		return position + Vector3.new(0, 0, -size.Z / 2)
	elseif kind == "right" then
		return position + Vector3.new(0, 0, size.Z / 2)
	elseif kind == "top" then
		return position + Vector3.new(size.X / 2, 0, 0)
	elseif kind == "bottom" then
		return position + Vector3.new(-size.X / 2, 0, 0)
	end

	return position
end

function SkillTreeRenderer:getBranchEdge(key: string, kind: string)
	local branchBoundingBox = self.branchBoundingBoxes[key]
	if not branchBoundingBox then
		return nil
	end

	local position = branchBoundingBox.Position
	local size = branchBoundingBox.Size

	if kind == "left" then
		return position + Vector3.new(0, 0, -size.Z / 2)
	elseif kind == "right" then
		return position + Vector3.new(0, 0, size.Z / 2)
	elseif kind == "top" then
		return position + Vector3.new(size.X / 2, 0, 0)
	elseif kind == "bottom" then
		return position + Vector3.new(-size.X / 2, 0, 0)
	end

	return position
end

function SkillTreeRenderer:createAllConnectionLines()
	local y = treeOrigin.Y + -4

	local black = Color3.fromRGB(0, 0, 0)
	local black2 = Color3.fromRGB(0, 0, 0)

	local coreTier = layout.coreTiers[1]
	local position = layout.getPosition(coreTier[2])
	local position2 = layout.getPosition(coreTier[3])

	local tierBoundingBox = self:getTierBoundingBox("Core", 0)
	local branchBoundingBox = self:getBranchBoundingBox("Combat")
	local branchBoundingBox2 = self:getBranchBoundingBox("Survival")

	local tierEdge = self:getTierEdge("Core", 0, "left")
	local branchEdge = self:getBranchEdge("Survival", "right")
	if tierEdge and branchEdge and position and tierBoundingBox and branchBoundingBox2 then
		local gridToWorld = SkillTreeRenderer.gridToWorld(position.row, position.column)

		local vector3 = Vector3.new(gridToWorld.X, y, tierEdge.Z)
		local vector3_2 = Vector3.new(branchEdge.X, y, branchEdge.Z)
		local line = self:createLine(tierBoundingBox, vector3, branchBoundingBox2, vector3_2, black2)
		self.branchConnectionLines.Survival = line
	end

	local tierEdge2 = self:getTierEdge("Core", 0, "right")
	local branchEdge2 = self:getBranchEdge("Combat", "left")
	if tierEdge2 and branchEdge2 and position2 and tierBoundingBox and branchBoundingBox then
		local gridToWorld = SkillTreeRenderer.gridToWorld(position2.row, position2.column)

		local vector3 = Vector3.new(gridToWorld.X, y, tierEdge2.Z)
		local vector3_2 = Vector3.new(branchEdge2.X, y, branchEdge2.Z)
		local line = self:createLine(tierBoundingBox, vector3, branchBoundingBox, vector3_2, black)
		self.branchConnectionLines.Combat = line
	end

	for i = 1, #layout.survivalTiers - 1 do
		local tierBoundingBox2 = self:getTierBoundingBox("Survival", i)
		local tierBoundingBox3 = self:getTierBoundingBox("Survival", i + 1)
		local tierEdge3 = self:getTierEdge("Survival", i, "left")
		local tierEdge4 = self:getTierEdge("Survival", i + 1, "right")

		if tierEdge3 and tierEdge4 and tierBoundingBox2 and tierBoundingBox3 then
			local vector3 = Vector3.new(tierEdge3.X, y, tierEdge3.Z)
			local vector3_2 = Vector3.new(tierEdge4.X, y, tierEdge4.Z)
			local line = self:createLine(tierBoundingBox2, vector3, tierBoundingBox3, vector3_2, black2)

			self.tierConnectionLines[`Survival_Tier{i}_to_Tier{i + 1}`] = line
		end
	end

	for i = 1, #layout.combatTiers - 1 do
		local tierBoundingBox2 = self:getTierBoundingBox("Combat", i)
		local tierBoundingBox3 = self:getTierBoundingBox("Combat", i + 1)
		local tierEdge3 = self:getTierEdge("Combat", i, "right")
		local tierEdge4 = self:getTierEdge("Combat", i + 1, "left")

		if tierEdge3 and tierEdge4 and tierBoundingBox2 and tierBoundingBox3 then
			local vector3 = Vector3.new(tierEdge3.X, y, tierEdge3.Z)
			local vector3_2 = Vector3.new(tierEdge4.X, y, tierEdge4.Z)
			local line = self:createLine(tierBoundingBox2, vector3, tierBoundingBox3, vector3_2, black)

			self.tierConnectionLines[`Combat_Tier{i}_to_Tier{i + 1}`] = line
		end
	end
end

function SkillTreeRenderer:createSkillConnectionLines()
	local black = Color3.fromRGB(0, 0, 0)

	local coreTier = layout.coreTiers[1]
	for i = 1, #coreTier - 1 do
		local key = coreTier[i]
		local key2 = coreTier[i + 1]

		local square = self.squares[key]
		local square2 = self.squares[key2]
		local top = square and square:FindFirstChild("Top")
		local squareTop = square2 and square2:FindFirstChild("Top")

		if not top or not squareTop then
			continue
		end
		local position = top.Position
		local size = top.Size
		local topPosition = squareTop.Position
		local topSize = squareTop.Size
		local vector3 = Vector3.new(position.X - size.X / 2, position.Y, position.Z)
		local vector3_2 = Vector3.new(topPosition.X + topSize.X / 2, topPosition.Y, topPosition.Z)
		local line = self:createLine(top, vector3, squareTop, vector3_2, black)

		self.skillConnectionLines[key] = line
	end
end

function SkillTreeRenderer:createSkillState(name: string)
	local skill = SkillConfig.getSkill(name)
	local skillName = skill and skill.name or name
	local maxRank = skill and skill.maxRank or 5
	local description = skill and skill.description or ""

	local tier = if skill and skill.branch == "Core" then 0 else skill and skill.tier or 0

	local flag = false
	if skill and skill.branch == "Core" and name == layout.coreTiers[1][1] then
		flag = true
	end

	local skillState = {
		currentRank = self.scope:Value(0),
		maxRank = maxRank,
		name = skillName,
		description = description,
		tier = tier,
		showDescription = self.scope:Value(false),
		isPurchasable = self.scope:Value(flag),
		isSelected = self.scope:Value(false),
		isHovered = self.scope:Value(false),
	}

	self.skillStates[name] = skillState
	return skillState
end

function SkillTreeRenderer:createSurfaceGui(adornee, name: string)
	local skillState = self.skillStates[name] or self:createSkillState(name)

	local skillSquareGui = SkillSquareGui({
		scope = self.scope,
		SkillName = skillState.name,
		CurrentRank = skillState.currentRank,
		MaxRank = skillState.maxRank,
		Description = skillState.description,
		Icon = getSkillIcon(name),
		ShowDescription = skillState.showDescription,
		IsPurchasable = skillState.isPurchasable,
		IsSelected = skillState.isSelected,
		IsHovered = skillState.isHovered,
		Tier = skillState.tier,
		Adornee = adornee,
		OnClick = function()
			if self.onSkillClicked then
				self.onSkillClicked(name)
			end
		end,
		OnHoverEnter = function()
			skillState.isHovered:set(true)
		end,
		OnHoverLeave = function()
			skillState.isHovered:set(false)
		end,
	})

	skillSquareGui.Parent = self.guiContainer
end

function SkillTreeRenderer:createSquare(name: string)
	local skillTree = ReplicatedStorage.common:FindFirstChild("skillTree")
	if not skillTree then
		warn("skillTree folder not found in ReplicatedStorage")
		return nil
	end

	local skillSquare = skillTree:FindFirstChild("skillSquare")
	if not skillSquare then
		warn("skillSquare template not found")
		return nil
	end

	local position = layout.getPosition(name)
	if not position then
		warn(`No position found for skill: {name}`)
		return nil
	end

	self:createSkillState(name)

	local skillSquareClone = skillSquare:Clone()
	skillSquareClone.Name = name

	local position2 = SkillTreeRenderer.gridToWorld(position.row, position.column)

	skillSquareClone:PivotTo(CFrame.new(position2))

	local top = skillSquareClone:FindFirstChild("Top")
	local bottom = skillSquareClone:FindFirstChild("Bottom")

	if top then
		top.CastShadow = false
		top.Material = Enum.Material.Metal
		top.Color = Color3.fromRGB(91, 93, 105)
		self:createSurfaceGui(top, name)
	end

	if bottom then
		bottom.CastShadow = false
		bottom.Material = Enum.Material.Metal
		bottom.Color = Color3.fromRGB(17, 17, 17)
	end

	return skillSquareClone
end

function SkillTreeRenderer:render(parent)
	self:clear()

	local localPlayer = Players.LocalPlayer
	if localPlayer then
		self.guiContainer = localPlayer:WaitForChild("PlayerGui")
	end

	self:createAllBranchBoundingBoxes()

	self:createAllTierBoundingBoxes()

	self:createAllConnectionLines()

	local allSkillIds = SkillConfig.getAllSkillIds()

	for _, allSkillId in allSkillIds do
		local square = self:createSquare(allSkillId)
		if square then
			square.Parent = self.container
			self.squares[allSkillId] = square
		end
	end

	self:createSkillConnectionLines()

	self.container.Parent = parent or workspace

	print(`Rendered {#allSkillIds} skill squares with bounding boxes`)
end

local dict = {}

local function animateLinePulse(p) -- 4 equivalent calls inferred from this helper
	local x = vector2.X
	local v = x * 3
	local elapsed = 0

	task.spawn(function()
		while elapsed < 0.3 do
			local dt = task.wait()
			elapsed += dt
			local progress = math.min(elapsed / 0.3, 1)

			local sin = math.sin(progress * math.pi)
			p.Thickness = x + (v - x) * sin
		end

		p.Thickness = x
	end)
end

function SkillTreeRenderer:clear()
	for _, square in self.squares do
		square:Destroy()
	end
	for _, tierBoundingBox in self.tierBoundingBoxes do
		tierBoundingBox:Destroy()
	end
	for _, branchBoundingBox in self.branchBoundingBoxes do
		branchBoundingBox:Destroy()
	end
	for _, connectionLine in self.connectionLines do
		connectionLine:Destroy()
	end

	self.guiContainer = nil
	self.squares = {}
	self.skillStates = {}
	self.tierStates = {}
	self.branchStates = {}
	self.skillBoundingBoxes = {}
	self.tierBoundingBoxes = {}
	self.branchBoundingBoxes = {}
	self.connectionLines = {}
	self.skillConnectionLines = {}
	self.branchConnectionLines = {}
	self.tierConnectionLines = {}
	table.clear(dict)
end

function SkillTreeRenderer:getSquare(key: string)
	return self.squares[key]
end

local function countTierUpgrades(kind: string, key: number) -- 2 equivalent calls inferred from this helper
	local tiers = if kind == "Combat" then layout.combatTiers else layout.survivalTiers
	local tier = tiers[key]
	if not tier then
		return 0
	end

	local sum = 0
	for _, key2 in tier do
		sum += dict[key2] or 0
	end
	return sum
end

local function updateSkillPurchasability(data, kind: string)
	local tiers = if kind == "Combat" then layout.combatTiers else layout.survivalTiers
	for i, tier in tiers do
		local v

		if i == 1 then
			local coreTier = layout.coreTiers[1]
			local key = if kind == "Survival" then coreTier[2] else coreTier[3]
			v = (dict[key] or 0) >= 1
		else
			v = SkillConfig.getTierRequiredCount(kind, i - 1) <= countTierUpgrades(kind, i - 1) -- inferred equivalent call
		end

		for _, key in tier do
			local skillState = data.skillStates[key]
			if skillState then
				skillState.isPurchasable:set(v)
			end
		end
	end
end

local function updateCorePurchasability(data)
	local coreTier = layout.coreTiers[1]
	for i, key in coreTier do
		local skillState = data.skillStates[key]
		if skillState then
			if i == 1 then
				skillState.isPurchasable:set(true)
			else
				local key2 = coreTier[i - 1]
				local v = dict[key2] or 0
				skillState.isPurchasable:set(v >= 1)
			end
		end
	end
end

local function updateTierStates(data, kind: string)
	local tiers = if kind == "Combat" then layout.combatTiers else layout.survivalTiers

	for i = 2, #tiers do
		local text = `{kind}_Tier{i}`
		local tierState = data.tierStates[text]
		if tierState then
			local locked = Fusion.peek(tierState.locked)

			local tierRequiredCount = SkillConfig.getTierRequiredCount(kind, i - 1)
			local countTierUpgrades2 = countTierUpgrades(kind, i - 1) -- inferred equivalent call
			local clamped = math.max(0, tierRequiredCount - countTierUpgrades2)

			local flag = clamped == 0
			local v = locked and flag

			if flag then
				tierState.locked:set(false)
				tierState.requiresText:set("")

				if tierState.alwaysOnTop then
					tierState.alwaysOnTop:set(false)
				end
			else
				tierState.locked:set(true)

				tierState.requiresText:set(
					`Upgrade {clamped} Tier {i - 1} skill{clamped > 1 and "s" or ""}`
				)

				if tierState.alwaysOnTop then
					tierState.alwaysOnTop:set(true)
				end
			end

			local text2 = `{kind}_Tier{i - 1}_to_Tier{i}`
			local tierConnectionLine = data.tierConnectionLines[text2]
			if tierConnectionLine then
				tierConnectionLine.Color = BrickColor.new(
					flag and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(0, 0, 0)
				)

				if v then
					animateLinePulse(tierConnectionLine) -- inferred equivalent call
				end
			end
		end
	end
end

function SkillTreeRenderer:setSkillRank(key: string, p: number)
	local flag = (dict[key] or 0) < 1 and p >= 1

	dict[key] = p

	local skillState = self.skillStates[key]
	if skillState then
		skillState.currentRank:set(p)
	end

	local skillConnectionLine = self.skillConnectionLines[key]
	if skillConnectionLine then
		if p >= 1 then
			skillConnectionLine.Color = BrickColor.new(Color3.fromRGB(255, 255, 255))

			if flag then
				animateLinePulse(skillConnectionLine) -- inferred equivalent call
			end
		else
			skillConnectionLine.Color = BrickColor.new(Color3.fromRGB(0, 0, 0))
		end
	end

	local coreTier = layout.coreTiers[1]
	if key == coreTier[2] then
		local flag2 = p >= 1
		local survival = self.branchStates.Survival
		if survival then
			survival.locked:set(not flag2)
		end
		local survival_Tier1 = self.tierStates.Survival_Tier1
		if survival_Tier1 then
			survival_Tier1.locked:set(not flag2)
			if survival_Tier1.alwaysOnTop then
				survival_Tier1.alwaysOnTop:set(not flag2)
			end
		end

		local survival2 = self.branchConnectionLines.Survival
		if survival2 then
			survival2.Color = BrickColor.new(flag2 and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(0, 0, 0))

			if flag and flag2 then
				animateLinePulse(survival2) -- inferred equivalent call
			end
		end
	elseif key == coreTier[3] then
		local flag2 = p >= 1
		local combat = self.branchStates.Combat
		if combat then
			combat.locked:set(not flag2)
		end
		local combat_Tier1 = self.tierStates.Combat_Tier1
		if combat_Tier1 then
			combat_Tier1.locked:set(not flag2)
			if combat_Tier1.alwaysOnTop then
				combat_Tier1.alwaysOnTop:set(not flag2)
			end
		end

		local combat2 = self.branchConnectionLines.Combat
		if combat2 then
			combat2.Color = BrickColor.new(flag2 and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(0, 0, 0))

			if flag and flag2 then
				animateLinePulse(combat2) -- inferred equivalent call
			end
		end
	end

	local skill = SkillConfig.getSkill(key)
	if skill then
		if skill.branch == "Combat" then
			updateTierStates(self, "Combat")
			updateSkillPurchasability(self, "Combat")
		elseif skill.branch == "Survival" then
			updateTierStates(self, "Survival")
			updateSkillPurchasability(self, "Survival")
		elseif skill.branch == "Core" then
			updateCorePurchasability(self)
			updateSkillPurchasability(self, "Combat")
			updateSkillPurchasability(self, "Survival")
		end
	end
end

function SkillTreeRenderer:setSkillShowDescription(key: string, flag: boolean)
	local skillState = self.skillStates[key]
	if skillState then
		skillState.showDescription:set(flag)
	end
end

function SkillTreeRenderer:setSkillSelected(key: string, selected: boolean)
	local skillState = self.skillStates[key]
	if skillState then
		skillState.isSelected:set(selected)
	end
end

function SkillTreeRenderer:getSkillState(key: string)
	return self.skillStates[key]
end

function SkillTreeRenderer:getSkillBoundingBox(key: string)
	return self.skillBoundingBoxes[key]
end

function SkillTreeRenderer:getTierBoundingBox(p: string, p2: number)
	local text = `{p}_Tier{p2}`
	return self.tierBoundingBoxes[text]
end

function SkillTreeRenderer:getBranchBoundingBox(key: string)
	return self.branchBoundingBoxes[key]
end

function SkillTreeRenderer:setTierLocked(p: string, p2: number, locked: boolean)
	local text = `{p}_Tier{p2}`
	local tierState = self.tierStates[text]
	if tierState then
		tierState.locked:set(locked)
	end
end

function SkillTreeRenderer:setBranchLocked(key: string, locked: boolean)
	local branchState = self.branchStates[key]
	if branchState then
		branchState.locked:set(locked)
	end
end

function SkillTreeRenderer:getTierState(p: string, p2: number)
	local text = `{p}_Tier{p2}`
	return self.tierStates[text]
end

function SkillTreeRenderer:setSkillTierAlwaysOnTop(p: string, flag: boolean)
	local skill = SkillConfig.getSkill(p)
	if not skill then
		return
	end

	if skill.branch == "Core" then
		return
	end

	local text = `{skill.branch}_Tier{skill.tier}`
	local tierState = self.tierStates[text]
	if tierState and tierState.alwaysOnTop then
		if flag and not Fusion.peek(tierState.locked) then
			return
		end
		tierState.alwaysOnTop:set(flag)
	end
end

function SkillTreeRenderer:clearHoverStates()
	for _, skillState in self.skillStates do
		skillState.isHovered:set(false)
	end
	for _, tierState in self.tierStates do
		if tierState.alwaysOnTop then
			tierState.alwaysOnTop:set(Fusion.peek(tierState.locked))
		end
	end
end

function SkillTreeRenderer:getBranchState(key: string)
	return self.branchStates[key]
end

function SkillTreeRenderer:destroy()
	self:clear()
	self.scope:doCleanup()
	self.container:Destroy()
end

return SkillTreeRenderer