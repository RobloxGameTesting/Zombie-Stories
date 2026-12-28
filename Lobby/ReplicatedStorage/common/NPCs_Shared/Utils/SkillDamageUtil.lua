local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local PlayerStats = require(ReplicatedStorage.common.skillTree.PlayerStats)

require(ReplicatedStorage.common.skillTree.SkillTreeData)
local isServer = RunService:IsServer()
local object = setmetatable({}, { __mode = "k" })

local SkillDamageUtil = {}

function SkillDamageUtil.GetShooter(p)
	return if isServer then p else Players.LocalPlayer
end

local function isPlayerStationary(player): boolean
	local character = player.Character
	local humanoidRootPart = character and character:FindFirstChild("HumanoidRootPart")
	if not humanoidRootPart then
		object[player] = nil
		return false
	end
	local now = os.clock()
	local position = humanoidRootPart.Position
	local entry = object[player]
	if not entry or entry.Character ~= character or (position - entry.Position).Magnitude > 0.5 then
		object[player] = { Character = character, Position = position, Since = now }
		return false
	end
	return now - entry.Since >= 1
end

function SkillDamageUtil.GetStatusMultiplier(p)
	if not p then
		return 1
	end

	local PlayerHandler = require(ReplicatedStorage.common.PlayerHandler)
	local StatusCore = require(ReplicatedStorage.common.StatusCore)
	return StatusCore.getStatMult(PlayerHandler:GetPlayerState(p), "DamageDealtMult")
end

function SkillDamageUtil.GetMultiplier(instance, flag: boolean?)
	if not instance then
		return 1, nil
	end

	local PlayerHandler = require(ReplicatedStorage.common.PlayerHandler)
	local playerState = PlayerHandler:GetPlayerState(instance)
	local damageDealtMult = PlayerStats.get(instance, "DamageDealtMult", {
		Headshot = if flag then true else false,
		LowHealth = function(): boolean
			return playerState ~= nil and playerState.MaxHP > 0 and playerState.HP / playerState.MaxHP <= 0.25
		end,
		Stationary = function()
			return isPlayerStationary(instance)
		end,
	}, instance:GetAttribute("Skill_DamageMult") or 1)
	return damageDealtMult, playerState
end

return SkillDamageUtil