local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")
local Packages = ReplicatedStorage.Packages
local Fusion = require(Packages.Fusion)

local parent = script.Parent

local SkillTreeRenderer = require(parent.SkillTreeRenderer)
local SkillTreeCamera = require(parent.SkillTreeCamera)
local SkillTreeController = require(parent.SkillTreeController)
local SkillTreeBackground = require(parent.SkillTreeBackground)
local SkillTreeScreenGui = require(parent.ui.SkillTreeScreenGui)
local SkillTreeOverlayGui = require(parent.ui.SkillTreeOverlayGui)
local FadeFrame = require(parent.ui.FadeFrame)
local ConfirmationDialog = require(parent.ui.ConfirmationDialog)
local Remotes = require(parent.Remotes)
local SkillTreeData = require(parent.SkillTreeData)
local EconomyConfig = require(parent.config.EconomyConfig)
local zap = require("@game/ReplicatedStorage/common/zap")

local function commaFormat(value: number)
	local text = tostring(math.floor(value))
	local len = #text
	if len <= 3 then
		return text
	end
	local text2 = ""
	for i = 1, len do
		if i > 1 and (len - i + 1) % 3 == 0 then
			text2 ..= ","
		end
		text2 ..= text:sub(i, i)
	end
	return text2
end

local SkillTreeMain = {}

local scope = Fusion.scoped(Fusion)
local value = scope:Value(false)
SkillTreeMain.isSkillTreeOpen = value

local function runCallback(p: string, callback) -- 5 equivalent calls inferred from this helper
	if not callback then
		return true
	end
	local success, result = xpcall(callback, debug.traceback)
	if not success then
		warn(`SkillTreeMain {p} callback failed:\n{result}`)
	end
	return success
end

