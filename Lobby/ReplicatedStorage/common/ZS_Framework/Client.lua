local ReplicatedStorage = game:GetService("ReplicatedStorage")
require(script.Parent.Modules.Utils.LookAngleInbox)
local redEvents = ReplicatedStorage.common.RedEvents
local IsLobby = workspace:WaitForChild("Values"):WaitForChild("IsLobby")

local frameworkEvent = Instance.new("BindableEvent")
frameworkEvent.Name = "FrameworkEvent"
frameworkEvent.Parent = game.Players.LocalPlayer:WaitForChild("PlayerScripts")

local common = ReplicatedStorage.common

local ForceTeleport = require(redEvents.Framework.ForceTeleport)
local LookAtEvent = require(redEvents.Framework.LookAtEvent)
local FrameworkEvents = require(redEvents.Framework.FrameworkEvents)
local PreloadWeapon = FrameworkEvents.PreloadWeapon

local Initializer = require("./Data/Initializer")

for _, moduleScript in script.Parent.Controllers:GetChildren() do
	local _module = require(moduleScript)
end

for _, moduleScript in script.Parent.UI.Controllers:GetChildren() do
	local _module = require(moduleScript)
end

local WepConfig = require(common:WaitForChild("WepConfig"))

PreloadWeapon:SetClientListener(function(value)
	if type(value) == "table" then
		for _, v in value do
			task.defer(function()
				WepConfig:PreloadWeapon(v)
			end)
		end
	elseif type(value) == "string" then
		WepConfig:PreloadWeapon(value)
	end
end)

local Modules = script.Parent:WaitForChild("Modules")

local Utils = Modules:WaitForChild("Utils")
local Controllers = Modules:WaitForChild("Controllers")
local Classes = Modules:WaitForChild("Classes")

local HUDController = require(Controllers:WaitForChild("HUDController"))
HUDController:Init()

local remotes = game.ReplicatedStorage.common:FindFirstChild("Remotes")
local dataRemote = remotes and remotes:FindFirstChild("DataRemote")
local v

if dataRemote and IsLobby.Value then
	local LobbyInitialData = require(common.LobbyInitialData)
	for i = 1, 6 do
		v = LobbyInitialData(dataRemote, "framework")
		if v or i == 6 then
			break
		end
		task.wait(1)
	end
elseif dataRemote then
	v = dataRemote:InvokeServer("GetData")
	if not v then
		for _ = 1, 5 do
			v = dataRemote:InvokeServer("GetData")
			if v then
				break
			end
			task.wait(2)
		end
	end
end

local MobileControls = require(Controllers.HUDController.HUDElements:WaitForChild("MobileControls"))

local mblEdit = if v then v.Settings.MblEdit else {}

MobileControls.EditData = mblEdit
MobileControls.PresetData = v and v.Settings.MblPresets or {}

local ReplicationController = require(Controllers:WaitForChild("ReplicationController"))
ReplicationController.Init()

local WeaponController = require(Controllers:WaitForChild("WeaponController"))
local InputController = require(Controllers:WaitForChild("InputController"))
local LocalPlayerController = require(Controllers:WaitForChild("LocalPlayerController"))
local CameraController = require(Controllers:WaitForChild("CameraController"))
require(Controllers:WaitForChild("CutsceneController"))
local HUDOverlayController = require(Controllers:WaitForChild("HUDOverlayController"))
local HealthBarController = require(Controllers:WaitForChild("HealthBarController"))

InputController:Init()
InputController:SetupBinds()

LocalPlayerController:Init()
CameraController:Init()
CameraController:SetEnabled(true)

script:SetAttribute("Initialized", true)

if IsLobby.Value then
	HUDOverlayController:SetEnabled(false)
else
	HealthBarController:Init(game.Players.LocalPlayer)
end

ForceTeleport:OnClient(function(p)
	CameraController:ForceTeleport(p)
end)

LookAtEvent:SetClientListener(function(p)
	CameraController:LookAt(p)
end)

FrameworkEvents.RollbackHP:SetClientListener(function(items)
	for _, item in items do
		item[1].Value = item[2]
		item[1]:SetAttribute("Rollback", true)
	end
end)

PreloadWeapon:FireServer()

WeaponController:RequestLoadout()

FrameworkEvents.RequestPendingTeleport:Call():After(function(flag, p)
	if flag and p then
		CameraController:ForceTeleport(p)
	end
end)

return nil