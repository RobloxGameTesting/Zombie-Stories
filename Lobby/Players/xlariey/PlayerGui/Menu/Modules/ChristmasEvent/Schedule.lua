local EventData = require(game:GetService("ReplicatedStorage").common.ZS_Shared.EventData)
local Clock = require(script.Parent.Parent.HalloweenEvent.Clock)
local View = require(script.Parent.View)

local Schedule = { Id = "CHRISTMAS2026", StartTimestamp = 1797976800, EndTimestamp = 1800741599 }
local active = false

function Schedule.DayOffset()
	return game:GetService("ReplicatedStorage"):GetAttribute("EventDayOffset_" .. Schedule.Id) or 0
end

function Schedule.Config()
	return EventData.GetEvent(Schedule.Id)
end

function Schedule.Window()
	local config = Schedule.Config() or {}
	return {
		Title = config.Title or "Christmas 2026",
		StartTimestamp = config.StartTimestamp or Schedule.StartTimestamp,
		EndTimestamp = config.EndTimestamp or Schedule.EndTimestamp,
	}
end

function Schedule.IsActive(p): boolean
	return Schedule.Config() ~= nil
		and table.find(EventData.GetActiveEventIds(), Schedule.Id) ~= nil
		and View.Phase(Schedule.Window(), p or Clock.Now()) ~= "Closed"
end

function Schedule.SetPreview(preview)
	active = preview == true
end

function Schedule.IsPreview()
	return active
end

function Schedule.CardState(p)
	local window = Schedule.Window()
	return {
		Active = active or Schedule.IsActive(p),
		Timer = View.CardTimer(window, p),
		Urgent = View.IsUrgent(window, p),
	}
end

return Schedule