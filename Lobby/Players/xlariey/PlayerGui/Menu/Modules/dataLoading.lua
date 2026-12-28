local DataLoading = {}

local parent = script.Parent.Parent
local resources = parent:WaitForChild("Resources")

local ContentProvider = game:GetService("ContentProvider")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")

local net = ReplicatedStorage.common.Remotes:WaitForChild("Net")
local marauderLoading = ReplicatedStorage.common.ZS_Framework.UI:WaitForChild("MarauderLoading")
local module = require(marauderLoading)
local Config = require(marauderLoading:WaitForChild("Config"))
local DailyRewardData = require(ReplicatedStorage.common.ZS_Shared.Data.DailyRewardData)
local TutorialFlags = require(ReplicatedStorage.common.ZS_Shared.Data.TutorialFlags)

local LobbyUIFlags = require("./LobbyUIFlags")

local LiveEventJoinHold = require(
	Players.LocalPlayer:WaitForChild("PlayerScripts"):WaitForChild("place"):WaitForChild("LiveEventJoinHold")
)

DataLoading.Data = nil
DataLoading.Version = 0
DataLoading.ReplicationReady = false

local bindableEvent = Instance.new("BindableEvent")
DataLoading.Changed = bindableEvent.Event

function DataLoading.SetData(lobbyInitialData)
	DataLoading.Data = lobbyInitialData
	DataLoading.Version += 1
	bindableEvent:Fire()
end

local function fadeInMenuAmbience()
	if not resources.OST.IsPlaying then
		resources.OST:Play()
	end
	local tween = TweenService:Create(
		resources.OST,
		TweenInfo.new(1.2, Enum.EasingStyle.Linear, Enum.EasingDirection.Out),
		{ Volume = Config.MenuAmbienceVolume }
	)
	tween:Play()
end

local function createTutorialSkipButton()
	local tutorialFallback = Instance.new("ScreenGui")
	tutorialFallback.Name = "TutorialFallback"
	tutorialFallback.ResetOnSpawn = false
	tutorialFallback.IgnoreGuiInset = true
	tutorialFallback.DisplayOrder = 1001
	local skipTraining = Instance.new("TextButton")
	skipTraining.Name = "SkipTraining"
	skipTraining.AnchorPoint = Vector2.new(0.5, 1)
	skipTraining.Position = UDim2.new(0.5, 0, 1, -42)
	skipTraining.Size = UDim2.fromOffset(180, 36)
	skipTraining.BackgroundColor3 = Color3.fromRGB(31, 39, 54)
	skipTraining.BackgroundTransparency = 0.1
	skipTraining.BorderSizePixel = 0
	skipTraining.Font = Enum.Font.GothamBold
	skipTraining.Text = "SKIP TRAINING"
	skipTraining.TextColor3 = Color3.fromRGB(235, 240, 246)
	skipTraining.TextSize = 14
	skipTraining.Parent = tutorialFallback
	local uiCorner = Instance.new("UICorner")
	uiCorner.CornerRadius = UDim.new(0, 4)
	uiCorner.Parent = skipTraining
	tutorialFallback.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
	skipTraining.Activated:Connect(function()
		skipTraining.Active = false
		skipTraining.Text = "SKIPPING…"
		ReplicatedStorage.place.TutorialSkipFromLobby:FireServer()
		task.delay(5, function()
			if skipTraining.Parent then
				skipTraining.Active = true
				skipTraining.Text = "SKIP TRAINING"
			end
		end)
	end)
	return tutorialFallback
end

