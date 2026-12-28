local loaded = require(script.Parent.loader).load(script)

local Workspace = game:GetService("Workspace")
local UserInputService = game:GetService("UserInputService")
local StarterGui = game:GetService("StarterGui")
local TeleportService = game:GetService("TeleportService")

local AttributeValue = loaded("AttributeValue")
local Maid = loaded("Maid")
local PlayerGuiUtils = loaded("PlayerGuiUtils")
local Rx = loaded("Rx")
local SoftShutdownConstants = loaded("SoftShutdownConstants")
local SoftShutdownTranslator = loaded("SoftShutdownTranslator")
local SoftShutdownUI = loaded("SoftShutdownUI")
local RxValueBaseUtils = loaded("RxValueBaseUtils")

local SoftShutdownServiceClient = {}

local coreGuiTypes = {
	Enum.CoreGuiType.PlayerList,
	Enum.CoreGuiType.Health,
	Enum.CoreGuiType.Backpack,
	Enum.CoreGuiType.Chat,
	Enum.CoreGuiType.EmotesMenu,
	Enum.CoreGuiType.All,
}

function SoftShutdownServiceClient:Init(serviceBag)
	assert(not self._serviceBag, "Already initialized")
	self._serviceBag = assert(serviceBag, "No serviceBag")

	self._maid = Maid.new()
	self._translator = self._serviceBag:GetService(SoftShutdownTranslator)

	self._isLobby = AttributeValue.new(Workspace, SoftShutdownConstants.IS_SOFT_SHUTDOWN_LOBBY_ATTRIBUTE, false)
	self._isUpdating = AttributeValue.new(Workspace, SoftShutdownConstants.IS_SOFT_SHUTDOWN_UPDATING_ATTRIBUTE, false)

	self._localTeleportDataSaysIsLobby = Instance.new("BoolValue")
	self._localTeleportDataSaysIsLobby.Value = false
	self._maid:GiveTask(self._localTeleportDataSaysIsLobby)

	self._isArrivingAfterShutdown = Instance.new("BoolValue")
	self._isArrivingAfterShutdown.Value = false
	self._maid:GiveTask(self._isArrivingAfterShutdown)

	task.spawn(function()
		if self:_queryLocalTeleportInfo() then
			self._localTeleportDataSaysIsLobby.Value = true
		end
		if self:_queryIsArrivingAfterShutdown() then
			self._isArrivingAfterShutdown.Value = true
		end
	end)

	self._maid:GiveTask(Rx.combineLatest({
		isLobby = self._isLobby:Observe(),
		isShuttingDown = self._isUpdating:Observe(),
		localTeleportDataSaysIsLobby = RxValueBaseUtils.observeValue(self._localTeleportDataSaysIsLobby),
		isArrivingAfterShutdown = RxValueBaseUtils.observeValue(self._isArrivingAfterShutdown),
	}):Subscribe(function(data)
		if data.isLobby or data.localTeleportDataSaysIsLobby then
			self._maid._shutdownUI = nil
			if not self._maid._lobbyUI then
				local teleportGui
				self._maid._lobbyUI, teleportGui = self:_showSoftShutdownUI(
					"shutdown.lobby.title",
					"shutdown.lobby.subtitle",
					true
				)

				TeleportService:SetTeleportGui(teleportGui)
			end
		elseif data.isShuttingDown then
			local teleportGui
			self._maid._shutdownUI, teleportGui = self:_showSoftShutdownUI(
				"shutdown.restart.title",
				"shutdown.restart.subtitle"
			)

			TeleportService:SetTeleportGui(teleportGui)

			self._maid._lobbyUI = nil
		elseif data.isArrivingAfterShutdown then
			local shutdownUI = self:_showSoftShutdownUI("shutdown.complete.title", "shutdown.complete.subtitle", true)
			self._maid._shutdownUI = shutdownUI
			self._maid._lobbyUI = nil

			task.delay(1, function()
				if self._maid._shutdownUI == shutdownUI then
					self._maid._shutdownUI = nil
				end
			end)
		else
			self._maid._shutdownUI = nil
			self._maid._lobbyUI = nil
		end
	end))
