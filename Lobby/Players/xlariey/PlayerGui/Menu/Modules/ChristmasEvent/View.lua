local View = require("../HalloweenEvent/View")
local View2 = {
	Tabs = { "Roll", "Naughty", "Challenges", "Bundles" },
	Labels = {
		Roll = "ROLL",
		Naughty = "NAUGHTY LIST",
		Challenges = "CHALLENGES",
		Bundles = "BUNDLES",
	},
}

for _, key in {
	"Offer",
	"EscapeRichText",
	"NeedMoreText",
	"FormatInteger",
	"FormatDuration",
	"ZBucksText",
	"HeaderFit",
	"Phase",
	"CardTimer",
	"HeaderTimer",
	"IsUrgent",
	"DailyRows",
	"DailyResetIn",
	"ClaimButton",
	"GoalRow",
} do
	View2[key] = View[key]
end

function View2.ParseTab(text)
	if text == nil then
		return "Roll"
	end
	for _, text2 in View2.Tabs do
		if type(text) == "string" and string.lower(text) == string.lower(text2) then
			return text2
		end
	end
	return nil
end

function View2.Row(p, p2)
	local eventCurrency = p and p.EventCurrency
	return eventCurrency and eventCurrency[p2 and p2.DataStoreKey or "CHRISTMAS2026"] or {}
end

function View2.Balance(a, b): number
	return tonumber(View2.Row(a, b).Balance) or 0
end

function View2.HeaderLayout(data)
	local close = data.Window.X - data.CloseRight - 44
	local snowflakes = close - data.CloseGap - data.PillW
	local len = #View2.Tabs
	return { Close = close, Snowflakes = snowflakes, TabsEnd = data.TabsX + len * data.TabW + (len - 1) * data.TabGap }
end

function View2.PriceStyle(kind: string, value: number?)
	local text = View2.FormatInteger(value or 0)
	if kind == "Short" then
		return { Text = "NEED " .. text .. " MORE", Stroke = "Grey", Ink = "Short" }
	end
	if kind == "Snowflake" then
		return { Text = text, Stroke = "Ice", Ink = "Snow", Icon = true }
	end
	if kind == "ZBucks" then
		return { Text = text .. " Z$", Stroke = "ZStroke", Ink = "ZText" }
	end
	return {
		Text = kind == "Loading" and "" or text,
		Stroke = "Grey",
		Ink = "Grey",
		Bar = kind == "Loading",
	}
end

function View2.GateStyle(key: string)
	local dict = { Locked = "Locked", Affordable = "Snow", Short = "Short", Open = "Gold" }
	return {
		Stroke = assert(dict[key], "Unknown gate state"),
		Image = key == "Open" and "rbxassetid://12690727184" or "rbxassetid://1735936448",
	}
end
return View2