function DataLoading.Run(p)
	DataLoading.StudioStage = require(script.Parent.LobbyStudioStage).Current()
	local result
	if not LiveEventJoinHold.Check() then
		local success, result2 = xpcall(function()
			result = module.StartLobby()
		end, debug.traceback)
		if not success then
			warn("[dataLoading] Marauder loading presentation unavailable:\n" .. tostring(result2))
		end
	end

	local music = game.SoundService:WaitForChild("Primary"):WaitForChild("Music")
	local ost = resources:WaitForChild("OST")
	ost:Stop()
	ost.SoundGroup = music
	ost.Looped = true
	ost.Volume = 0
	require("./changedSettings").ApplySavedTheme()
	resources:WaitForChild("ShopMusic").SoundGroup = music

	task.spawn(function()
		pcall(function()
			local imageIds = {
				"rbxassetid://1154620824",
				ost,
			}
			for _, reward in ipairs(DailyRewardData.BuildRewardList()) do
				table.insert(imageIds, reward.ImageId)
			end
			ContentProvider:PreloadAsync(imageIds)
		end)
	end)

	local LobbyInitialData = require(ReplicatedStorage.common.LobbyInitialData)
	local count = 0
	local lobbyInitialData
	repeat
		lobbyInitialData = LobbyInitialData(p, "menu")
		if not lobbyInitialData then
			count += 1
			if count >= 3 and result then
				result:SetLobbyStatus("Reconnecting to player data…")
			end
			task.wait(1)
		end
	until lobbyInitialData ~= nil
	if result then
		result:SetLobbyStatus(nil)
	end

	local loadLobby = resources:FindFirstChild("LoadLobby")
	if loadLobby then
		loadLobby:Destroy()
	end

	DataLoading.LobbyMode = "Physical"
	_G.LobbyMode = "Physical"
	_G.NoLobby = false
	net:FireServer("SetLobbyMode", "Physical")

	if LobbyUIFlags.LobbyLoadGate then
		local endTime = os.clock() + 25
		if not game:IsLoaded() then
			repeat
				task.wait()
			until game:IsLoaded() or os.clock() >= endTime
		end
		if not game:IsLoaded() then
			warn("[dataLoading] Lobby replication gate reached its 25 second safety cap")
		end
		DataLoading.ReplicationReady = true
	end

	local v
	if game:GetService("RunService"):IsStudio() then
		v = workspace:GetAttribute("TutorialGateStudioTest") == true
	else
		v = TutorialFlags.AutoLaunch == true
	end
	if v then
		local localPlayer = Players.LocalPlayer
		while localPlayer:GetAttribute("ZSTutorialRequired") == nil do
			if result then
				result:SetLobbyStatus("Preparing your I.O.E. qualification…")
			end
			task.wait(0.1)
		end
		local tutorialSkipButton
		while localPlayer:GetAttribute("ZSTutorialRequired") == true do
			local zsTutorialFallback = localPlayer:GetAttribute("ZSTutorialFallback") == true
			localPlayer:SetAttribute("ZSTutorialClientGateActive", true)
			if result then
				result:SetLobbyStatus(
					zsTutorialFallback and "Training is unavailable right now" or "Preparing your I.O.E. qualification…"
				)
			end
			if zsTutorialFallback and not tutorialSkipButton then
				tutorialSkipButton = createTutorialSkipButton()
			end
			task.wait(0.1)
		end
		localPlayer:SetAttribute("ZSTutorialClientGateActive", false)
		if tutorialSkipButton then
			tutorialSkipButton:Destroy()
		end
		if result then
			result:SetLobbyStatus(nil)
		end
	end

	net:FireServer("LobbyReady")
	DataLoading.SetData(lobbyInitialData)

	task.spawn(function()
		local v
		if result and not DataLoading.StudioStage and LobbyUIFlags.LobbyHUD then
			local success, result2 = pcall(function()
				local IntroCutscene = require(script.Parent.ChristmasEvent.IntroCutscene)
				return if IntroCutscene.Prepare(lobbyInitialData) then IntroCutscene else nil
			end)
			if success then
				v = result2
			else
				warn("[dataLoading] Saint Nick arrival unavailable: " .. tostring(result2))
			end
		end
		local function dismissReady() -- 2 equivalent calls inferred from this helper
			if LobbyUIFlags.LobbyLoadGate then
				return DataLoading.FinishLoading and DataLoading.ReplicationReady
			end
			return DataLoading.FinishLoading
		end
		local endTime = os.clock() + 25
		repeat
			task.wait()
		until dismissReady() or os.clock() >= endTime -- inferred equivalent call
		if not dismissReady() then -- inferred equivalent call
			warn("[dataLoading] Lobby loading screen hit its 25 second safety cap")
		end

		local active = module.GetActive("Lobby")
		if v and active ~= result then
			v.Cancel()
			v = nil
		end
		if active then
			local isReady
			if v then
				if v.IsPreparing() then
					active:SetLobbyStatus("Preparing Saint Nick’s arrival…")
				end
				if v.AwaitReady() then
					isReady = v.IsReady
				end
				active:SetLobbyStatus(nil)
			end
			active:MarkLobbyReady(ost, DataLoading.StudioStage ~= nil, isReady)
		else
			fadeInMenuAmbience()
		end
		while module.GetActive("Lobby") do
			task.wait(0.1)
		end
		require(script.Parent.MatchRejoinPrompt)()
	end)
