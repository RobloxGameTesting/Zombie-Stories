local common = game.ReplicatedStorage.common
local RunService = game:GetService("RunService")
local CurrentCamera = workspace.CurrentCamera
local mouse = game.Players.LocalPlayer:GetMouse()

local weaponModdingClone = script.WeaponModding:Clone()
local weaponCenter = weaponModdingClone.WeaponCenter
local UserInputService = game:GetService("UserInputService")
local sharedResources = game.ReplicatedStorage.common:WaitForChild("SharedResources")
local place = game.ReplicatedStorage:FindFirstChild("place")
local redEvents = place and place:FindFirstChild("RedEvents")

local MiscFunctions = require(script:WaitForChild("MiscFunctions"))
local ModdingGui = require(script:WaitForChild("ModdingGui"))
local PassiveInfo = require(script:WaitForChild("PassiveInfo"))
require(game.ReplicatedStorage.common:WaitForChild("HUDService"))
local AttachmentsRoot = require(sharedResources.Attachments.AttachmentSystem.AttachmentsRoot)
local WepConfig = require(common.WepConfig)
local ItemData = require(common.ItemData)

local ModificationEvent = redEvents
	and redEvents:FindFirstChild("ModificationEvent")
	and require(redEvents.ModificationEvent)
local flag = false
local v = 0.3

local cframe = CFrame.new()

local x = 0
local y = 0
local flag2 = false

local model, rounded, renderSteppedConnection

local moddingFuncs, fn, fn2 = MiscFunctions.moddingFuncs()

local function cancelDrag() -- 1 equivalent call inferred from this helper
	if flag then
		flag = false
	end
end

weaponModdingClone.Parent = workspace

local WeaponModding = {}

WeaponModding.ExitPressed = ModdingGui.ExitPressed
WeaponModding.OptionGroupChanged = ModdingGui.OptionGroupChanged

function WeaponModding.getAttached()
	return ModdingGui.getAttached()
end

function WeaponModding.saveMods()
	if not ModificationEvent then return end

	if ModdingGui.isPassivesMode() then return end
	local attached, id = WeaponModding.getAttached()
	ModificationEvent:FireServer({
		Type = "SetMods",
		ID = id,
		SerializedMods = attached,
	})
end

function WeaponModding.exitMod()
	ModdingGui.exitMod()
	if model then
		model:Destroy()
	end
	model = nil
	local tween = game:GetService("TweenService")
		:Create(CurrentCamera, TweenInfo.new(0.25, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), {
			FieldOfView = 70,
		})
	tween:Play()
end

function WeaponModding.enterMod(key: string, p, p2, flag3: boolean?, p3, p4, passives)
	local name = ItemData.List[key].Name
	if model then
		WeaponModding.exitMod()
	end

	local attachmentsRoot
	if p then
		local weaponConfig = WepConfig:GetWeaponConfig(key)
		if weaponConfig then
			attachmentsRoot = AttachmentsRoot.new(weaponConfig, p)
		end
	end

	if p3 then
		model = p3
	else
		model = moddingFuncs(name):Clone()
	end
	model.PrimaryPart.Anchored = true
	model:PivotTo(weaponCenter.CFrame)
	model.Parent = workspace

	if passives then
		ModdingGui.loadPassives(name, model, passives)
	else
		ModdingGui.loadGui(name, model, attachmentsRoot, p2, flag3, p4)
	end

	local _, size = model:WaitForChild("Weapon"):GetBoundingBox()
	local cframe2 = CFrame.Angles(0, 0, 0)

	size = cframe2:VectorToObjectSpace(size)
	local x = math.abs(size.X)
	local v2 = math.abs(size.Y) * 0.35
	local v3 = math.abs(size.Z) * 0.35

	local v4 = CurrentCamera.ViewportSize.X * 0.85

	local z = v2 / (math.tan(math.rad(CurrentCamera.FieldOfView / 2)) * 2) + v3 / 2

	if not (x > v2 and v4) then local _ = v4 * (x / v2) end

	CurrentCamera.CameraType = Enum.CameraType.Scriptable
	v = 0.3
	fn2(v)
	CurrentCamera.CFrame = CFrame.new(weaponCenter.Position + Vector3.new(0, 0, -5), weaponCenter.Position)
		* CFrame.new(0, 0, z)

	local x2 = 0
	local y = 0

	local v5, v6
	if renderSteppedConnection then
		renderSteppedConnection:Disconnect()
		renderSteppedConnection = nil
	end
	renderSteppedConnection = game:GetService("RunService").RenderStepped:connect(function()
		if flag and model then
			local vector2 = Vector2.new(mouse.X - x2, mouse.Y - y)
			x2, y = mouse.X, mouse.Y
			if flag2 then
				vector2 = Vector2.new()
				flag2 = false
			end
			v5, v6 = fn(vector2)
		end
		if model and v5 and v6 then
			local pivot = model:GetPivot()
			model:PivotTo(CFrame.fromAxisAngle(v5, v6 * 0.1) * pivot.Rotation + pivot.Position)
			v6 *= 0.9
		end

		local alpha = (os.clock() - 0) / 0.4
		if model and cframe and alpha <= 1 then
			local cframe3 = cframe:lerp(weaponCenter.CFrame, alpha)
			model:PivotTo(cframe3)
		end
	end)
end

function WeaponModding.getPassives(p: string)
	return PassiveInfo.Get(WepConfig:GetWeaponConfig(p))
end

function WeaponModding.enterPassives(p: string): boolean
	local passives = WeaponModding.getPassives(p)
	if not passives then return false end
	WeaponModding.enterMod(p, nil, nil, nil, nil, nil, passives)
	return true
end

function init()
	mouse.WheelForward:connect(function()
		if model then
			v = math.max(0, v - 0.1)
			fn2(v)
		end
	end)
	mouse.WheelBackward:connect(function()
		if model then
			v = math.min(1, v + 0.1)
			fn2(v)
		end
	end)

	UserInputService.InputBegan:Connect(function(input, gameProcessed)
		if gameProcessed then return end
		if
			input.UserInputType == Enum.UserInputType.MouseButton2
			or input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch
		then
			flag2 = true
			if input.UserInputType == Enum.UserInputType.Touch then
				x, y = input.Position.X, input.Position.Y
			end
			if model then
				flag = true
				rounded = math.floor(os.clock() * 100)
			end
		end
	end)
	UserInputService.InputEnded:Connect(function(input, _)
		if
			input.UserInputType == Enum.UserInputType.MouseButton2
			or input.UserInputType == Enum.UserInputType.MouseButton1
			or input.UserInputType == Enum.UserInputType.Touch
		then
			cancelDrag() -- inferred equivalent call
		end
	end)
	ModdingGui.init()
end

init()

return WeaponModding