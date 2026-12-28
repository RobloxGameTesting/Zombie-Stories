local PermissionsHandler = {}
local RunService = game:GetService("RunService")

local byName = {
	AlexRoguer = 100,
	ExpressSurvival = 100,
	Huskrri = 100,
	Seanjacksepticeyem = 100,
	UmutShowTM = 100,
}

PermissionsHandler.Tiers = {
	Developer = { Rank = 250, TestUniverse = false },
	TesterDeveloper = { Rank = 250, TestUniverse = true },
	TesterAdmin = { Rank = 201, TestUniverse = true },
	Admin = { Rank = 201, TestUniverse = false },
	Moderator = { Rank = 200, TestUniverse = false },
	EventManager = { Rank = 100, TestUniverse = false },
	TesterEventManager = { Rank = 100, TestUniverse = true },
	Tester = { Rank = 250, TestUniverse = true },
	Utility = { Rank = 200, TestUniverse = true },
	Everyone = { Rank = 0, TestUniverse = false },
}

PermissionsHandler.CommandTier = {
	deahch2athena = "Tester",
	deahch2boss = "Tester",
	deahch2cards = "Tester",
	deahch2check = "Tester",
	deahch2arena11 = "Tester",
	deahch2arena12 = "Tester",
	deahch2arena = "Tester",
	deahch2arena13 = "Tester",
	deahch2arena14 = "Tester",
	deahch2arena1516 = "Tester",
	deahch2amplifier = "Tester",
	deahch2doors = "Tester",
	deahch2goto = "Tester",
	deahch2gatling = "Tester",
	deahch2guardian = "Tester",
	deahcompanions = "Tester",
	deahinteract = "Tester",
	deahch2nuisance = "Tester",
	deahch2rnd = "Tester",
	deahch2windows = "Tester",

	objecthpmode = "Tester",
	xmasclose = "Tester",
	xmasopen = "Tester",
	xmaspathfocus = "Tester",
	xmasslots = "Tester",

	arcadestart = "Developer",
	compensatestarterpack = "Developer",
	customconfig = "Developer",
	fetch = "Developer",
	gotofixedfloor = "Developer",
	heatmap = "Developer",
	heatmapclear = "Developer",
	heatmapflush = "Developer",
	heatmappaths = "Developer",
	hw26eventitems = "Developer",
	openpassed = "Developer",
	simulatexpgain = "Developer",
	swarmstage = "Developer",
	testbuy = "Developer",
	whattack = "Developer",
	whgift = "Developer",
	whstage = "Developer",
	xmaspathstage = "Developer",
	xmaspills = "Developer",

	additem = "TesterDeveloper",
	addsecondwinddamage = "TesterDeveloper",
	addzbucks = "TesterDeveloper",
	badgestage = "TesterDeveloper",
	completefloor = "TesterDeveloper",
	dailyreward = "TesterDeveloper",
	deahch2fall = "TesterDeveloper",
	documents = "TesterDeveloper",
	dualmac10 = "TesterDeveloper",
	eventbuy = "TesterDeveloper",
	eventdroptoday = "TesterDeveloper",
	eventforce = "TesterDeveloper",
	eventgive = "TesterDeveloper",
	eventrank = "TesterDeveloper",
	eventsetday = "TesterDeveloper",
	eventspawndrop = "TesterDeveloper",
	feedtest = "TesterDeveloper",
	finishstory = "TesterDeveloper",
	flyers = "TesterDeveloper",
	flyertest = "TesterDeveloper",
	frameworktest = "TesterDeveloper",
	gift = "TesterDeveloper",
	giveallitems = "TesterDeveloper",
	giveallskills = "TesterDeveloper",
	giveskillxp = "TesterDeveloper",
	hw26buy = "TesterDeveloper",
	hw26droptoday = "TesterDeveloper",
	hw26forceevent = "TesterDeveloper",
	hw26give = "TesterDeveloper",
	hw26givezbucks = "TesterDeveloper",
	hw26minigun = "TesterDeveloper",
	hw26rank = "TesterDeveloper",
	hw26setday = "TesterDeveloper",
	hw26spawndrop = "TesterDeveloper",
	lobbyperf = "TesterDeveloper",
	lobbyuistage = "TesterDeveloper",
	matchrejoin = "TesterDeveloper",
	printrunorder = "TesterDeveloper",
	removeitem = "TesterDeveloper",
	replayintro = "TesterDeveloper",
	setdepth = "TesterDeveloper",
	setnextfloor = "TesterDeveloper",
	setstorystate = "TesterDeveloper",
	setzbucks = "TesterDeveloper",
	showinventory = "TesterDeveloper",
	showtradelog = "TesterDeveloper",
	spawnflyer = "TesterDeveloper",
	spawnlivinghive = "TesterDeveloper",
	tg26floors = "TesterDeveloper",
	xmaschallenge = "TesterDeveloper",
	xmasclear = "TesterDeveloper",
	xmasintro = "TesterDeveloper",
	xmasnaughty = "TesterDeveloper",
	xmaspathreset = "TesterDeveloper",
	xmaspathset = "TesterDeveloper",
	xmaspathunlock = "TesterDeveloper",
	xmasrig = "TesterDeveloper",
	xmasroll = "TesterDeveloper",
	xmasshopfail = "TesterDeveloper",
	xmasshopreset = "TesterDeveloper",
	xmaszbucks = "TesterDeveloper",
	ztspawnenemy = "TesterDeveloper",

	["goto-place"] = "TesterAdmin",
	respawn = "TesterAdmin",
	teleport = "TesterAdmin",

	cardvote = "TesterEventManager",
	extract = "TesterEventManager",
	pausespawns = "TesterEventManager",
	setbonus = "TesterEventManager",
	setboon = "TesterEventManager",
	setboss = "TesterEventManager",
	setcurse = "TesterEventManager",
	setloadout = "TesterEventManager",
	setround = "TesterEventManager",
	setterror = "TesterEventManager",
	terrorchance = "TesterEventManager",

	deahch2stage = "Tester",
	deahch2dialogue = "Tester",
	setdifficulty = "Tester",
	tutorialgate = "Tester",
	meleedebug = "Tester",
	indevenemy = "Tester",
	blink = "Tester",
	director = "Tester",
	fillfocus = "Tester",
	["get-player-place-instance"] = "Tester",
	godmode = "Tester",
	grapple = "Tester",
	hidenodes = "Tester",
	hurt = "Tester",
	hw26state = "Tester",
	eventstate = "Tester",
	invisible = "EventManager",
	killallnpc = "Tester",
	loadcheckpoint = "Tester",
	loadlastcheckpoint = "Tester",
	npcxray = "Tester",
	overridewalkspeed = "Tester",
	playermorph = "Tester",
	position = "Tester",
	shownodes = "Tester",
	rejoinvip = "Tester",
	sethealth = "Tester",
	setmag = "Tester",
	showmaptriggers = "Tester",
	thru = "Tester",
	uptime = "Tester",
	version = "Tester",

	alias = "Utility",
	bind = "Utility",
	clear = "Utility",
	converttimestamp = "Utility",
	echo = "Utility",
	edit = "Utility",
	history = "Utility",
	hover = "Utility",
	["json-array-decode"] = "Utility",
	["json-array-encode"] = "Utility",
	len = "Utility",
	math = "Utility",
	pick = "Utility",
	rand = "Utility",
	replace = "Utility",
	resolve = "Utility",
	run = "Utility",
	["run-lines"] = "Utility",
	runif = "Utility",
	unbind = "Utility",
	var = "Utility",
	["var="] = "Utility",

	checkban = "Moderator",
	globalban = "Moderator",
	kick = "EventManager",
	localban = "Moderator",
	mute = "Moderator",
	unban = "Moderator",
	unmute = "Moderator",

	announce = "Admin",
	globalannounce = "Admin",

	createparty = "EventManager",
	maxplayers = "EventManager",
	rename = "EventManager",

	help = "Everyone",
}

