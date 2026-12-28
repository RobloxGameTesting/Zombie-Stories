local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local DialogueSystem = require(ReplicatedStorage.common:WaitForChild("DialogueSystem"))
local DialogueDefaults = require(ReplicatedStorage.common.DialogueSystem:WaitForChild("DialogueDefaults"))
local NpcAnimation = require(ReplicatedStorage.common:WaitForChild("NpcAnimation"))
local ProximityPromptZS = require(ReplicatedStorage.common:WaitForChild("ProximityPromptZS"))
local LobbyNpcConfig = require(ReplicatedStorage.place:WaitForChild("Modules"):WaitForChild("LobbyNpcConfig"))
local Dialogue = require(ReplicatedStorage.place:WaitForChild("Dialogue"))
local controllers = ReplicatedStorage.common.ZS_Framework.Modules.Controllers
local CameraController = require(controllers.CameraController)
local HUDController = require(controllers.HUDController)
local WeaponController = require(controllers.WeaponController)

local LobbyDialogueController = {}

local npcAnimation
local currentResult
local destroyingConnection
local v = false
local v2
local payload
local deps
local v3

local function getPosition(instance)
	if not instance or not instance.Parent then
		return nil
	elseif instance:IsA("BasePart") then
		return instance.Position
	elseif instance:IsA("Model") then
		local humanoidRootPart = instance:FindFirstChild("HumanoidRootPart") or instance.PrimaryPart
		if humanoidRootPart and humanoidRootPart:IsA("BasePart") then
			return humanoidRootPart.Position
		end
		local basePart = instance:FindFirstChildWhichIsA("BasePart", true)
		return basePart and basePart.Position or nil
	end
	return nil
end

local function isResumeInRange(value): boolean
	local payload = value and value.payload
	if type(payload) ~= "table" or typeof(payload.npc) ~= "Instance" then
		return false
	end
	local result = Dialogue.Get(payload.tree)
	if not result then
		return false
	end
	local character = Players.LocalPlayer.Character
	local humanoidRootPart = character and character:FindFirstChild("HumanoidRootPart")
	local position = getPosition(payload.npc)
	if not humanoidRootPart or not humanoidRootPart:IsA("BasePart") or not position then
		return false
	end
	local leaveRange = result.leaveRange
		or (result.interactRange or DialogueDefaults.InteractRange) + DialogueDefaults.LeaveRangePadding
	local offset = humanoidRootPart.Position - position
	return offset:Dot(offset) <= leaveRange * leaveRange
end

local function beginGameplayPresentation()
	if v2 then
		return
	end

	v2 = {
		hudVisible = HUDController.IsVisible,
		weaponState = WeaponController:CaptureEquippedState(),
	}

	ProximityPromptZS.SetInteractionSuppressed("LobbyDialogue", true)
	HUDController:SetVisible(false)
	WeaponController:ForceUnequip()
	CameraController:SetMouseUnlocked("LobbyDialogue", true)
	CameraController:MouseIconEnabled("LobbyDialogue", true)
end

local function endGameplayPresentation()
	local v = v2
	if not v then
		return
	end
	v2 = nil

	ProximityPromptZS.SetInteractionSuppressed("LobbyDialogue", false)
	HUDController:SetVisible(v.hudVisible)
	if v.weaponState then
		WeaponController:RestoreEquippedState(v.weaponState)
	end
	CameraController:SetMouseUnlocked("LobbyDialogue", false)
	CameraController:MouseIconEnabled("LobbyDialogue", false)
end

function LobbyDialogueController.InitAnimations()
	if npcAnimation then
		return npcAnimation
	end
	npcAnimation = NpcAnimation.new({
		Containers = LobbyNpcConfig.Containers,
		Npcs = LobbyNpcConfig.Npcs,
		Tiers = LobbyNpcConfig.Tiers,
	})
	npcAnimation:Init()
	return npcAnimation
end

function LobbyDialogueController.PreparePresentation(p)
	if currentResult or v2 then
		return
	end

	v = p.IsMainMenuVisible and p.IsMainMenuVisible() or false
	if p.SetMainMenuVisible then
		p.SetMainMenuVisible(false)
	end
	beginGameplayPresentation()
end

