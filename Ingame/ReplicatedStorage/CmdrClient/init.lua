-- 6 of 7 functions are the same as in cmdr 1.12.0 (evaera/Cmdr, MIT) and take their names from there; others: the main chunk

local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local Shared = script:WaitForChild("Shared")
local Util = require(Shared:WaitForChild("Util"))

if RunService:IsClient() == false then
	error("Server scripts cannot require the client library. Please require the server library to use Cmdr in your own code.")
end

local Cmdr = setmetatable({
	ReplicatedRoot = script,
	RemoteFunction = script:WaitForChild("CmdrFunction"),
	RemoteEvent = script:WaitForChild("CmdrEvent"),
	ActivationKeys = { [Enum.KeyCode.F2] = true },
	Enabled = true,
	MashToEnable = false,
	ActivationUnlocksMouse = false,
	HideOnLostFocus = true,
	PlaceName = "Cmdr",
	Util = Util,
	Events = {},
}, {
	__index = function(self, key)
		local fn = self.Dispatcher[key]
		if fn and type(fn) == "function" then
			return function(_, ...)
				return fn(self.Dispatcher, ...)
			end
		end
	end,
})

Cmdr.Registry = require(Shared.Registry)(Cmdr)
Cmdr.Dispatcher = require(Shared.Dispatcher)(Cmdr)

if
	StarterGui:WaitForChild("Cmdr")
	and wait()
	and LocalPlayer:WaitForChild("PlayerGui"):FindFirstChild("Cmdr") == nil
then
	StarterGui.Cmdr:Clone().Parent = LocalPlayer.PlayerGui
end

local Interface = require("@self/CmdrInterface")(Cmdr)

function Cmdr:SetActivationKeys(activationKeys)
	self.ActivationKeys = Util.MakeDictionary(activationKeys)
end

function Cmdr:SetPlaceName(name)
	self.PlaceName = name
	Interface.Window:UpdateLabel()
end

function Cmdr:SetEnabled(enabled)
	self.Enabled = enabled
end

function Cmdr:SetActivationUnlocksMouse(activationUnlocksMouse)
	self.ActivationUnlocksMouse = activationUnlocksMouse
end

function Cmdr:Show()
	if not self.Enabled then
		return
	end

	Interface.Window:Show()
end

function Cmdr:Hide()
	Interface.Window:Hide()
end

function Cmdr:Toggle()
	if not self.Enabled then
		return self:Hide()
	end

	Interface.Window:SetVisible(not Interface.Window:IsVisible())
end

function Cmdr:SetMashToEnable(isEnabled)
	self.MashToEnable = isEnabled

	if isEnabled then
		self:SetEnabled(false)
	end
end

function Cmdr:SetHideOnLostFocus(hideOnLostFocus)
	self.HideOnLostFocus = hideOnLostFocus
end

function Cmdr.HandleEvent(p, key, event)
	p.Events[key] = event
end

if RunService:IsServer() == false then
	Cmdr.Registry:RegisterTypesIn(script:WaitForChild("Types"))
	Cmdr.Registry:RegisterCommandsIn(script:WaitForChild("Commands"))
end

Cmdr.RemoteEvent.OnClientEvent:Connect(function(name, ...)
	if Cmdr.Events[name] then
		Cmdr.Events[name](...)
	end
end)

require("@self/DefaultEventHandlers")(Cmdr)

return Cmdr