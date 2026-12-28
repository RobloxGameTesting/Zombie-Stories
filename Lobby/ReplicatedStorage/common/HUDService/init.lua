local common = game.ReplicatedStorage.common
local redEvents = game.ReplicatedStorage.common.RedEvents

local Signal = require(common.Signal)

local dict = {}
local isServer = game:GetService("RunService"):IsServer()
local HUDServiceEvent = require(redEvents.Framework.HUDServiceEvent)
local dict2 = {}

local HUDService = {}
HUDService.Elements = {}
HUDService.ElementServices = {}

HUDService.Visible = true

HUDService.VisibilityBlacklist = { Fade = true }
HUDService.VisibilityExemptions = {}
HUDService.VisibilityChanged = Signal.new()

HUDService.ClientReady = Signal.new()

local function isVisibilityExempt(key: string): boolean -- 4 equivalent calls inferred from this helper
	return HUDService.VisibilityBlacklist[key] == true or next(HUDService.VisibilityExemptions[key] or {}) ~= nil
end

function HUDService:AddElementService(key: string, elementService)
	assert(isServer, "AddElementService only available on Server")
	HUDService.ElementServices[key] = elementService
end

function HUDService:GetElementService(key: string)
	assert(isServer, "GetElementService only available on Server")
	return HUDService.ElementServices[key]
end

function HUDService:AddElement(key: string, element)
	assert(not isServer, "AddElement only available on Client")
	HUDService.Elements[key] = element
	if not HUDService.Visible then
		dict[key] = element.IsShowing
		element:Hide()
	end

	runElementQueue(key)
end

function HUDService:GetElement(elementName: string)
	assert(not isServer, "GetElement only available on Client")
	return HUDService.Elements[elementName]
end

function HUDService:RemoveElement(key: string)
	assert(not isServer, "RemoveElement only available on Client")
	HUDService.Elements[key] = nil
end

function HUDService:SetElementVisibilityExempt(key: string, key2: string, flag: boolean)
	assert(not isServer, "SetElementVisibilityExempt only available on Client")

	local visibilityExemption = HUDService.VisibilityExemptions[key]
	if flag then
		if visibilityExemption == nil then
			visibilityExemption = {}
			HUDService.VisibilityExemptions[key] = visibilityExemption
		end
		visibilityExemption[key2] = true
		local element = HUDService.Elements[key]
		if not HUDService.Visible and element and dict[key] then
			element:Show()
		end
	elseif visibilityExemption then
		visibilityExemption[key2] = nil
		if next(visibilityExemption) == nil then
			HUDService.VisibilityExemptions[key] = nil

			local element = HUDService.Elements[key]
			if not HUDService.Visible and element then
				dict[key] = element.IsShowing
				if element.IsShowing then
					element:Hide()
				end
			end
		end
	end
end

function HUDService:ShowElement(elementName: string, player, ...)
	if isServer then
		local v = {
			Type = "ShowElement",
			ElementName = elementName,
			Args = { ... },
		}
		if player then
			HUDServiceEvent:FireClient(player, v)
		else
			HUDServiceEvent:FireAllClients(v)
		end
	else
		local element = HUDService.Elements[elementName]
		if element then
			if HUDService.Visible or isVisibilityExempt(elementName) then -- inferred equivalent call
				element:Show(unpack({ ... }))
			else
				dict[elementName] = true
			end
		end
	end
end

function HUDService:HideElement(elementName: string, player, ...)
	if isServer then
		local v = {
			Type = "HideElement",
			ElementName = elementName,
			Args = { ... },
		}
		if player then
			HUDServiceEvent:FireClient(player, v)
		else
			HUDServiceEvent:FireAllClients(v)
		end
	else
		local element = HUDService.Elements[elementName]
		if element then
			if HUDService.Visible or isVisibilityExempt(elementName) then -- inferred equivalent call
				element:Hide(unpack({ ... }))
			else
				dict[elementName] = false
			end
		end
	end
end

function HUDService:SetAllVisibility(visible: boolean, player)
	if isServer then
		local v = {
			Type = "SetAllVisibility",
			Visible = visible,
		}
		if player then
			HUDServiceEvent:FireClient(player, v)
		else
			HUDServiceEvent:FireAllClients(v)
			HUDService.Visible = visible
			HUDService.VisibilityChanged:Fire(visible)
		end
	else
		if not HUDService.Visible and visible then
			for k, element in pairs(HUDService.Elements) do
				if not isVisibilityExempt(k) then -- inferred equivalent call
					if dict[k] then
						element:Show()
					else
						element:Hide()
					end
				end
			end
		elseif HUDService.Visible and not visible then
			for k, element in pairs(HUDService.Elements) do
				if not isVisibilityExempt(k) then -- inferred equivalent call
					dict[k] = element.IsShowing
					if element.IsShowing then
						element:Hide()
					end
				end
			end
		end
		HUDService.Visible = visible
		HUDService.VisibilityChanged:Fire(visible)
	end
end

function HUDService:SendElementCommand(elementName: string, commandName: string, player, ...)
	assert(isServer, "SendElementCommand can only be used on the server. Use GetElement instead.")
	local v = {
		Type = "SendCommand",
		ElementName = elementName,
		CommandName = commandName,
		Args = { ... },
	}

	if player then
		HUDServiceEvent:FireClient(player, v)
	else
		HUDServiceEvent:FireAllClients(v)
	end
end

function runPacket(data)
	local elementName = data.ElementName
	if data.Type == "ShowElement" then
		HUDService:ShowElement(elementName, nil, unpack(data.Args or {}))
	elseif data.Type == "HideElement" then
		HUDService:HideElement(elementName, nil, unpack(data.Args or {}))
	elseif data.Type == "SetAllVisibility" then
		HUDService:SetAllVisibility(data.Visible)
	elseif data.Type == "SendCommand" then
		local element = HUDService:GetElement(elementName)
		if element ~= nil and element[data.CommandName] ~= nil then
			if data.Args then
				element[data.CommandName](element, unpack(data.Args))
			else
				element[data.CommandName](element)
			end
		end
	end
end

function runElementQueue(key: string)
	if dict2[key] ~= nil then
		for _, data in dict2[key] do
			runPacket(data)
		end
	end
end

if isServer then
	local playerSet = {}
	HUDServiceEvent:SetServerListener(function(player)
		if not playerSet[player] then
			playerSet[player] = true
			HUDService.ClientReady:Fire(player)
			if not HUDService.Visible then
				local options = {
					Type = "SetAllVisibility",
					Visible = false,
				}
				HUDServiceEvent:FireClient(player, options)
			end
		end
	end)
else
	HUDServiceEvent:SetClientListener(function(data)
		local elementName = data.ElementName
		if elementName ~= nil then
			if HUDService:GetElement(elementName) == nil then
				if dict2[elementName] == nil then
					dict2[elementName] = {}
				end
				table.insert(dict2[elementName], data)
			else
				runPacket(data)
			end
		else
			runPacket(data)
		end
	end)

	HUDServiceEvent:FireServer()
end

return HUDService