function LobbyDialogueController.Start(payload2, deps2, flag)
	if type(payload2) ~= "table" or typeof(payload2.npc) ~= "Instance" or type(payload2.tree) ~= "string" then
		warn("[LobbyDialogueController] Ignored malformed LobbyNpcDialogue payload")
		return nil
	end
	if not payload2.npc:IsDescendantOf(workspace) then
		return nil
	end
	local tree = Dialogue.Get(payload2.tree)
	if not tree then
		warn("[LobbyDialogueController] Unknown dialogue tree:", payload2.tree)
		return nil
	end
	v3 = nil
	payload = payload2
	deps = deps2

	local v4 = if currentResult or v2 then v else deps2.IsMainMenuVisible and deps2.IsMainMenuVisible() or false
	if currentResult then
		currentResult:Stop("replaced")
		currentResult = nil
	end
	v = v4
	if deps2.SetMainMenuVisible then
		deps2.SetMainMenuVisible(false)
	end
	beginGameplayPresentation()
	local function fn() end
	local currentRangeBestTime
	if deps2.GetRangeBestTime then
		local success, rangeBestTime = pcall(deps2.GetRangeBestTime)
		if success and type(rangeBestTime) == "number" then
			currentRangeBestTime = rangeBestTime
		elseif not success then
			warn("[LobbyDialogueController] Failed to read the current shooting-range record:", rangeBestTime)
		end
	end
	local values = { currentRangeBestTime = currentRangeBestTime }
	for k, value in pairs(deps2.Values or {}) do
		values[k] = value
	end

	local success, result = pcall(DialogueSystem.Start, {
		tree = tree,
		npc = payload2.npc,
		data = deps2.Data,
		flags = deps2.Flags,
		values = values,
		startNode = if flag then tree.resumeNode else nil,
		handlers = {
			ReplayTutorial = function()
				ReplicatedStorage.place.TutorialReplay:FireServer()
			end,
			OpenShop = function(section)
				if deps2.OpenShop then
					deps2.OpenShop(section and section.section)
				end
			end,
			OpenInventory = function()
				if deps2.OpenInventory then
					deps2.OpenInventory()
				end
			end,
			OpenPlay = function()
				if deps2.OpenPlay then
					deps2.OpenPlay()
				end
			end,
			OpenMarket = function()
				if deps2.OpenMarket then
					deps2.OpenMarket()
				end
			end,
			OpenQuests = function()
				if deps2.OpenQuests then
					deps2.OpenQuests()
				end
			end,
			OpenSelfProfile = function()
				if deps2.OpenSelfProfile then
					deps2.OpenSelfProfile(v4)
				end
			end,
			OpenChristmasEvent = function(tab)
				if deps2.OpenChristmasEvent then
					deps2.OpenChristmasEvent(tab and tab.tab, v4)
				end
			end,
			OpenDocuments = function(a, b)
				if deps2.OpenDocuments then
					deps2.OpenDocuments(a, b)
				end
			end,
			RangeTeleport = function()
				if deps2.RequestRangeTeleport then
					deps2.RequestRangeTeleport()
				end
			end,
		},
		animationPlayer = function(player, text, p)
			local result = string.match(text, "^rig:(.+)$")
			if result then
				return require(script.Parent.ChristmasEvent.SaintNickRig).Play(player, result)
			end
			if npcAnimation then
				return npcAnimation:PlayOverride(player, text, p)
			end
			return nil
		end,
	})
	if not success then
		warn("[LobbyDialogueController] Failed to start dialogue:", result)
		fn()
		if v4 and deps2.SetMainMenuVisible then
			deps2.SetMainMenuVisible(true)
		end
		v = false
		endGameplayPresentation()
		return nil
	end
	if not DialogueSystem.IsActive() then
		fn()
		if v4 and deps2.SetMainMenuVisible then
			deps2.SetMainMenuVisible(true)
		end
		v = false
		endGameplayPresentation()
		return nil
	end
	if npcAnimation then
		local success2, result2 = pcall(
			npcAnimation.StartLookAt,
			npcAnimation,
			payload2.npc,
			Players.LocalPlayer.Character
		)
		if success2 and type(result2) == "function" then
			fn = result2
		elseif not success2 then
			warn("[LobbyDialogueController] Failed to start NPC look-at:", result2)
		end
	end

	if tree.laugh and not flag then
		require(script.Parent.ChristmasEvent.Sounds).Say(tree.laugh())
	end

	currentResult = result
	result.Finished:Once(function(kind)
		fn()
		if currentResult ~= result then
			return
		end
		currentResult = nil
		local restoreMainMenu = v
		local keepPresentationOnInvoke = kind == "invoked" and deps2.KeepPresentationOnInvoke == true
		if kind == "invoked" and type(tree.resumeNode) == "string" and tree.nodes[tree.resumeNode] then
			v3 = {
				payload = payload,
				deps = deps,
				restoreMainMenu = restoreMainMenu,
			}
		else
			v3 = nil
		end
		if not keepPresentationOnInvoke then
			v = false
		end
		if kind ~= "replaced" and not keepPresentationOnInvoke then
			endGameplayPresentation()
		end

		if
			not keepPresentationOnInvoke
			and kind ~= "invoked"
			and kind ~= "replaced"
			and restoreMainMenu
			and deps2.SetMainMenuVisible
		then
			deps2.SetMainMenuVisible(true)
		end
	end)
	return result
end

function LobbyDialogueController.HasPendingResume(): boolean
	if v3 and not isResumeInRange(v3) then
		v3 = nil
	end
	return v3 ~= nil
end

function LobbyDialogueController.Resume(): boolean
	local v4 = v3
	if not v4 or not isResumeInRange(v4) then
		v3 = nil
		return false
	end

	v3 = nil
	local result = LobbyDialogueController.Start(v4.payload, v4.deps, true)
	if not result then
		return false
	end

	v = v4.restoreMainMenu
	return true
end

function LobbyDialogueController.FinishPresentation(p)
	local v4 = v
	v = false
	endGameplayPresentation()
	if v4 and p and p.SetMainMenuVisible then
		p.SetMainMenuVisible(true)
	end
end

function LobbyDialogueController.BindLifetime(instance)
	if destroyingConnection then
		return
	end
	destroyingConnection = instance.Destroying:Connect(function()
		LobbyDialogueController.Destroy()
	end)
end

function LobbyDialogueController.Destroy()
	v = false
	payload = nil
	deps = nil
	v3 = nil
	if currentResult then
		currentResult:Interrupt()
		currentResult = nil
	end
	endGameplayPresentation()
	DialogueSystem.Stop("controller-destroyed")
	if npcAnimation then
		npcAnimation:Destroy()
		npcAnimation = nil
	end
	if destroyingConnection then
		destroyingConnection:Disconnect()
		destroyingConnection = nil
	end
end

return LobbyDialogueController