local byKind = {
	DefaultAdmin = 201,
	DefaultDebug = 250,
	DefaultUtil = 200,
	UserAlias = 200,
	Ingame = 250,
	Items = 250,
	Lobby = 250,
	Moderation = 200,
	Announcements = 201,
	EventManager = 100,
	Progression = 250,
	Debug = 250,
	Help = 0,
}

local object = setmetatable({}, { __mode = "k" })
local object2 = setmetatable({}, { __mode = "k" })

local function getOverride(key) -- 2 equivalent calls inferred from this helper
	return if RunService:IsStudio() then object2[key] else nil
end

local function environment(p) -- 2 equivalent calls inferred from this helper
	local override = getOverride(p) -- inferred equivalent call
	if override then
		return override.Environment
	end
	if RunService:IsStudio() then
		return "Studio"
	end
	return game.GameId == 1970013852 and "TestUniverse" or "Live"
end

function PermissionsHandler.GetEnvironment(p)
	return environment(p) -- inferred equivalent call
end

function PermissionsHandler:GetRank(player)
	local override = getOverride(player) -- inferred equivalent call
	if override then
		return override.Rank
	end
	if not player then
		return 0
	end
	if object[player] ~= nil then
		return object[player]
	end
	local v = byName[player.Name]
	if v == nil then
		local success, result = pcall(function()
			return player:GetRankInGroup(3532462)
		end)
		if not success then
			return 0
		end
		v = result
	end
	object[player] = v
	return v
