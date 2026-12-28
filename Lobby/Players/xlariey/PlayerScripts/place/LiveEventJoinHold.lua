local ReplicatedFirst = game:GetService("ReplicatedFirst")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

local LiveEventFlags = require(ReplicatedStorage.common.ZS_Shared.Data.LiveEventFlags)
local LiveEventEvent = require(ReplicatedStorage.common.RedEvents.Events.LiveEventEvent)
local MarauderLoading = require(ReplicatedStorage.common.ZS_Framework.UI.MarauderLoading)

local PlaceIds = require(ReplicatedStorage.common.ZS_Shared.Data.PlaceIds)
local flag = game.GameId == PlaceIds.UniverseIds.Live and not game:GetService("RunService"):IsStudio()
local LiveEventJoinHold = {}
local bindableEvent = Instance.new("BindableEvent")

LiveEventJoinHold.OnPacket = bindableEvent.Event

local flag2 = false
local flag3 = false
local done = false
local flag4 = false
local endTime = 0
local v = false
local thread

local function presentTeleportCover(): boolean
	local zsTeleport = ReplicatedFirst:FindFirstChild("ZSTeleport")
	local teleportPresenter = zsTeleport and zsTeleport:FindFirstChild("TeleportPresenter")
	if not teleportPresenter or not teleportPresenter:IsA("ModuleScript") then
		return false
	end
	local success, result = pcall(require, teleportPresenter)
	if success and result.Present then
		return result.Present() == true
	end
	return false
end

local function dismissTeleportCover()
	if not v then
		return
	end
	v = false
	local zsTeleport = ReplicatedFirst:FindFirstChild("ZSTeleport")
	local teleportPresenter = zsTeleport and zsTeleport:FindFirstChild("TeleportPresenter")
	if not teleportPresenter or not teleportPresenter:IsA("ModuleScript") then
		return
	end
	local success, result = pcall(require, teleportPresenter)
	if success and result.Dismiss then
		result.Dismiss("LiveEventHoldReleased")
	end
end

local function releaseHold()
	if Players.LocalPlayer:GetAttribute("ZSProfileTransferPending") == true then
		return
	end
	if thread then
		task.cancel(thread)
		thread = nil
	end
	local v = flag3
	flag3 = false
	MarauderLoading.DismissArrivalCover(0)
	if flag4 and v then
		flag4 = false
		task.spawn(function()
			pcall(MarauderLoading.StartLobby)
			MarauderLoading.WaitUntilPresented("Lobby", 10)
			if not flag3 and Players.LocalPlayer:GetAttribute("ZSProfileTransferPending") ~= true then
				dismissTeleportCover()
			end
		end)
	else
		dismissTeleportCover()
	end
end

if LiveEventFlags.Herding or flag then
	LiveEventEvent:SetClientListener(function(p)
		if typeof(p) ~= "table" then
			return
		end
		if p.action == "Hold" then
			flag3 = true
			done = true
			v = presentTeleportCover() or v
			if not flag and not thread then
				thread = task.delay(25, function()
					thread = nil
					if flag3 then
						releaseHold()
					end
				end)
			end
		elseif p.action == "HoldRelease" then
			if flag and p.reason ~= "Admitted" then
				return
			end
			done = true
			releaseHold()
		end
		bindableEvent:Fire(p)
	end)
end

function LiveEventJoinHold.Check(): boolean
	if not LiveEventFlags.Herding and not flag then
		return false
	end
	if not flag2 then
		flag2 = true
		endTime = os.clock() + 5
		MarauderLoading.ShowArrivalCover()
		LiveEventEvent:FireServer({ action = "HoldCheck" })
	end

	while not done and (flag or os.clock() < endTime) do
		if flag and os.clock() >= endTime then
			endTime = os.clock() + 2
			LiveEventEvent:FireServer({ action = "HoldCheck" })
		end
		task.wait(0.05)
	end
	if not done then
		done = true
		releaseHold()
	end
	if Players.LocalPlayer:GetAttribute("ZSProfileTransferPending") == true then
		flag3 = true
		v = presentTeleportCover() or v
	end
	if not flag3 then
		return false
	end
	flag4 = true

	return true
end

return LiveEventJoinHold