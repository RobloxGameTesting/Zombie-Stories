local ReplicatedStorage = game:GetService("ReplicatedStorage")
local EventData = require(ReplicatedStorage.common.ZS_Shared.EventData)

local function week(): number
	local event = EventData.GetEvent("CHRISTMAS2026")
	local eventDayOffset_CHRISTMAS2026 = ReplicatedStorage:GetAttribute("EventDayOffset_CHRISTMAS2026") or 0
	local v
	if event then
		v = workspace:GetServerTimeNow() + eventDayOffset_CHRISTMAS2026 * 86400 - event.StartTimestamp
	else
		v = 0
	end
	return math.clamp(math.floor(v / 604800) + 1, 1, 4)
end

local list = {
	{
		Greetings = {
			"Ho ho ho! There’s my favorite operator.",
			"Merry Christmas! Mind the beard, it bites. Kidding.",
			"You’ve been good this year. Mostly. I checked.",
			"Watch your step on the runway. The reindeer left something out there.",
		},
		Roll = "Reach on in. Half the time I don’t know what’s coming out either.",
		Naughty = "Hand over a skin that’s on my list and I’ll put in a good word with the sack.",
		Question = "How was the flight?",
		Story = {
			"Bumpy! We came in low over Wild Holiday and one of the locals got hold of my sleeve.",
			"Just a scratch. Nothing a cup of cocoa won’t fix.",
		},
	},
	{
		Greetings = {
			"Ho ho… excuse me. Ho! It’s only a cough.",
			"Is it warm in here? It feels very warm in here.",
			"I ate all of your cookies. Then I ate the plate. Long night.",
			"The reindeer won’t come near me today. Moody things.",
		},
		Roll = "Go on, take something. The sack’s lighter than I remember.",
		Naughty = "Skins on the list, please. Reading it gives me a headache, so be quick.",
		Question = "That’s a nasty cough.",
		Story = {
			"It’s the altitude. The scratch is fine too. It’s gone a bit green, like holly. Very festive.",
			"I’ve never missed a Christmas. I won’t start with this one.",
		},
	},
	{
		Greetings = {
			"Ho. Ho. Sorry, I lost count.",
			"You smell nice. Like a roast.",
			"I knew all eight of their names. The reindeer. I knew them this morning.",
			"Don’t mind the glove. It’s nearly stopped itching.",
		},
		Roll = "Take it. Not too close to the hand.",
		Naughty = "The list got longer last night. I don’t remember writing it.",
		Question = "What happened to your arm?",
		Story = {
			"Your medic asked to see it. I said no. I was quite loud about it.",
			"Keep your distance tonight. Just for tonight.",
		},
	},
	{
		Greetings = {
			"Hhho. Hhho.",
			"Is it still Christmas? It must be. I’m still hungry.",
			"So many names. So many warm little houses.",
			"Oh. It’s you. Stand where I can see you.",
		},
		Roll = "Take what you want from the sack. Quickly, please.",
		Naughty = "Everyone’s on the list now.",
		Question = "Nick? Are you still in there?",
		Story = {
			"Most of the time.",
			"If I stop telling jokes, don’t wait for me to start again.",
			"You’ve got a steady hand. Keep it that way.",
		},
	},
}

local function line(key, key2) -- 3 equivalent calls inferred from this helper
	return function()
		local entry = list[week()][key]
		return if key2 then entry[key2] else entry
	end
end

local greetings = {}
for i = 1, #list[1].Greetings do
	greetings[i] = line("Greetings", i) -- inferred equivalent call
end

local list2 = {
	{ { "Laugh", 1 }, { "Chuckle", 1 } },
	{ { "Laugh", 0.95 }, { "Chuckle", 0.93 } },
	{ { "WearyLaugh", 1 } },
	{ { "WearyLaugh", 0.82 } },
}
local function laugh()
	local item = list2[week()]
	return table.unpack(item[math.random(#item)])
end

local options = {
	{ text = "What’s in the sack?", action = { kind = "goto", node = "roll" } },
	{ text = "Show me the Naughty List.", action = { kind = "goto", node = "naughty" } },
}

local nodes = {
	root = { lines = { greetings[1] }, options = options, animation = "rig:Greet" },
	roll = {
		lines = { line("Roll") }, -- inferred equivalent call
		completionAction = { kind = "invoke", handler = "OpenChristmasEvent", args = { tab = "Roll" } },
	},
	naughty = {
		lines = { line("Naughty") }, -- inferred equivalent call
		completionAction = { kind = "invoke", handler = "OpenChristmasEvent", args = { tab = "Naughty" } },
	},
	anythingElse = {
		lines = {
			function(): string
				return week() < 4 and "Now, what can I get you?" or "Was there something else?"
			end,
		},
		options = { options[1], options[2] },
	},
}
for k, item in list do
	table.insert(options, {
		text = item.Question,
		action = { kind = "goto", node = "story" .. k },
		condition = function(): boolean
			return week() == k
		end,
	})
	nodes["story" .. k] = {
		lines = item.Story,
		completionAction = { kind = "goto", node = "anythingElse" },
	}
end

return {
	id = "SaintNick",
	speaker = "SAINT NICK",
	root = "root",
	interactRange = 9,
	leaveRange = 15,
	greetings = greetings,
	laugh = laugh,
	nodes = nodes,
}