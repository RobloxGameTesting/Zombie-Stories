local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local SoundService = game:GetService("SoundService")

local SkillConfig = require("./config/SkillConfig")
local PlayerStats = require("./PlayerStats")

local SkillTreeData = {}

if RunService:IsServer() then
	local _ServerScriptService = game:GetService("ServerScriptService")
	local _zap = require("@game/ServerScriptService/common/zap")

	local dict = {}

	function SkillTreeData.initializePlayer(key)
		dict[key] = {}
		for k in SkillConfig.skills do
			dict[key][k] = 0
		end
	end

	function SkillTreeData.cleanupPlayer(key)
		dict[key] = nil
	end

	function SkillTreeData.getSkillRank(key, key2: string)
		local entry = dict[key]
		if not entry then return 0 end
		return entry[key2] or 0
	end

	function SkillTreeData.setSkillRank(key, key2: string, value: number)
		local entry = dict[key]
		if entry then
			entry[key2] = value
		end
	end

	function SkillTreeData.getAllSkillRanks(key)
		return dict[key] or {}
	end

	local function stat(p, p2: string)
		return PlayerStats.fromSkills(p2, function(p3)
			return SkillTreeData.getSkillRank(p, p3)
		end)
	end

	PlayerStats.registerSource("Skills", function(p, p2, p3, p4)
		return PlayerStats.fromSkills(
			p2,
			function(p5)
				return SkillTreeData.getSkillRank(p, p5)
			end,
			p4,
			p3
		)
	end)

	function SkillTreeData.getReloadSpeedMult(p)
		return stat(p, "ReloadSpeedMult")
	end

	function SkillTreeData.getRecoilMult(p)
		return stat(p, "RecoilMult")
	end

	function SkillTreeData.getSwapSpeedMult(p)
		return stat(p, "SwapSpeedMult")
	end

	function SkillTreeData.getMaxHPMult(p)
		return stat(p, "MaxHPMult")
	end

	function SkillTreeData.getDamageReductionMult(p)
		return stat(p, "DamageReductionMult")
	end

	function SkillTreeData.getAmmoCapacityMult(p)
		return stat(p, "AmmoCapacityMult")
	end

	function SkillTreeData.getInteractSpeedMult(p)
		return stat(p, "InteractSpeedMult")
	end

	function SkillTreeData.getMeleeSwingSpeedMult(p)
		return stat(p, "MeleeSwingSpeedMult")
	end

	function SkillTreeData.getDownedTimeMult(p)
		return stat(p, "DownedTimeMult")
	end

	function SkillTreeData.getHeadshotDamageMult(p)
		return stat(p, "HeadshotDamageMult")
	end

	function SkillTreeData.getXPBonusMult(p)
		return stat(p, "XPBonusMult")
	end

	function SkillTreeData.getAdrenalineStamina(p)
		return stat(p, "AdrenalineStamina")
	end

	function SkillTreeData.getParryWindowBonus(p)
		return stat(p, "ParryWindowBonus")
	end

	function SkillTreeData.getSpartanCooldownMult(p)
		return stat(p, "SpartanCooldownMult")
	end

	function SkillTreeData.hasFury(p): boolean
		return SkillTreeData.getSkillRank(p, "fury") >= 1
	end

	function SkillTreeData.hasDeadEye(p): boolean
		return SkillTreeData.getSkillRank(p, "deadEye") >= 1
	end

	function SkillTreeData.hasQuickDraw(p): boolean
		return SkillTreeData.getSkillRank(p, "quickDraw") >= 1
	end

	function SkillTreeData.hasSecondChance(p): boolean
		return SkillTreeData.getSkillRank(p, "secondChance") >= 1
	end

	function SkillTreeData.hasSwanSong(p): boolean
		return SkillTreeData.getSkillRank(p, "swanSong") >= 1
	end

	function SkillTreeData.hasSecondWind(p): boolean
		return SkillTreeData.getSkillRank(p, "secondWind") >= 1
	end

	function SkillTreeData.hasLastStand(p): boolean
		return SkillTreeData.getSkillRank(p, "lastStand") >= 1
	end

	function SkillTreeData.hasTheSpartan(p): boolean
		return SkillTreeData.getSkillRank(p, "theSpartan") >= 1
	end

	function SkillTreeData.getExtraDowns(p)
		return stat(p, "ExtraDowns")
	end
