local common = game:GetService("ReplicatedStorage").common
local SaintNickBody = require(game:GetService("ReplicatedStorage").place.SaintNickBody)
local WepConfig = require(common.WepConfig)
local Package = script.Parent.Parent
local ItemFraming = require(Package.ItemFraming)
local CharmPreview = require(Package.CharmPreview)
local setupItemPreview = require(Package.setupItemPreview)
local PrizeModel = {}

local byKind = { Weapon = 4.4, Outfit = 3.6, Charm = 2.3, Gift = 1.8, Cash = 2.2 }

local function gift(color)
	local model = Instance.new("Model")
	local function box(size, position, color) -- 6 equivalent calls inferred from this helper
		local part = Instance.new("Part")
		part.Size = size
		part.Position = position
		part.Color = color
		part.Material = Enum.Material.SmoothPlastic
		part.TopSurface, part.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
		part.Parent = model
	end
	local color2 = Color3.fromRGB(176, 28, 40)
	box(Vector3.new(2, 1.5, 2), Vector3.zero, color2) -- inferred equivalent call
	box(Vector3.new(2.2, 0.4, 2.2), Vector3.new(0, 0.95, 0), color2:Lerp(Color3.new(1, 1, 1), 0.12)) -- inferred equivalent call
	box(Vector3.new(0.4, 1.95, 2.26), Vector3.new(0, 0.22, 0), color) -- inferred equivalent call
	box(Vector3.new(2.26, 1.95, 0.4), Vector3.new(0, 0.22, 0), color) -- inferred equivalent call
	box(Vector3.new(0.9, 0.35, 0.35), Vector3.new(0.35, 1.3, 0), color) -- inferred equivalent call
	box(Vector3.new(0.9, 0.35, 0.35), Vector3.new(-0.35, 1.3, 0), color) -- inferred equivalent call
	return model
end

local list = {
	{ Vector3.zero },
	{ Vector3.zero, Vector3.new(0.12, 0.42, 0.05) },
	{ Vector3.new(0, 0, -0.5), Vector3.new(0, 0, 0.5), Vector3.new(0.08, 0.42, 0) },
	{
		Vector3.new(0, 0, -1),
		Vector3.zero,
		Vector3.zAxis,
		Vector3.new(0.08, 0.42, -0.5),
		Vector3.new(-0.06, 0.42, 0.5),
		Vector3.new(0.04, 0.84, 0),
	},
}
local function cash(zBucks)
	local model = Instance.new("Model")
	local function box(size, position, color) -- 3 equivalent calls inferred from this helper
		local part = Instance.new("Part")
		part.Size = size
		part.Position = position
		part.Color = color
		part.Material = Enum.Material.SmoothPlastic
		part.TopSurface, part.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
		part.Parent = model
	end
	for _, position in list[if zBucks >= 500 then 4 elseif zBucks >= 100 then 3 elseif zBucks >= 50 then 2 else 1] do
		box(Vector3.new(2.1, 0.4, 0.94), position, Color3.fromRGB(88, 150, 84)) -- inferred equivalent call
		box(Vector3.new(1.7, 0.42, 0.6), position, Color3.fromRGB(126, 184, 112)) -- inferred equivalent call
		box(Vector3.new(0.42, 0.44, 0.98), position, Color3.fromRGB(238, 232, 210)) -- inferred equivalent call
	end
	return model
end

local function load(data)
	if data.ZBucks then
		if data.ZBucks > 0 then
			return cash(data.ZBucks), "Cash"
		end
		return gift(data.Color), "Gift"
	elseif data.CharmModel then
		local instance = CharmPreview.Model(data.CharmModel)
		return instance and instance:Clone(), "Charm"
	elseif data.Outfit then
		local outfit = common.SharedResources.Outfits:FindFirstChild(data.Item.Name)
		local outfitClone = outfit and outfit:Clone()
		if outfitClone and outfitClone.Name == "Saint Nick Commando" then
			SaintNickBody.ShowHead(outfitClone)
		end
		return outfitClone, "Outfit"
	end
	local success, instance = WepConfig:StreamViewmodel(data.Item.Name):await()
	if not success or not instance then
		return nil, "Weapon"
	end
	local clone = instance:Clone()
	setupItemPreview.cleanVModel(clone)
	return clone, "Weapon"
end

function PrizeModel.Build(p)
	local success, v, kind = pcall(load, p)
	if not success or not v then
		v = gift(p.Color)
		kind = "Gift"
	end
	local model = v
	if not model:IsA("Model") then
		model = Instance.new("Model")
		v.Parent = model
	end
	for _, descendant in model:GetDescendants() do
		if descendant:IsA("BasePart") then
			descendant.Anchored = true
			descendant.CanCollide, descendant.CanTouch, descendant.CanQuery = false, false, false
			descendant.CastShadow = false
		elseif descendant:IsA("Humanoid") then
			descendant.EvaluateStateMachine = false
			descendant.RequiresNeck, descendant.BreakJointsOnDeath = false, false
			descendant.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
			descendant.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
		elseif descendant:IsA("LuaSourceContainer") or descendant:IsA("Sound") then
			descendant:Destroy()
		end
	end
	local framingParts = ItemFraming.getFramingParts(model)
	local v2, v3
	for _, framingPart in framingParts do
		local halfSize = framingPart.Size / 2
		local rightVector = framingPart.CFrame.RightVector
		local upVector = framingPart.CFrame.UpVector
		local lookVector = framingPart.CFrame.LookVector
		local vector3 = Vector3.new(
			math.abs(rightVector.X) * halfSize.X
				+ math.abs(upVector.X) * halfSize.Y
				+ math.abs(lookVector.X) * halfSize.Z,
			math.abs(rightVector.Y) * halfSize.X
				+ math.abs(upVector.Y) * halfSize.Y
				+ math.abs(lookVector.Y) * halfSize.Z,
			math.abs(rightVector.Z) * halfSize.X
				+ math.abs(upVector.Z) * halfSize.Y
				+ math.abs(lookVector.Z) * halfSize.Z
		)

		v2 = if v2 then v2:Min(framingPart.Position - vector3) else framingPart.Position - vector3
		v3 = if v3 then v3:Max(framingPart.Position + vector3) else framingPart.Position + vector3
	end
	v2 = v2 or Vector3.zero
	v3 = v3 or Vector3.one
	model.PrimaryPart = nil
	model.WorldPivot = CFrame.new((v2 + v3) / 2)
	local vector = v3 - v2
	local scale = byKind[kind] / math.max(vector.X, vector.Y, vector.Z, 0.05)
	local cframe = CFrame.identity
	if kind == "Cash" or kind == "Gift" then
		cframe = CFrame.Angles(math.rad(-16), 0, 0) * CFrame.Angles(0, math.rad(28), 0)
	elseif kind == "Weapon" and vector.Z > vector.X or kind == "Charm" and vector.Z > vector.X * 1.5 then
		cframe = CFrame.Angles(0, math.rad(90), 0)
	end
	return {
		Model = model,
		Kind = kind,
		Scale = scale,
		Top = vector.Y * scale / 2,
		Turn = cframe,
	}
end

return PrizeModel