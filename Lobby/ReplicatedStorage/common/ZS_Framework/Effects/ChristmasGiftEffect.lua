local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Debris = game:GetService("Debris")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")

local zap = require("@game/ReplicatedStorage/common/zap")
local Bin = require(ReplicatedStorage.Packages.Bin)

local ChristmasGiftEffect = {}

local dict = {}

local soundIds = {
	"rbxassetid://9117204119",
	"rbxassetid://6337264445",
}

local colors = {
	{
		[1] = Color3.fromRGB(255, 0, 0),
		[2] = Color3.fromRGB(0, 255, 0),
		[3] = Color3.fromRGB(0, 0, 255),
	},
	{
		[1] = Color3.fromRGB(143, 95, 255),
		[2] = Color3.fromRGB(159, 85, 255),
		[3] = Color3.fromRGB(130, 245, 245),
	},
	{
		[1] = Color3.fromRGB(25, 0, 255),
		[2] = Color3.fromRGB(47, 102, 255),
		[3] = Color3.fromRGB(0, 17, 255),
	},
	{
		[1] = Color3.fromRGB(255, 0, 0),
		[2] = Color3.fromRGB(209, 52, 52),
		[3] = Color3.fromRGB(224, 69, 69),
	},
	{
		[1] = Color3.fromRGB(230, 227, 77),
		[2] = Color3.fromRGB(255, 255, 0),
		[3] = Color3.fromRGB(206, 236, 69),
	},
	{
		[1] = Color3.fromRGB(219, 73, 122),
		[2] = Color3.fromRGB(230, 58, 109),
		[3] = Color3.fromRGB(219, 76, 136),
	},
}

local function clientCollectedEffect(_: CFrame) -- 1 equivalent call inferred from this helper
	local sound = Instance.new("Sound")
	sound.SoundId = "rbxassetid://9117204119"
	sound.Volume = 1
	sound.Parent = workspace
	sound.PlayOnRemove = true
	sound:Destroy()
end

local function collectedEffect(player, cframe: CFrame)
	if player == Players.LocalPlayer then
		local sound = Instance.new("Sound")
		sound.SoundId = "rbxassetid://6337264445"
		sound.Volume = 2
		sound.Parent = workspace
		sound.PlayOnRemove = true
		sound:Destroy()
	end

	local clone = ReplicatedStorage.common.SharedResources.Assets.ChristmasGiftOpenSparkle:Clone()
	clone.CFrame = cframe
	clone.Parent = workspace

	clone.Attachment.ParticleEmitter:Emit(1)
	Debris:AddItem(clone, 5)
end

local function giftAdded(instance)
	local bin, v = Bin()

	dict[instance] = v

	local position = instance.CFrame.Position
	local seed = math.floor(position.X) + math.floor(position.Y) + math.floor(position.Z)
	local random = Random.new(seed)

	local color = colors[random:NextInteger(1, #colors)]
	local color2 = color[random:NextInteger(1, #color)]
	local color3 = color[random:NextInteger(1, #color)]
	local color4 = color[random:NextInteger(1, #color)]
	local color5 = color[random:NextInteger(1, #color)]

	local instance2 = bin(ReplicatedStorage.common.SharedResources.Assets.ChristmasGift:Clone())
	local result = bin(ReplicatedStorage.common.SharedResources.Assets.ChristmasGiftOpenSparkle:Clone())
	result.CFrame = instance.CFrame
	result.Parent = instance2.PrimaryPart

	local scale = 0.01

	instance2.PrimaryPart = instance2.Base
	instance2:ScaleTo(scale)
	instance2:SetPrimaryPartCFrame(instance.CFrame)

	for _, soundId in soundIds do
		local sound = bin(Instance.new("Sound"))
		sound.SoundId = soundId
		sound.Parent = instance2
	end

	for _, v2 in instance2:QueryDescendants("BasePart") do
		if v2.Name == "Ribbon" then
			v2.Color = color2
		elseif v2.Name == "Bow" then
			v2.Color = color4
		elseif v2.Name == "Base" then
			v2.Color = color3
		else
			v2.Color = color5
		end
	end

	instance2.Parent = workspace

	bin(RunService.Heartbeat:Connect(function(dt: number)
		local cframe = instance2.PrimaryPart.CFrame
		local cframe2 = CFrame.Angles(0, math.rad(dt * 60), 0)
		instance2:SetPrimaryPartCFrame(cframe * cframe2)

		if scale < 1 then
			scale = math.clamp(scale + dt * 1.5, 0, 1)
			instance2:ScaleTo(scale)
		end
	end))

	local touched = false

	bin(instance.Touched:Connect(function(otherPart)
		local parent = otherPart.Parent
		if not parent then
			return
		end

		if not parent:FindFirstChild("Humanoid") then
			return
		end

		local player = Players:GetPlayerFromCharacter(parent)
		if not player then
			return
		end

		if player ~= Players.LocalPlayer then
			return
		end

		if touched then
			return
		end

		touched = true

		local _cframe = instance.CFrame
		clientCollectedEffect() -- inferred equivalent call
		for _, v in instance2:QueryDescendants("BasePart") do
			v.Transparency = 1
		end
	end))
end

local function giftRemoved(instance)
	if dict[instance] then
		dict[instance]()
		dict[instance] = nil
	end
end

for _, christmasGift in CollectionService:GetTagged("ChristmasGift") do
	giftAdded(christmasGift)
end

CollectionService:GetInstanceAddedSignal("ChristmasGift"):Connect(giftAdded)
CollectionService:GetInstanceRemovedSignal("ChristmasGift"):Connect(giftRemoved)

zap.ChristmasGiftCollected.On(function(player)
	if not player.Player:IsA("Player") then
		return
	end

	collectedEffect(player.Player, player.Gift)
end)

return ChristmasGiftEffect