end

function PermissionsHandler.SetTestOverride(key, environment2)
	assert(RunService:IsStudio(), "Permission overrides require Studio")
	if environment2 ~= nil then
		assert(
			type(environment2.Rank) == "number"
				and environment2.Rank >= 0
				and environment2.Rank <= 255
				and environment2.Rank % 1 == 0,
			"Expected group rank 0-255"
		)

		assert(
			environment2.Environment == "Studio"
				or environment2.Environment == "TestUniverse"
				or environment2.Environment == "Live",
			"Invalid environment"
		)

		environment2 = table.clone(environment2)
	end
	object2[key] = environment2
end

function PermissionsHandler.GetCommandTier(text, p)
	text = p or text
	return if type(text) == "string" then PermissionsHandler.CommandTier[string.lower(text)] else nil
end

function PermissionsHandler.GetCommandRank(p, p2)
	local commandTier = PermissionsHandler.GetCommandTier(p2 or p)
	return if commandTier then PermissionsHandler.Tiers[commandTier].Rank else nil
end

local function passes(object, p) -- 3 equivalent calls inferred from this helper
	local environment2 = environment(object) -- inferred equivalent call
	return environment2 == "Studio"
		or PermissionsHandler:GetRank(object) >= p.Rank
		or environment2 == "TestUniverse" and p.TestUniverse
end

function PermissionsHandler:CanRun(executor, name)
	local commandTier = PermissionsHandler.GetCommandTier(name)
	return commandTier ~= nil and passes(executor, PermissionsHandler.Tiers[commandTier]) -- inferred equivalent call
end

function PermissionsHandler:CanRunContext(data)
	return data.Group == "UserAlias" or self:CanRun(data.Executor, data.Name)
end

function PermissionsHandler:IsDeveloper(object)
	return passes(object, PermissionsHandler.Tiers.TesterDeveloper) -- inferred equivalent call
end

function PermissionsHandler:GetRequiredRank(kind)
	return byKind[kind] or 254
end

function PermissionsHandler:HasCommand(object, kind)
	return passes(object, { -- inferred equivalent call
		Rank = self:GetRequiredRank(kind),
		TestUniverse = kind == "DefaultUtil" or kind == "UserAlias",
	})
end

return PermissionsHandler