else
	local packages = ReplicatedStorage:WaitForChild("Packages")
	local Fusion = require(packages:WaitForChild("Fusion"))
	local zap = require("@game/ReplicatedStorage/common/zap")
	local Signal = require("@game/ReplicatedStorage/common/Signal")

	local scope = Fusion.scoped(Fusion)
	SkillTreeData.Scope = scope

	local skillRanks = {}

	for k in SkillConfig.skills do
		skillRanks[k] = scope:Value(0)
	end

	SkillTreeData.SkillRanks = skillRanks
	SkillTreeData.Loaded = scope:Value(false)

	function SkillTreeData.getSkillRankValue(key: string)
		return skillRanks[key]
	end

	function SkillTreeData.getSkillRank(key: string)
		local skillRank = skillRanks[key]
		return skillRank and Fusion.peek(skillRank) or 0
	end

	local function setSkillRank(key: string, skillRank: number) -- 2 equivalent calls inferred from this helper
		local skillRank2 = skillRanks[key]
		if skillRank2 then
			skillRank2:set(skillRank)
		end
	end

	local function computedStat(p: string) -- 16 equivalent calls inferred from this helper
		return scope:Computed(function(use)
			return PlayerStats.fromSkills(p, function(key)
				return use(skillRanks[key]) or 0
			end)
		end)
	end

	PlayerStats.registerSource("Skills", function(player, p, p2, p3)
		if player ~= Players.LocalPlayer then
			return p2
		end
		return PlayerStats.fromSkills(p, SkillTreeData.getSkillRank, p3, p2)
	end)

	SkillTreeData.ReloadSpeedMult = computedStat("ReloadSpeedMult") -- inferred equivalent call

	SkillTreeData.RecoilMult = computedStat("RecoilMult") -- inferred equivalent call

	SkillTreeData.SwapSpeedMult = computedStat("SwapSpeedMult") -- inferred equivalent call

	SkillTreeData.MaxHPMult = computedStat("MaxHPMult") -- inferred equivalent call

	SkillTreeData.DamageReductionMult = computedStat("DamageReductionMult") -- inferred equivalent call

	SkillTreeData.AmmoCapacityMult = computedStat("AmmoCapacityMult") -- inferred equivalent call

	SkillTreeData.InteractSpeedMult = computedStat("InteractSpeedMult") -- inferred equivalent call

	SkillTreeData.MeleeSwingSpeedMult = computedStat("MeleeSwingSpeedMult") -- inferred equivalent call

	SkillTreeData.DownedTimeMult = computedStat("DownedTimeMult") -- inferred equivalent call

	SkillTreeData.HeadshotDamageMult = computedStat("HeadshotDamageMult") -- inferred equivalent call

	SkillTreeData.XPBonusMult = computedStat("XPBonusMult") -- inferred equivalent call

	SkillTreeData.AdrenalineStamina = computedStat("AdrenalineStamina") -- inferred equivalent call

	SkillTreeData.ParryWindowBonus = computedStat("ParryWindowBonus") -- inferred equivalent call

	SkillTreeData.SpartanCooldownMult = computedStat("SpartanCooldownMult") -- inferred equivalent call

	SkillTreeData.HasFury = scope:Computed(function(use)
		return (use(skillRanks.fury) or 0) >= 1
	end)

	SkillTreeData.HasDeadEye = scope:Computed(function(use)
		return (use(skillRanks.deadEye) or 0) >= 1
	end)

	SkillTreeData.HasQuickDraw = scope:Computed(function(use)
		return (use(skillRanks.quickDraw) or 0) >= 1
	end)

	SkillTreeData.HasSecondChance = scope:Computed(function(use)
		return (use(skillRanks.secondChance) or 0) >= 1
	end)

	SkillTreeData.HasSwanSong = scope:Computed(function(use)
		return (use(skillRanks.swanSong) or 0) >= 1
	end)

	SkillTreeData.HasSecondWind = scope:Computed(function(use)
		return (use(skillRanks.secondWind) or 0) >= 1
	end)

	SkillTreeData.HasLastStand = scope:Computed(function(use)
		return (use(skillRanks.lastStand) or 0) >= 1
	end)

	SkillTreeData.HasTheSpartan = scope:Computed(function(use)
		return (use(skillRanks.theSpartan) or 0) >= 1
	end)

	SkillTreeData.ExtraDowns = computedStat("ExtraDowns") -- inferred equivalent call

	SkillTreeData.DesperateSprintThreshold = computedStat("DesperateSprintThreshold") -- inferred equivalent call

	local EconomyConfig = require("./config/EconomyConfig")

	SkillTreeData.SP = scope:Value(0)
	SkillTreeData.SPCap = scope:Value(EconomyConfig.BASE_SP_CAP)
	SkillTreeData.SPSpent = scope:Value(0)
	SkillTreeData.XPBar = scope:Value(0)
	SkillTreeData.DailyEarned = scope:Value(0)
	SkillTreeData.DailyEarnCap = scope:Value(EconomyConfig.BASE_DAILY_EARN_CAP)
	SkillTreeData.PrestigeLevel = scope:Value(0)
	SkillTreeData.ZBucks = scope:Value(0)
	SkillTreeData.ZBucksInvested = scope:Value(0)

	SkillTreeData.XPPerSP = EconomyConfig.SP_XP_PER_SP

	SkillTreeData.XPChanged = Signal.new()

	SkillTreeData.AtSPCap = scope:Computed(function(use)
		return use(SkillTreeData.SP) + use(SkillTreeData.SPSpent) >= use(SkillTreeData.SPCap)
	end)

	SkillTreeData.AtDailyCap = scope:Computed(function(use)
		return use(SkillTreeData.DailyEarned) >= use(SkillTreeData.DailyEarnCap)
	end)

	SkillTreeData.CanPrestige = scope:Computed(function(use)
		return use(SkillTreeData.SPSpent) >= use(SkillTreeData.SPCap) and use(SkillTreeData.SP) == 0
	end)

	zap.InitSkillTree.On(function(items)
		print("[SkillTreeData] Received initial skill data")
		for k, item in items do
			setSkillRank(k, item) -- inferred equivalent call
		end

		SkillTreeData.Loaded:set(true)
	end)

	local sound = Instance.new("Sound")
	sound.SoundId = "rbxassetid://9039999622"
	sound.Parent = SoundService

	local sound2 = Instance.new("Sound")
	sound2.SoundId = "rbxassetid://118207534374651"
	sound2.Parent = SoundService

	zap.UpdateSkillRank.On(function(player)
		print(`[SkillTreeData] Skill {player.SkillId} updated to rank {player.Rank}`)
		setSkillRank(player.SkillId, player.Rank) -- inferred equivalent call
		sound:Play()
		sound2:Play()
	end)

	local xpBar
	local sp

	zap.SyncSkillTreeEconomy.On(function(data)
		local currentXpBar = xpBar
		local currentSp = sp

		SkillTreeData.SP:set(data.SP)
		SkillTreeData.SPCap:set(data.SPCap)
		SkillTreeData.SPSpent:set(data.SPSpent)
		SkillTreeData.XPBar:set(data.XPBar)
		SkillTreeData.DailyEarned:set(data.DailyEarned)
		SkillTreeData.DailyEarnCap:set(data.DailyEarnCap)
		SkillTreeData.PrestigeLevel:set(data.PrestigeLevel)
		SkillTreeData.ZBucks:set(data.ZBucks)
		SkillTreeData.ZBucksInvested:set(data.ZBucksInvested)

		if currentXpBar ~= nil and data.XPBar ~= currentXpBar then
			SkillTreeData.XPChanged:Fire(currentXpBar, data.XPBar, currentSp, data.SP)
		end

		xpBar = data.XPBar
		sp = data.SP
	end)

	task.spawn(function()
		local ReplicatedStorage = game:GetService("ReplicatedStorage")
		local common = ReplicatedStorage:WaitForChild("common", 10)
		if not common then
			return
		end

		local remotes = common:WaitForChild("Remotes", 10)
		if not remotes then
			return
		end

		local net = remotes:WaitForChild("Net", 10)
		if not net then
			return
		end

		net.OnClientEvent:Connect(function(kind, p)
			if kind == "UpdateZBucks" then
				SkillTreeData.ZBucks:set(tonumber(p) or 0)
			end
		end)
	end)
end

return SkillTreeData