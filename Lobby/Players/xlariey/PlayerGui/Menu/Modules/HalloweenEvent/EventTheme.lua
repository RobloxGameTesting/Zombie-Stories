local ReplicatedStorage = game:GetService("ReplicatedStorage")

local EventData = require(ReplicatedStorage.common.ZS_Shared.EventData)
local Art = require(script.Parent.Art)
local Clock = require(script.Parent.Clock)
local Palette = require(script.Parent.Palette)
local View = require(script.Parent.View)

local EventTheme = {}

EventTheme.EVENT_IDS = { "HALLOWEEN2026", "THANKSGIVING2026" }

function EventTheme.OpenEventIds()
	local shopOpenEventIds = EventData.GetShopOpenEventIds()
	local now = Clock.Now()
	local eventIds = {}
	for _, eventId in ipairs(EventTheme.EVENT_IDS) do
		local event = EventData.GetEvent(eventId)
		if event and table.find(shopOpenEventIds, eventId) and View.Phase(event, now) ~= "Closed" then
			table.insert(eventIds, eventId)
		end
	end
	table.sort(eventIds, function(a, b): boolean
		local startTimestamp = EventData.GetEvent(a).StartTimestamp or 0
		local startTimestamp2 = EventData.GetEvent(b).StartTimestamp or 0
		return if startTimestamp == startTimestamp2 then a < b else startTimestamp > startTimestamp2
	end)
	return eventIds
end

function EventTheme.ActiveEventId()
	return EventTheme.OpenEventIds()[1]
end

function EventTheme.IsOpen(eventId): boolean
	return table.find(EventTheme.OpenEventIds(), eventId) ~= nil
end

function EventTheme.ShortName(data): string
	local text = data.Window and data.Window.ShortName or string.gsub(data.Title or data.Id, "%s*%d%d%d%d$", "")
	return string.upper(text)
end

local list = { { "Shop", "SHOP" }, { "Challenges", "CHALLENGES" }, { "Rank", "ECLIPSE RANK" } }

local clone = table.clone(Palette)
clone.CandyButton = table.clone(Palette.CandyButton)
local v = { CANDY_ICON = Art.CANDY_ICON, PUMPKIN_IMAGE = Art.PUMPKIN_IMAGE }

local function rgb(list): Color3 -- 2 equivalent calls inferred from this helper
	return Color3.fromRGB(list[1], list[2], list[3])
end

local function gradient(list): ColorSequence
	return ColorSequence.new({
		ColorSequenceKeypoint.new(0, rgb(list[1])),
		ColorSequenceKeypoint.new(1, rgb(list[2])),
	})
end

local set = { ButtonGradient = true, SelectedTabFill = true }

function EventTheme.Apply(p)
	local window = p and p.Window or {}
	for k, v2 in pairs(clone) do
		Palette[k] = v2
	end
	Palette.CandyButton = table.clone(clone.CandyButton)
	for k, list in pairs(window.Palette or {}) do
		if k == "CandyButtonGradient" then
			Palette.CandyButton.Gradient = gradient(list)
		elseif set[k] then
			Palette[k] = gradient(list)
		else
			Palette[k] = rgb(list) -- inferred equivalent call
		end
	end
	if window.Palette and window.Palette.CandyStroke then
		Palette.CandyButton.Stroke = rgb(window.Palette.CandyStroke) -- inferred equivalent call
	end
	Art.CANDY_ICON = window.CurrencyIcon or v.CANDY_ICON
	Art.PUMPKIN_IMAGE = window.CardImage or v.PUMPKIN_IMAGE
end

function EventTheme.Tabs(p)
	return p and p.Window and p.Window.Tabs or list
end

function EventTheme.CardImage(p)
	return p and p.Window and p.Window.CardImage or v.PUMPKIN_IMAGE
end

function EventTheme.NotifyHeader(p)
	return p and p.Window and p.Window.NotifyHeader or "Halloween Candy"
end

return EventTheme