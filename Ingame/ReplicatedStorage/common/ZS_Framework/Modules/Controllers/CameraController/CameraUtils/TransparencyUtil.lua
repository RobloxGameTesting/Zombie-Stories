local Players = game:GetService("Players")
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local LocalPlayer = Players.LocalPlayer

local parent = script.Parent.Parent.Parent

local list = {}
local list2 = {}
local transparencies = {}
local dict = {}
local dict2 = {}
local connections = {}

local LocalPlayerController = require(parent:WaitForChild("LocalPlayerController"))
local OutfitMorph = require(ReplicatedStorage.common:WaitForChild("OutfitMorph"))

local TransparencyUtil = {}
TransparencyUtil.TransparencyModifier = 1
TransparencyUtil.MinTransparency = 0
TransparencyUtil.CustomList = {
	["Left Arm"] = 0,
	["Right Arm"] = 0,
	["Left Leg"] = 0,
	["Right Leg"] = 0,
	Torso = 0,

	HumanoidRootPart = 0,
}

local function disconnectCharacterConnections() -- 2 equivalent calls inferred from this helper
	for _, connection in connections do
		connection:Disconnect()
	end
	table.clear(connections)
end

function TransparencyUtil:Init()
	LocalPlayerController.CharacterChanged:Connect(function(instance)
		disconnectCharacterConnections() -- inferred equivalent call
		if instance then
			SetupCharacter(instance)
		end
	end)
	if LocalPlayerController.character then
		SetupCharacter(LocalPlayerController.character)
	end
end

function TransparencyUtil:Update()
	UpdateTransparency()
end

local function isTurkeyRigPart(state): boolean
	if not state then
		return false
	end

	local parent = state.Parent
	while parent and parent ~= LocalPlayer.Character do
		if parent:IsA("Model") and string.find(parent.Name, "_TurkeyRig") then
			return true
		end
		parent = parent.Parent
	end

	return false
end

local function isSpecialOutfitPart(state): boolean
	local character = state
	while character and character ~= LocalPlayer.Character do
		if character.Name ~= "HeadMesh" and CollectionService:HasTag(character, OutfitMorph.SpecialMeshTag) then
			return true
		end
		character = character.Parent
	end
	return false
end

local function getWeldedArmName(instance)
	local accessoryWeld = instance:FindFirstChild("AccessoryWeld")
	if not accessoryWeld or not accessoryWeld:IsA("JointInstance") then
		return nil
	end
	local part = if accessoryWeld.Part0 == instance then accessoryWeld.Part1 else accessoryWeld.Part0
	if part and part.Parent == LocalPlayer.Character and (part.Name == "Left Arm" or part.Name == "Right Arm") then
		return part.Name
	end
	return nil
end

local function applyPartTransparency(state)
	state.CastShadow = false

	local weldedArmName = getWeldedArmName(state)
	local transparencyModifier
	if state.Name == "Torso" and isTurkeyRigPart(state) then
		transparencyModifier = TransparencyUtil.TransparencyModifier
	elseif weldedArmName then
		transparencyModifier = TransparencyUtil.CustomList[weldedArmName] or TransparencyUtil.TransparencyModifier
	elseif isSpecialOutfitPart(state) then
		transparencyModifier = 0
	else
		transparencyModifier = TransparencyUtil.CustomList[state.Name] or TransparencyUtil.TransparencyModifier
	end

	state.LocalTransparencyModifier = math.max(transparencyModifier, TransparencyUtil.MinTransparency)
end

local function applyDecalTransparency(state, transparency: number) -- 2 equivalent calls inferred from this helper
	state.LocalTransparencyModifier = TransparencyUtil.MinTransparency
	if TransparencyUtil.TransparencyModifier == 1 then
		state.Transparency = 1
	else
		state.Transparency = transparency
	end
end

function UpdateTransparency()
	local index = 1
	for i = 1, #list do
		local state = list[i]
		if state.Parent then
			list[index] = state
			dict[state] = index
			index += 1
			applyPartTransparency(state)
		else
			dict[state] = nil
		end
	end
	for i = index, #list do
		list[i] = nil
	end

	local index2 = 1
	for i = 1, #list2 do
		local state = list2[i]
		if state.Parent then
			list2[index2] = state
			dict2[state] = index2
			index2 += 1
			applyDecalTransparency(state, transparencies[state]) -- inferred equivalent call
		else
			dict2[state] = nil
			transparencies[state] = nil
		end
	end
	for i = index2, #list2 do
		list2[i] = nil
	end
end

function SetupCharacter(instance)
	disconnectCharacterConnections() -- inferred equivalent call
	table.clear(list)
	table.clear(list2)
	table.clear(transparencies)
	table.clear(dict)
	table.clear(dict2)

	for _, v in instance:QueryDescendants("BasePart") do
		table.insert(list, v)
		dict[v] = #list
	end
	for _, v in instance:QueryDescendants("Decal, Texture") do
		table.insert(list2, v)
		dict2[v] = #list2
		transparencies[v] = v.Transparency
	end

	table.insert(connections, instance.DescendantAdded:Connect(function(descendant)
		if descendant:IsA("BasePart") then
			if not dict[descendant] then
				table.insert(list, descendant)
				dict[descendant] = #list
			end
			applyPartTransparency(descendant)
		elseif descendant:IsA("Decal") or descendant:IsA("Texture") then
			if not dict2[descendant] then
				table.insert(list2, descendant)
				dict2[descendant] = #list2
				transparencies[descendant] = descendant.Transparency
			end
			applyDecalTransparency(descendant, transparencies[descendant]) -- inferred equivalent call
		elseif descendant.Name == "AccessoryWeld" then
			local parent = descendant.Parent
			if parent and dict[parent] then
				applyPartTransparency(parent)
			end
		end
	end))
	table.insert(connections, instance.DescendantRemoving:Connect(function(descendant)
		if descendant:IsA("BasePart") then
			local entry = dict[descendant]
			if entry then
				local item = list[#list]
				list[entry] = item
				list[#list] = nil
				dict[descendant] = nil
				if item ~= descendant then
					dict[item] = entry
				end
			end
		elseif descendant:IsA("Decal") or descendant:IsA("Texture") then
			local entry = dict2[descendant]
			if entry then
				local item = list2[#list2]
				list2[entry] = item
				list2[#list2] = nil
				dict2[descendant] = nil
				transparencies[descendant] = nil
				if item ~= descendant then
					dict2[item] = entry
				end
			end
		end
	end))
	UpdateTransparency()
end

return TransparencyUtil