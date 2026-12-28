local Players = game:GetService("Players")

local PlayerHandler = require("@game/ReplicatedStorage/common/PlayerHandler")
local GrappleEvent = require("@game/ReplicatedStorage/common/RedEvents/Framework/GrappleEvent")
local StruggleMinigame = require(script.StruggleMinigame)

local LocalPlayer = Players.LocalPlayer
local Controllers = script.Parent.Parent.Modules.Controllers
local flag = false
local hits
local struggleMinigame
local instance

local v, v2, v3, tool

local function requireControllers() -- 1 equivalent call inferred from this helper
	v = v or require(Controllers.LocalPlayerController)
	v2 = v2 or require(Controllers.WeaponController)
	v3 = v3 or require(Controllers.CameraController)
	tool = tool or require("@game/ReplicatedStorage/common/RedEvents/Framework/FrameworkEvents")
end

local function startMinigame(hits: number) -- 3 equivalent calls inferred from this helper
	if struggleMinigame or not flag then
		return
	end
	struggleMinigame = StruggleMinigame.new(hits, function()
		GrappleEvent:FireServer({ Type = "Escape" })
	end)
end

local function playPanic() -- 1 equivalent call inferred from this helper
	local humanoid = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
	if humanoid then local _animator = humanoid:FindFirstChildOfClass("Animator") end
end

local function begin()
	flag = true
	requireControllers() -- inferred equivalent call

	if v2:GetCurrentWeapon() then
		v2:ForceUnequip()
		tool.Equipped:FireServer(nil)
	end
	v2:SetEquipLocked("Grapple", true)
	v:SetMovementLocked("Grapple", true)
	if v.States.Sliding then
		v.RequestCancel = true
	end
	v:SetThirdPersonForced("Grapple", true)
	v3:SetMouseUnlocked("Grapple", true)
	playPanic() -- inferred equivalent call

	if hits then
		startMinigame(hits) -- inferred equivalent call
	else
		task.delay(1, function()
			startMinigame(hits or 12) -- inferred equivalent call
		end)
	end
end

local function finish()
	flag = false
	hits = nil
	if struggleMinigame then
		struggleMinigame:Destroy()
		struggleMinigame = nil
	end
	if instance then
		instance:Stop()
		instance:Destroy()
		instance = nil
	end
	v2:SetEquipLocked("Grapple", false)
	v:SetMovementLocked("Grapple", false)
	v:SetThirdPersonForced("Grapple", false)
	v3:SetMouseUnlocked("Grapple", false)
end

local function onGrappledChanged(grappledBy) -- 1 equivalent call inferred from this helper
	if grappledBy and not flag then
		begin()
	elseif not grappledBy and flag then
		finish()
	end
end

GrappleEvent:SetClientListener(function(p)
	if type(p) == "table" and p.Type == "Start" and type(p.Hits) == "number" then
		hits = p.Hits
		if flag then
			startMinigame(p.Hits) -- inferred equivalent call
		end
	end
end)

task.spawn(function()
	local instance = PlayerHandler:WaitForPlayerState(LocalPlayer)
	instance:GetPropertyChangedSignal("GrappledBy"):Connect(onGrappledChanged)
	onGrappledChanged(instance.GrappledBy) -- inferred equivalent call
end)

return {}