end

if game:GetService("RunService"):IsStudio() then
	local debounce = false
	local localPlayer = Players.LocalPlayer
	function DataLoading.RestageTutorialGate()
		if debounce or not localPlayer:GetAttribute("ZSTutorialRequired") then
			return
		end
		debounce = true
		local active = module.GetActive("Lobby")
		local lobbyStatusOverride = active and active.lobbyStatusOverride
		local instance, tutorialSkipButton, lastText
		local playerGui = localPlayer:WaitForChild("PlayerGui")
		local cmdr = playerGui:FindFirstChild("Cmdr")
		local displayOrder = cmdr and cmdr.DisplayOrder
		repeat
			local zsTutorialFallback = localPlayer:GetAttribute("ZSTutorialFallback") == true
			local text = zsTutorialFallback and "Training is unavailable right now"
				or "Preparing your I.O.E. qualification…"
			localPlayer:SetAttribute("ZSTutorialClientGateActive", true)
			if not active and not lastText or active and active.destroyed then
				local success, result = pcall(module.StartLobby)
				active = if success then result else nil
				instance = active
				lastText = nil
			end
			if active then
				if cmdr and cmdr.Parent then
					cmdr.DisplayOrder = math.max(displayOrder, active.safeGui.DisplayOrder + 2)
				end
				active:SetLobbyStatus(text)
			elseif lastText ~= text then
				pcall(function()
					game:GetService("StarterGui"):SetCore("SendNotification", { Title = "Training", Text = text })
				end)
			end
			lastText = text
			if zsTutorialFallback then
				local tutorialFallback = playerGui:FindFirstChild("TutorialFallback")
				if not tutorialFallback then
					tutorialSkipButton = createTutorialSkipButton()
					tutorialFallback = tutorialSkipButton
				end
				if active then
					tutorialFallback.DisplayOrder = active.safeGui.DisplayOrder + 1
				end
			elseif tutorialSkipButton then
				tutorialSkipButton:Destroy()
				tutorialSkipButton = nil
			end
			task.wait(0.1)
		until localPlayer:GetAttribute("ZSTutorialRequired") ~= true
		if tutorialSkipButton then
			tutorialSkipButton:Destroy()
		end
		localPlayer:SetAttribute("ZSTutorialClientGateActive", false)
		if instance then
			instance:Destroy("TutorialGateClosed")
		elseif active and not active.destroyed then
			if active.awaitingContinue then
				active:SetLobbyStatus(
					if game:GetService("UserInputService").TouchEnabled then Config.ContinuePromptMobile else Config.ContinuePrompt
				)
			else
				active:SetLobbyStatus(lobbyStatusOverride)
			end
		end
		if cmdr and cmdr.Parent then
			cmdr.DisplayOrder = displayOrder
		end
		debounce = false
	end
	localPlayer:GetAttributeChangedSignal("ZSTutorialGateRestage"):Connect(DataLoading.RestageTutorialGate)
	if localPlayer:GetAttribute("ZSTutorialGateRestage") then
		task.defer(DataLoading.RestageTutorialGate)
	end
end

return DataLoading