function SkillTreeMain.new(options)
	options = options or {}

	local scope = Fusion.scoped(Fusion)

	local debounce = false

	local enabled

	local fn
	local fn2

	local skillTreeRenderer = SkillTreeRenderer.new()
	skillTreeRenderer:render(workspace)
	skillTreeRenderer.container.Parent = nil

	local skillTreeBackground = SkillTreeBackground.new()

	local skillTreeCamera = SkillTreeCamera.new()

	local skillTreeController = SkillTreeController.new(skillTreeRenderer, skillTreeCamera)

	local fadeFrame = FadeFrame({ scope = scope })

	local skillTreeScreenGui = SkillTreeScreenGui({
		scope = skillTreeController:getScope(),
		SelectedSkillId = skillTreeController:getSelectedSkillValue(),
		CurrentRank = skillTreeController:getSelectedSkillRankComputed(),
		OnBuy = function()
			skillTreeController:handleBuy()
		end,
		OnExit = function()
			skillTreeController:deselectSkill()
		end,
	})
	skillTreeScreenGui.Enabled = false

	local fn3

	local confirmationDialog = ConfirmationDialog(scope)

	local sound = Instance.new("Sound")
	sound.SoundId = "rbxassetid://92245187249918"
	sound.Parent = SoundService

	local sound2 = Instance.new("Sound")
	sound2.SoundId = "rbxassetid://85427260827797"
	sound2.Parent = SoundService

	local respecVisible = scope:Computed(function(use): boolean
		for _, skillRank in SkillTreeData.SkillRanks do
			if use(skillRank) > 0 then
				return true
			end
		end
		return false
	end)

	local skillTreeOverlayGui = SkillTreeOverlayGui({
		scope = scope,
		SP = SkillTreeData.SP,
		SPSpent = SkillTreeData.SPSpent,
		SPCap = SkillTreeData.SPCap,
		XPBar = SkillTreeData.XPBar,
		DailyEarned = SkillTreeData.DailyEarned,
		DailyEarnCap = SkillTreeData.DailyEarnCap,
		PrestigeLevel = SkillTreeData.PrestigeLevel,
		ZBucks = SkillTreeData.ZBucks,
		XPBonusMult = SkillTreeData.XPBonusMult,
		AtSPCap = SkillTreeData.AtSPCap,
		AtDailyCap = SkillTreeData.AtDailyCap,
		CanPrestige = SkillTreeData.CanPrestige,
		RespecVisible = respecVisible,
		OnExit = function()
			fn()
		end,
		OnRespec = function()
			fn2()
		end,
		OnPrestige = function()
			fn3()
		end,
		OnZBucks = function()
			if options.onZBucksButtonPressed then
				options.onZBucksButtonPressed()
			end
		end,
	})

	skillTreeController:setOnBuyCallback(function(p)
		print("Requesting purchase for skill:", p)
		Remotes.PurchaseSkill:FireServer(p)
	end)

	for k, state in pairs(SkillTreeData.SkillRanks) do
		scope:Observer(state):onBind(function()
			local currentState = Fusion.peek(state)
			skillTreeRenderer:setSkillRank(k, currentState)
		end)
	end

	local class = ({})
	class.isOpen = value

	local function createExitHelpers()
		return {
			fade = function(p)
				skillTreeCamera:tweenFieldOfView(SkillTreeCamera.getTransitionFOVStart(), 0.4)
				fadeFrame:fadeIn(0.4, p)
			end,

			fadeOut = function(self)
				fadeFrame:fadeOut(0.4, function()
					debounce = false
					if self then
						self()
					end
				end)
			end,

			disconnectAll = function()
				skillTreeCamera:disable()
				skillTreeBackground:stop()
				skillTreeRenderer.container.Parent = nil
				skillTreeScreenGui.Enabled = false
				skillTreeOverlayGui.Enabled = false
				value:set(false)
				skillTreeController:deselectSkill()
				skillTreeRenderer:clearHoverStates()

				if enabled ~= nil then
					local playerGui = Players.LocalPlayer:FindFirstChild("PlayerGui")
					if playerGui then
						local touchGui = playerGui:FindFirstChild("TouchGui")
						if touchGui then
							touchGui.Enabled = enabled
						end
					end
					enabled = nil
				end

				runCallback("onAfterClose", options.onAfterClose) -- inferred equivalent call
			end,
		}
	end

	function class:open(): boolean
		if debounce then
			return false
		end
		debounce = true

		if not runCallback("onBeforeOpen", options.onBeforeOpen) then -- inferred equivalent call
			debounce = false
			return false
		end

		local playerGui = Players.LocalPlayer:FindFirstChild("PlayerGui")
		if playerGui then
			local touchGui = playerGui:FindFirstChild("TouchGui")
			if touchGui then
				enabled = touchGui.Enabled
				touchGui.Enabled = false
			end
		end

		Remotes.RequestSync:FireServer()

		value:set(true)

		fadeFrame:setTransparency(0)

		skillTreeRenderer.container.Parent = workspace
		skillTreeBackground:start(workspace)
		skillTreeCamera:setFieldOfView(SkillTreeCamera.getTransitionFOVStart())
		skillTreeCamera:enable("core1")
		skillTreeScreenGui.Enabled = true
		skillTreeOverlayGui.Enabled = true

		skillTreeCamera:tweenFieldOfView(SkillTreeCamera.getDefaultFOV(), 0.5)
		fadeFrame:fadeOut(0.5, function()
			debounce = false

			runCallback("onAfterOpen", options.onAfterOpen) -- inferred equivalent call
		end)
		return true
	end

	function class:close()
		if debounce then
			return
		end
		debounce = true

		runCallback("onBeforeClose", options.onBeforeClose) -- inferred equivalent call

		value:set(false)
		skillTreeController:deselectSkill()
		skillTreeRenderer:clearHoverStates()

		skillTreeCamera:tweenFieldOfView(SkillTreeCamera.getTransitionFOVStart(), 0.4)
		fadeFrame:fadeIn(0.4, function()
			skillTreeCamera:disable()
			skillTreeBackground:stop()
			skillTreeRenderer.container.Parent = nil
			skillTreeScreenGui.Enabled = false
			skillTreeOverlayGui.Enabled = false

			if enabled ~= nil then
				local playerGui = Players.LocalPlayer:FindFirstChild("PlayerGui")
				if playerGui then
					local touchGui = playerGui:FindFirstChild("TouchGui")
					if touchGui then
						touchGui.Enabled = enabled
					end
				end
				enabled = nil
			end

			fadeFrame:fadeOut(0.4, function()
				debounce = false

				runCallback("onAfterClose", options.onAfterClose) -- inferred equivalent call
			end)
		end)
	end

	function class:forceClose()
		debounce = false
		createExitHelpers().disconnectAll()
		fadeFrame:setTransparency(1)
	end

	fn = function()
		if debounce then
			return
		end

		if options.onExitButtonPressed then
			debounce = true
			local exitHelpers = createExitHelpers()
			local success, result = xpcall(function()
				options.onExitButtonPressed(exitHelpers)
			end, debug.traceback)
			if not success then
				debounce = false
				warn(`SkillTreeMain onExitButtonPressed callback failed:\n{result}`)
			end
		else
			class:close()
		end
	end

	fn2 = function()
		local spSpent = Fusion.peek(SkillTreeData.SPSpent)
		local zBucksInvested = Fusion.peek(SkillTreeData.ZBucksInvested)
		local RESPEC_ZBUCKS_COST = EconomyConfig.RESPEC_ZBUCKS_COST

		local text = `Refunds: {commaFormat(spSpent)} SP`
		if zBucksInvested > 0 then
			text ..= ` + {commaFormat(zBucksInvested)} Z$`
		end

		confirmationDialog:show(
			"Respec Skills?",
			`This will reset all skills.\n{text}\nCosts {commaFormat(RESPEC_ZBUCKS_COST)} Z$.`,
			function()
				sound2:Play()
				if options.onRespecButtonPressed then
					options.onRespecButtonPressed()
				else
					zap.RespecSkillTree.Fire()
				end
			end
		)
	end

	fn3 = function()
		local prestigeLevel = Fusion.peek(SkillTreeData.PrestigeLevel)
		local prestigeZBucksCost = EconomyConfig.getPrestigeZBucksCost(prestigeLevel)
		local prestigeStats = EconomyConfig.getPrestigeStats(prestigeLevel)
		local prestigeStats2 = EconomyConfig.getPrestigeStats(prestigeLevel + 1)
		local spCapDifference = prestigeStats2.spCap - prestigeStats.spCap
		local dailyEarnCapDifference = prestigeStats2.dailyEarnCap - prestigeStats.dailyEarnCap

		local rounded = math.floor(
			math.min(prestigeLevel * EconomyConfig.XP_BOOST_PER_PRESTIGE, EconomyConfig.MAX_XP_BOOST) * 100 + 0.5
		)
		local rounded2 = math.floor(
			math.min((prestigeLevel + 1) * EconomyConfig.XP_BOOST_PER_PRESTIGE, EconomyConfig.MAX_XP_BOOST) * 100 + 0.5
		)

		local text = `All skills will be reset.\nSP Cap: {prestigeStats.spCap} → {prestigeStats2.spCap} (+{spCapDifference})`
		if dailyEarnCapDifference > 0 then
			text ..= `\nDaily Earn Cap: {prestigeStats.dailyEarnCap} → {prestigeStats2.dailyEarnCap} (+{dailyEarnCapDifference})`
		end
		text ..= `\nSkill XP Bonus: {rounded}% → {rounded2}%`
		text ..= `\nCosts {commaFormat(prestigeZBucksCost)} Z$.`

		confirmationDialog:show(`Prestige to Level {prestigeLevel + 1}?`, text, function()
			sound:Play()
			zap.RequestPrestige.Fire()
		end)
	end

	function class:destroy()
		scope:doCleanup()
		skillTreeRenderer:destroy()
		skillTreeBackground:stop()
		skillTreeCamera:disable()
	end

	print("SkillTreeMain initialized")

	return class
end

return SkillTreeMain