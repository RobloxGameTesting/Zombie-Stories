local Players = game:GetService("Players")
local TeleportService = game:GetService("TeleportService")
local Workspace = game:GetService("Workspace")

local VisibilityController = {}

function VisibilityController.new(instance, callback, callback2)
	local localPlayer = Players.LocalPlayer
	local playerGui = localPlayer:WaitForChild("PlayerGui")
	local panel = instance.Panel
	local lastValue = false
	local flag = false
	local dict = {}
	local connections = {}
	local connections2 = {}
	local functions = {}
	local success, localPlayerTeleportData = pcall(TeleportService.GetLocalPlayerTeleportData, TeleportService)
	local isSoftShutdownReserveServer = success
		and type(localPlayerTeleportData) == "table"
		and localPlayerTeleportData.isSoftShutdownReserveServer == true

	local function connect(object, callback) -- 8 equivalent calls inferred from this helper
		local connection = object:Connect(callback)
		table.insert(connections, connection)
		return connection
	end

	local function isSuppressed(): boolean
		if
			next(dict) ~= nil
			or isSoftShutdownReserveServer
			or Workspace:GetAttribute("IsSoftShutdownLobby") == true
			or Workspace:GetAttribute("IsSoftshutdownRebootingServers") == true
		then
			return true
		end
		for k in pairs(connections2) do
			if k.Parent == playerGui and k.Enabled then
				return true
			end
		end
		return false
	end

	function functions.SetOpened(opened): boolean
		if flag then
			return false
		end
		local flag2 = not opened or not isSuppressed()
		local v = opened and flag2
		local flag3 = lastValue ~= v

		lastValue = v
		panel.Visible = v
		instance.Enabled = v
		if not v then
			callback2()
		end
		if flag3 and lastValue == v then
			callback(v)
		end
		return flag2 and lastValue == opened
	end

	function functions.SetSuppressed(value, suppressed)
		assert(type(value) == "string" and value ~= "", "A non-empty suppression reason is required")
		dict[value] = if suppressed then true else nil
		if isSuppressed() then
			functions.SetOpened(false)
		end
	end

	local function enforceSuppression() -- 1 equivalent call inferred from this helper
		if isSuppressed() then
			functions.SetOpened(false)
		end
	end

	connect(instance:GetPropertyChangedSignal("Enabled"), function() -- inferred equivalent call
		if instance.Enabled ~= lastValue or instance.Enabled and isSuppressed() then
			functions.SetOpened(false)
		end
	end)

	local function observeOverlay(screenGui)
		if
			screenGui.Parent ~= playerGui
			or not screenGui:IsA("ScreenGui")
			or screenGui.Name ~= "SoftShutdownScreenGui" and screenGui.Name ~= "ZSTeleportCard"
			or connections2[screenGui]
		then
			return
		end
		connections2[screenGui] = screenGui:GetPropertyChangedSignal("Enabled"):Connect(enforceSuppression)
		enforceSuppression() -- inferred equivalent call
	end

	connect(playerGui.ChildAdded, observeOverlay) -- inferred equivalent call
	connect(playerGui.ChildRemoved, function(p) -- inferred equivalent call
		if p.Parent ~= playerGui and connections2[p] then
			connections2[p]:Disconnect()
			connections2[p] = nil
		end
	end)
	for _, child in ipairs(playerGui:GetChildren()) do
		observeOverlay(child)
	end
	connect(Workspace:GetAttributeChangedSignal("IsSoftShutdownLobby"), enforceSuppression) -- inferred equivalent call
	connect(Workspace:GetAttributeChangedSignal("IsSoftshutdownRebootingServers"), enforceSuppression) -- inferred equivalent call
	connect(localPlayer.OnTeleport, function(teleportState) -- inferred equivalent call
		if
			teleportState == Enum.TeleportState.Started
			or teleportState == Enum.TeleportState.WaitingForServer
			or teleportState == Enum.TeleportState.InProgress
		then
			functions.SetSuppressed("TeleportDeparture", true)
		elseif teleportState == Enum.TeleportState.Failed then
			functions.SetSuppressed("TeleportDeparture", false)
		end
	end)
	connect(TeleportService.TeleportInitFailed, function(player) -- inferred equivalent call
		if player == localPlayer then
			functions.SetSuppressed("TeleportDeparture", false)
		end
	end)
	connect(instance.Destroying, function() -- inferred equivalent call
		flag = true
		for _, connection in ipairs(connections) do
			connection:Disconnect()
		end
		for _, connection in pairs(connections2) do
			connection:Disconnect()
		end
		table.clear(connections)
		table.clear(connections2)
	end)
	functions.SetOpened(false)
	return functions
end

return VisibilityController