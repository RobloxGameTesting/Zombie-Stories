local ReplicatedStorage = game:GetService("ReplicatedStorage")
local GuiService = game:GetService("GuiService")
local UserInputService = game:GetService("UserInputService")

local remotes = ReplicatedStorage.common:WaitForChild("Remotes")
local net = remotes:WaitForChild("Net")
local dataRemote = remotes:WaitForChild("DataRemote")
local BindUtil = require(ReplicatedStorage.common.BindUtil)

local LobbyNet = {}
local lastLoadoutEditing = false
local currentActiveClass

LobbyNet.Net = net

LobbyNet.difNameToIndex = { Easy = 1, Medium = 2, Hard = 3, Nightmare = 4 }
LobbyNet.difIndexToName = { "Easy", "Medium", "Hard", "Nightmare" }

function LobbyNet.joinQueue(p: string, p2: number, p3: number, options, p4)
	net:FireServer("JoinQueue", p, p2, p3, options or {}, p4)
end

function LobbyNet.joinExistingQueue(p: string)
	net:FireServer("JoinExistingQueue", p)
end

function LobbyNet.createPublicQueue(p: string, p2: number, p3: number, options, flag: boolean?)
	net:FireServer("JoinQueue", p, p2, p3, options or {}, -1, flag == true)
end

function LobbyNet.playSolo(p: string, p2: number, p3: number, options)
	net:FireServer("PlaySolo", p, p2, p3, options or {})
end

function LobbyNet.createParty()
	net:FireServer("CreateParty")
end

function LobbyNet.partySetStory(p: string, p2: number, value: number, options)
	net:FireServer("PartySetStory", p, p2, value, options or {})
end

function LobbyNet.partyStartStory()
	net:FireServer("PartyStartStory")
end

function LobbyNet.queueSetClass(p: string)
	net:FireServer("QueueSetClass", p)
end

function LobbyNet.setQueueFriendsOnly(queueFriendsOnly: boolean)
	net:FireServer("SetQueueFriendsOnly", queueFriendsOnly == true)
end

function LobbyNet.leaveQueue()
	net:FireServer("LeaveQueue")
end

function LobbyNet.fastTravel(p: string)
	net:FireServer("LobbyFastTravel", p)
end

function LobbyNet.briefingCreateCancel()
	net:FireServer("LobbyBriefingCreateCancel")
end

function LobbyNet.joinParty(p)
	net:FireServer("JoinParty", p)
end
function LobbyNet.inviteToParty(p)
	net:FireServer("InviteToParty", p)
end
function LobbyNet.kickFromParty(p)
	net:FireServer("KickFromParty", p)
end

function LobbyNet.squadInvite(p: number)
	net:FireServer("SquadInvite", p)
end

function LobbyNet.squadAccept(p: number)
	net:FireServer("SquadAccept", p)
end

function LobbyNet.squadLeave()
	net:FireServer("SquadLeave")
end

function LobbyNet.squadKick(p: number)
	net:FireServer("SquadKick", p)
end

function LobbyNet.squadStartStory(p: string, p2: number, p3: number, options)
	net:FireServer("SquadStartStory", p, p2, p3, options or {})
end

function LobbyNet.classifyLobbyDevice(): string
	if GuiService:IsTenFootInterface() or BindUtil.getInputMethod() == "Gamepad" then
		return "Console"
	end

	if
		UserInputService.TouchEnabled
		and (not UserInputService.KeyboardEnabled or BindUtil.getInputMethod() == "Touch")
	then
		local currentCamera = workspace.CurrentCamera
		local vector = currentCamera and currentCamera.ViewportSize or Vector2.new(0, 0)

		local length = math.sqrt(vector.X * vector.X + vector.Y * vector.Y)
		return length >= 1300 and "Tablet" or "Phone"
	end

	return "Desktop"
end

function LobbyNet.setLobbyDevice(lobbyDevice: string)
	net:FireServer("SetLobbyDevice", lobbyDevice)
end

function LobbyNet.requestPlayerProfile(p: number)
	net:FireServer("RequestPlayerProfile", p)
end

function LobbyNet.sendTradeRequest(p: string)
	net:FireServer("Trade", "SendTradeRequest", p)
end

function LobbyNet.setGiftTarget(a: number, b: number)
	net:FireServer("SetGiftTarget", a, b)
end

function LobbyNet.requestGiftEligibility(p: number)
	net:FireServer("RequestGiftEligibility", p)
end

function LobbyNet.clearGiftTarget(p: number)
	net:FireServer("ClearGiftTarget", p)
end

function LobbyNet.setActiveClass(activeClass: string)
	if lastLoadoutEditing then
		currentActiveClass = activeClass
	end
	net:FireServer("SetActiveClass", activeClass)
end

function LobbyNet.setLoadoutEditing(loadoutEditing: boolean)
	if lastLoadoutEditing == loadoutEditing then
		return
	end
	lastLoadoutEditing = loadoutEditing
	if loadoutEditing then
		currentActiveClass = nil
		net:FireServer("SetLoadoutEditing", true)
	else
		net:FireServer("SetLoadoutEditing", false, currentActiveClass)
		currentActiveClass = nil
	end
end

function LobbyNet.equip(p: string, p2: string, p3: number)
	net:FireServer("Equip", p, p2, p3)
end

function LobbyNet.requestUnlock(p: string, p2: number, p3: number)
	net:FireServer("RequestUnlock", p, p2, p3)
end

function LobbyNet.setOutfitMod(p: number, p2: number, value: number)
	net:FireServer("SetOutfitMod", p, p2, value)
end

function LobbyNet.setMod(p: number, p2: number, value: number)
	net:FireServer("SetMod", p, p2, value)
end

function LobbyNet.getData()
	return dataRemote:InvokeServer("GetData")
end

function LobbyNet.onEvent(p: string, callback)
	return net.OnClientEvent:Connect(function(p2, ...)
		if p2 == p then
			callback(...)
		end
	end)
end

return LobbyNet