end

function SoftShutdownServiceClient:_queryIsArrivingAfterShutdown(): boolean
	local localPlayerTeleportData = TeleportService:GetLocalPlayerTeleportData()
	if type(localPlayerTeleportData) == "table" and localPlayerTeleportData.isSoftShutdownArrivingIntoUpdatedServer then
		return true
	end
	return false
end

function SoftShutdownServiceClient:_queryLocalTeleportInfo(): boolean
	local localPlayerTeleportData = TeleportService:GetLocalPlayerTeleportData()
	if type(localPlayerTeleportData) == "table" and localPlayerTeleportData.isSoftShutdownReserveServer then
		return true
	end
	return false
end

function SoftShutdownServiceClient:_showSoftShutdownUI(p, p2, p3)
	local maid = Maid.new()

	local maid2 = Maid.new()

	local softShutdownScreenGui = Instance.new("ScreenGui")
	softShutdownScreenGui.Name = "SoftShutdownScreenGui"
	softShutdownScreenGui.ResetOnSpawn = false
	softShutdownScreenGui.AutoLocalize = false
	softShutdownScreenGui.IgnoreGuiInset = true
	softShutdownScreenGui.DisplayOrder = 100
	softShutdownScreenGui.Parent = PlayerGuiUtils.getPlayerGui()
	softShutdownScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	maid2:GiveTask(softShutdownScreenGui)

	local softShutdownUI = SoftShutdownUI.new()
	maid2:GiveTask(softShutdownUI)

	maid:GiveTask(function()
		softShutdownUI:Hide()

		task.delay(1, function()
			maid2:Destroy()
		end)
	end)

	self:_hideCoreGuiUI(maid2, softShutdownScreenGui)

	maid:GivePromise(self._translator:PromiseFormatByKey(p2)):Then(function(subtitle)
		softShutdownUI:SetSubtitle(subtitle)
	end)

	maid:GivePromise(self._translator:PromiseFormatByKey(p)):Then(function(title)
		softShutdownUI:SetTitle(title)
	end)

	softShutdownUI:Show(p3)

	softShutdownUI.Gui.Parent = softShutdownScreenGui

	return maid, softShutdownScreenGui
end

function SoftShutdownServiceClient:_hideCoreGuiUI(maid, softShutdownScreenGui)
	if not UserInputService.ModalEnabled then
		UserInputService.ModalEnabled = true
		maid:GiveTask(function()
			UserInputService.ModalEnabled = false
		end)
	end

	local playerGui = PlayerGuiUtils.getPlayerGui()

	local screenGuis = {}

	local function handleChild(screenGui) -- 2 equivalent calls inferred from this helper
		if screenGui:IsA("ScreenGui") and screenGui ~= softShutdownScreenGui and screenGui.Enabled then
			screenGuis[screenGui] = screenGui
			screenGui.Enabled = false
		end
	end

	for _, child in pairs(playerGui:GetChildren()) do
		handleChild(child) -- inferred equivalent call
	end

	maid:GiveTask(playerGui.ChildAdded:Connect(function(child)
		handleChild(child) -- inferred equivalent call
	end))

	maid:GiveTask(playerGui.ChildRemoved:Connect(function(child)
		screenGuis[child] = nil
	end))

	maid:GiveTask(function()
		for k, _ in pairs(screenGuis) do
			k.Enabled = true
		end
	end)

	for _, coreGuiType in pairs(coreGuiTypes) do
		task.spawn(function()
			if StarterGui:GetCoreGuiEnabled(coreGuiType) then
				StarterGui:SetCoreGuiEnabled(coreGuiType, false)

				maid:GiveTask(function()
					StarterGui:SetCoreGuiEnabled(coreGuiType, true)
				end)
			end
		end)
	end
end

function SoftShutdownServiceClient:Destroy()
	self._maid:DoCleaning()
end

return SoftShutdownServiceClient