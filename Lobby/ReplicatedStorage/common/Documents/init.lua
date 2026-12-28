local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ItemData = require(ReplicatedStorage.common:WaitForChild("ItemData"))

local Documents = {}

local object = setmetatable({}, { __mode = "k" })

Documents.ClientState = nil

Documents.Config = {
	Enabled = true,
	PickupPromptRange = 8,
	CollectMaxDistance = 24,
	PickupScale = 1,
}

function Documents.GetAssetRoot(): Instance?
	local documents = ReplicatedStorage.common:FindFirstChild("Documents")
	return documents and documents:FindFirstChild("Assets") or nil
end

Documents.Categories = {
	{ id = "LightZombies", name = "Light Zombies" },
	{ id = "HeavyZombies", name = "Heavy Zombies" },
	{ id = "HeavyPlusZombies", name = "Heavy+ Zombies" },
	{ id = "Personnel", name = "Personnel" },
	{ id = "PeopleOfInterest", name = "People of Interest" },
	{ id = "GroupsOfInterest", name = "Groups of Interest" },
	{ id = "Locations", name = "Locations" },
	{ id = "UMBRA", name = "UMBRA" },
}

Documents.LegacyIds = {
	Johnathan = "Boss",
	StorageWorker = "Guest7123",
}

Documents.Documents = {
	{
		id = "Slasher",
		category = "LightZombies",
		title = "SLASHER",
		unlock = {
			kind = "condition",
			check = "EnemyKilled",
			enemy = "Slasher",
			enemyModels = { "WH_Slasher" },
			hint = "Kill a Slasher",
		},
	},
	{
		id = "Charger",
		category = "LightZombies",
		title = "CHARGER",
		unlock = {
			kind = "condition",
			check = "EnemyKilled",
			enemy = "Charger",
			enemyModels = { "WH_Charger" },
			hint = "Kill a Charger",
		},
	},
	{
		id = "Beamer",
		category = "LightZombies",
		title = "BEAMER",
		unlock = {
			kind = "condition",
			check = "EnemyKilled",
			enemy = "Beamer",
			enemyModels = { "RobotBeamer", "WH_Beamer" },
			hint = "Kill a Beamer",
		},
	},
	{
		id = "TaintedSlasher",
		category = "LightZombies",
		title = "TAINTED SLASHER",
		unlock = {
			kind = "condition",
			check = "EnemyKilled",
			enemy = "TaintedSlasher",
			hint = "Kill a Tainted Slasher",
		},
	},
	{
		id = "PlasmaBeamer",
		category = "LightZombies",
		title = "PLASMA BEAMER",
		unlock = {
			kind = "condition",
			check = "EnemyKilled",
			enemy = "PlasmaBeamer",
			hint = "Kill a Plasma Beamer",
		},
	},
	{
		id = "SpectralHunter",
		category = "LightZombies",
		title = "SPECTRAL HUNTER",
		unlock = {
			kind = "condition",
			check = "EnemyKilled",
			enemy = "SpectralHunter",
			hint = "Kill a Spectral Hunter",
		},
	},
	{
		id = "Mortar",
		category = "LightZombies",
		title = "MORTAR",
		unlock = {
			kind = "condition",
			check = "EnemyKilled",
			enemy = "Mortar",
			hint = "Kill a Mortar",
		},
	},
	{
		id = "Smasher",
		category = "HeavyZombies",
		title = "SMASHER",
		unlock = {
			kind = "condition",
			check = "EnemyKilled",
			enemy = "Smasher",
			enemyModels = { "WH_Smasher" },
			hint = "Kill a Smasher",
		},
	},
	{
		id = "CyberneticSmasher",
		category = "HeavyZombies",
		title = "CYBERNETIC SMASHER",
		unlock = {
			kind = "condition",
			check = "EnemyKilled",
			enemy = "CyberneticSmasher",
			hint = "Kill a Cybernetic Smasher",
		},
	},
	{
		id = "SupremeSupersoldier",
		category = "HeavyPlusZombies",
		title = "SUPREME SUPER SOLDIER",
		unlock = {
			kind = "condition",
			check = "EnemyKilled",
			enemy = "SupremeSoldier",
			enemyModels = { "Supreme Super Soldier" },
			hint = "Kill a Supreme Super Soldier",
		},
	},
	{
		id = "VolatileIncarnation",
		category = "HeavyPlusZombies",
		title = "VOLATILE INCARNATION",
		unlock = {
			kind = "condition",
			check = "EnemyKilled",
			enemy = "VolatileIncarnation",
			hint = "Kill a Volatile Incarnation",
		},
	},
	{
		id = "Boss",
		category = "PeopleOfInterest",
		title = "BOSS",
		unlock = {
			kind = "worldPickup",
			storyId = "EXT",
			chapter = 4,
			cframe = CFrame.new(
				189.365829, -546.582642, -138.226028,
				0.912785411, 0, 0.408439487,
				0, 1, 0,
				-0.408439398, 0, 0.912785411
			),
			hint = "Find in Verboten Grounds",
		},
	},
	{
		id = "Guest7123",
		category = "PeopleOfInterest",
		title = "STORAGE WORKER 40923824",
		unlock = {
			kind = "worldPickup",
			storyId = "LGCY",
			chapter = 1,
			cframe = CFrame.new(206.599991, 186.866882, 83.3999939),
			hint = "Find in Contamination",
		},
	},
	{
		id = "BlitzResearchInc",
		category = "GroupsOfInterest",
		title = "BLITZ RESEARCH INC.",
		unlock = {
			kind = "condition",
			check = "SpecificChapterCompleted",
			storyId = "ZB:O",
			chapter = 1,
			hint = "Beat 2 Days Later on any difficulty",
		},
	},
	{
		id = "GeneticalResearchInstitute",
		category = "GroupsOfInterest",
		title = "GENETICAL RESEARCH INSTITUTE",
		unlock = {
			kind = "condition",
			check = "SpecificChapterCompleted",
			storyId = "LGCY",
			chapter = 1,
			hint = "Beat Contamination on any difficulty",
		},
	},
	{
		id = "H2Foundation",
		category = "GroupsOfInterest",
		title = "H2 FOUNDATION",
		unlock = {
			kind = "worldPickup",
			storyId = "ZB:O",
			chapter = 1,
			cframe = CFrame.new(
				97, 2265.47925, 248.099991,
				0.258819073, 0, -0.965925813,
				0, 1, 0,
				0.965925813, 0, 0.258819073
			),
			hint = "Find in 2 Days Later",
		},
	},
	{
		id = "BlackSnake",
		category = "GroupsOfInterest",
		title = "BLACK SNAKE",
		unlock = {
			kind = "condition",
			check = "SpecificChapterCompleted",
			storyId = "EXT",
			chapter = 4,
			hint = "Beat Verboten Grounds on any difficulty",
		},
	},
	{
		id = "PimilaLaboratories",
		category = "GroupsOfInterest",
		title = "PIMILA LABORATORIES",
		unlock = {
			kind = "condition",
			check = "SpecificChapterCompleted",
			storyId = "DEAH",
			chapter = 1,
			hint = "Beat Pimila Laboratories on any difficulty",
		},
	},
	{
		id = "UMBRA",
		category = "UMBRA",
		title = "UMBRA",
		unlock = {
			kind = "condition",
			check = "AnyChapterCompleted",
			hint = "Beat any chapter on any difficulty",
		},
	},
	{
		id = "Odysseus",
		category = "Locations",
		title = "THE ODYSSEUS",
		unlock = {
			kind = "worldPickup",
			storyId = "Lobby",
			chapter = nil,
			cframe = CFrame.new(
				-134.399994, 77.3422775, -6.69999695,
				0.906307757, 0, -0.42261827,
				0, 1, 0,
				0.42261827, 0, 0.906307757
			),
			hint = "Find on the Odysseus",
		},
	},
	{
		id = "Archivist",
		category = "Personnel",
		title = "ARCHIVIST",
		unlock = {
			kind = "condition",
			check = "CategoryUnlockCount",
			category = "GroupsOfInterest",
			count = 5,
			hint = "Obtain 5 different Groups of Interest documents",
		},
	},
	{
		id = "Assistant",
		category = "Personnel",
		title = "ASSISTANT",
		unlock = { kind = "locked", hint = "Unlock condition not yet assigned" },
	},
	{
		id = "Izumi",
		category = "Personnel",
		title = "OPERATOR IA-039",
		unlock = {
			kind = "condition",
			check = "DistinctWeaponSkinCount",
			count = 50,
			hint = "Own 50 different weapon skins",
		},
	},
	{
		id = "Quartermaster",
		category = "Personnel",
		title = "QUARTERMASTER",
		unlock = {
			kind = "condition",
			check = "CumulativeZBucksSpent",
			amount = 3000,
			hint = "Spend at least 3,000 Z$",
		},
	},
	{
		id = "Rangemaster",
		category = "Personnel",
		title = "RANGEMASTER",
		unlock = {
			kind = "condition",
			check = "HardPlusPerfectAccuracy",
			hint = "Finish a Hard or Nightmare chapter with 70% accuracy and at least 25 shots",
		},
	},
	{
		id = "Jenny",
		category = "Personnel",
		title = "OPERATOR JH-827",
		unlock = { kind = "locked", hint = "Unlock condition not yet assigned" },
	},
}

local function getTableValue(dict, key) -- 3 equivalent calls inferred from this helper
	if type(dict) ~= "table" then
		return nil
	end
	return dict[key] or dict[tostring(key)]
end

local function resultWasCompleted(list): boolean -- 2 equivalent calls inferred from this helper
	return type(list) == "table" and (tonumber(list[7]) or 0) > 0
end

local function statsChapterWasCompleted(p, storyId, chapter): boolean
	local stats = type(p) == "table" and p.Stats
	local tableValue = getTableValue(type(stats) == "table" and stats.Stories, storyId) -- inferred equivalent call
	local tableValue2 = getTableValue(tableValue, chapter) -- inferred equivalent call
	if type(tableValue2) ~= "table" then
		return false
	end

	for _, list in pairs(tableValue2) do
		if resultWasCompleted(list) then -- inferred equivalent call
			return true
		end
	end

	return false
end

local function chapterWasCompleted(p, storyId, chapter) -- 2 equivalent calls inferred from this helper
	local progression = type(p) == "table" and p.Progression
	local tableValue = tonumber(getTableValue(type(progression) == "table" and progression.Stories, storyId)) -- inferred equivalent call
	if tableValue and tableValue >= chapter then
		return true
	end

	return statsChapterWasCompleted(p, storyId, chapter)
end

local function hasCompletedChapter(p): boolean
	local progression = type(p) == "table" and p.Progression
	local stories = type(progression) == "table" and progression.Stories
	if type(stories) == "table" then
		for _, story in pairs(stories) do
			if (tonumber(story) or 0) >= 1 then
				return true
			end
		end
	end

	local stats = type(p) == "table" and p.Stats
	local statsStories = type(stats) == "table" and stats.Stories
	if type(statsStories) ~= "table" then
		return false
	end

	for _, story in pairs(statsStories) do
		if type(story) == "table" then
			for _, v in pairs(story) do
				if type(v) == "table" then
					for _, list in pairs(v) do
						if resultWasCompleted(list) then -- inferred equivalent call
							return true
						end
					end
				end
			end
		end
	end

	return false
end

local function getUnlocked(p) -- 4 equivalent calls inferred from this helper
	local documents = type(p) == "table" and p.Documents
	return type(documents) == "table" and type(documents.Unlocked) == "table" and documents.Unlocked or {}
end

local function categoryUnlockCount(p, category)
	local unlocked = getUnlocked(p) -- inferred equivalent call
	local count = 0
	for _, document in ipairs(Documents.Documents) do
		if document.category == category and unlocked[document.id] then
			count += 1
		end
	end
	return count
end

local function distinctWeaponSkinCount(p)
	local inventory = type(p) == "table" and p.Inventory
	if type(inventory) ~= "table" then
		return 0
	end

	local now = os.clock()
	local entry = object[p]
	if entry and entry.inventory == inventory and now < entry.expiresAt then
		return entry.count
	end

	local itemIdSet = {}
	for _, v in pairs(inventory) do
		local itemId = type(v) == "table" and (v[1] or v.ItemId) or nil
		if itemId ~= nil then
			itemId = tostring(itemId)
			local item = ItemData.List[itemId]
			local baseWeaponId = item and item.BaseWeaponId
			if baseWeaponId ~= nil and tostring(baseWeaponId) ~= "" then
				itemIdSet[itemId] = true
			end
		end
	end

	local count = 0
	for _ in pairs(itemIdSet) do
		count += 1
	end
	object[p] = {
		inventory = inventory,
		count = count,
		expiresAt = now + 10,
	}
	return count
end

local function enemyWasKilled(p, enemy): boolean -- 2 equivalent calls inferred from this helper
	local stats = type(p) == "table" and p.Stats
	local uniqueAwards = type(stats) == "table" and stats.UniqueAwards
	local documentEnemyKills = type(uniqueAwards) == "table" and uniqueAwards.DocumentEnemyKills
	local documentEnemyKill = type(documentEnemyKills) == "table" and documentEnemyKills[enemy]
	return documentEnemyKill == true or (tonumber(documentEnemyKill) or 0) > 0
end

Documents.Checks = {
	AnyChapterCompleted = function(p)
		return hasCompletedChapter(p)
	end,
	SpecificChapterCompleted = function(p, p2)
		return chapterWasCompleted(p, p2.storyId, p2.chapter) -- inferred equivalent call
	end,
	CumulativeZBucksSpent = function(p, p2): boolean
		local stats = type(p) == "table" and p.Stats
		local overall = type(stats) == "table" and stats.Overall
		return (tonumber(type(overall) == "table" and overall.ZBucksSpent) or 0) >= p2.amount
	end,
	HardPlusPerfectAccuracy = function(p): boolean
		local stats = type(p) == "table" and p.Stats
		local uniqueAwards = type(stats) == "table" and stats.UniqueAwards
		return (tonumber(type(uniqueAwards) == "table" and uniqueAwards.HardPlusPerfectAccuracyAt) or 0) > 0
	end,
	CategoryUnlockCount = function(p, p2): boolean
		return categoryUnlockCount(p, p2.category) >= p2.count
	end,
	DistinctWeaponSkinCount = function(p, p2): boolean
		return distinctWeaponSkinCount(p) >= p2.count
	end,
	EnemyKilled = function(p, p2)
		return enemyWasKilled(p, p2.enemy) -- inferred equivalent call
	end,
}

local function matchesPlace(document, storyId, p): boolean -- 2 equivalent calls inferred from this helper
	local unlock = document.unlock
	if type(unlock) ~= "table" or unlock.kind ~= "worldPickup" or unlock.storyId ~= storyId then
		return false
	end
	if unlock.chapter == nil then
		return true
	end
	return tonumber(unlock.chapter) == tonumber(p)
end

function Documents.ResolveId(key: string)
	return Documents.LegacyIds[key] or key
end

local function normalizeEnemyName(text): string? -- 3 equivalent calls inferred from this helper
	if type(text) ~= "string" then
		return nil
	end

	local text2 = string.lower(text):gsub("[^%w]", "")
	return text2 ~= "" and text2 or nil
end

function Documents.ResolveEnemyKillName(...)
	for i = 1, select("#", ...) do
		local enemyName = normalizeEnemyName(select(i, ...)) -- inferred equivalent call
		if enemyName then
			for _, document in ipairs(Documents.Documents) do
				local unlock = document.unlock
				if type(unlock) == "table" and unlock.kind == "condition" and unlock.check == "EnemyKilled" then
					if normalizeEnemyName(unlock.enemy) == enemyName then -- inferred equivalent call
						return unlock.enemy
					elseif type(unlock.enemyModels) == "table" then
						for _, enemyModel in ipairs(unlock.enemyModels) do
							if normalizeEnemyName(enemyModel) == enemyName then -- inferred equivalent call
								return unlock.enemy
							end
						end
					end
				end
			end
		end
	end
	return nil
end

function Documents.GetById(p: string)
	local id = Documents.ResolveId(p)
	for _, document in ipairs(Documents.Documents) do
		if document.id == id then
			return document
		end
	end
	return nil
end

function Documents.GetCategory(category: string)
	for _, category2 in ipairs(Documents.Categories) do
		if category2.id == category then
			return category2
		end
	end
	return nil
end

function Documents.ByCategory(category: string)
	local documents = {}
	for _, document in ipairs(Documents.Documents) do
		if document.category == category then
			table.insert(documents, document)
		end
	end
	return documents
end

function Documents.Total()
	return #Documents.Documents
end

function Documents.PickupsForPlace(value: string?, p: number?)
	local documents = {}
	if type(value) ~= "string" or value == "" then
		return documents
	end
	for _, document in ipairs(Documents.Documents) do
		if matchesPlace(document, value, p) then -- inferred equivalent call
			table.insert(documents, document)
		end
	end
	return documents
end

local function mergeUnlockTimestamp(p, p2) -- 1 equivalent call inferred from this helper
	if p == nil then
		return p2
	end
	local number = tonumber(p)
	local number2 = tonumber(p2)
	if number and number > 0 and number2 and number2 > 0 then
		return math.min(number, number2)
	end
	return p
end

function Documents:MigrateDocumentData()
	if type(self) ~= "table" then
		return false
	end
	if type(self.Documents) ~= "table" then
		self.Documents = {}
	end
	local documents = self.Documents
	if type(documents.Unlocked) ~= "table" then
		documents.Unlocked = {}
	end
	if type(documents.Viewed) ~= "table" then
		documents.Viewed = {}
	end

	local flag = false
	for k, legacyId in pairs(Documents.LegacyIds) do
		local entry = documents.Unlocked[k]
		if entry ~= nil then
			documents.Unlocked[legacyId] = mergeUnlockTimestamp(documents.Unlocked[legacyId], entry) -- inferred equivalent call
			documents.Unlocked[k] = nil
			flag = true
		end
		if documents.Viewed[k] ~= nil then
			if documents.Viewed[legacyId] == nil then
				documents.Viewed[legacyId] = documents.Viewed[k]
			elseif documents.Viewed[k] == true then
				documents.Viewed[legacyId] = true
			end
			documents.Viewed[k] = nil
			flag = true
		end
	end
	return flag
end

function Documents.EvaluateConditions(p)
	local conditions = {}
	local unlocked = getUnlocked(p) -- inferred equivalent call
	for _, document in ipairs(Documents.Documents) do
		local unlock = document.unlock
		if type(unlock) == "table" and unlock.kind == "condition" and not unlocked[document.id] then
			local check = Documents.Checks[unlock.check]
			if type(check) == "function" then
				local success, result = pcall(check, p, unlock, document)
				if success and result == true then
					table.insert(conditions, document.id)
				elseif not success then
					warn(string.format("[Documents] Condition %s failed for %s: %s", unlock.check, document.id, result))
				end
			end
		end
	end

	return conditions
end

function Documents.GetConditionProgress(condition, p)
	local v = if type(p) == "table" then p else Documents.GetById(p)
	if not v then
		return nil
	end

	local unlock = v.unlock
	if type(unlock) ~= "table" then
		return { kind = "invalid", current = 0, required = 1, satisfied = false }
	elseif unlock.kind == "locked" then
		return { kind = "locked", current = 0, required = 1, satisfied = false }
	elseif unlock.kind == "worldPickup" then
		return {
			kind = "worldPickup",
			current = if getUnlocked(condition)[v.id] then 1 else 0, -- inferred equivalent call
			required = 1,
			satisfied = getUnlocked(condition)[v.id] ~= nil, -- inferred equivalent call
			placed = typeof(unlock.cframe) == "CFrame",
		}
	end
	if unlock.kind ~= "condition" then
		return { kind = tostring(unlock.kind), current = 0, required = 1, satisfied = false }
	end

	local current = 0
	local required = 1
	if unlock.check == "CumulativeZBucksSpent" then
		local stats = type(condition) == "table" and condition.Stats
		local overall = type(stats) == "table" and stats.Overall
		current = tonumber(type(overall) == "table" and overall.ZBucksSpent) or 0
		required = unlock.amount
	elseif unlock.check == "HardPlusPerfectAccuracy" then
		local stats = type(condition) == "table" and condition.Stats
		local uniqueAwards = type(stats) == "table" and stats.UniqueAwards
		if (tonumber(type(uniqueAwards) == "table" and uniqueAwards.HardPlusPerfectAccuracyAt) or 0) > 0 then
			current = 1
		else
			current = 0
		end
	elseif unlock.check == "CategoryUnlockCount" then
		current = categoryUnlockCount(condition, unlock.category)
		required = unlock.count
	elseif unlock.check == "DistinctWeaponSkinCount" then
		current = distinctWeaponSkinCount(condition)
		required = unlock.count
	elseif unlock.check == "SpecificChapterCompleted" then
		if chapterWasCompleted(condition, unlock.storyId, unlock.chapter) then -- inferred equivalent call
			current = 1
		else
			current = 0
		end
	elseif unlock.check == "AnyChapterCompleted" then
		current = if hasCompletedChapter(condition) then 1 else 0
	elseif unlock.check == "EnemyKilled" then
		if enemyWasKilled(condition, unlock.enemy) then -- inferred equivalent call
			current = 1
		else
			current = 0
		end
	end
	local check = Documents.Checks[unlock.check]
	local success = false
	local result = false
	if type(check) == "function" then
		success, result = pcall(check, condition, unlock, v)
	end
	return {
		kind = "condition",
		check = unlock.check,
		current = current,
		required = required,
		satisfied = success and result == true,
	}
end

local function validPositiveInteger(value): boolean -- 5 equivalent calls inferred from this helper
	return type(value) == "number" and value > 0 and value % 1 == 0
end

local function validateCondition(_, unlock): string?
	if type(unlock.check) ~= "string" or type(Documents.Checks[unlock.check]) ~= "function" then
		return "unknown condition check " .. tostring(unlock.check)
	elseif unlock.check == "CumulativeZBucksSpent" then
		if type(unlock.amount) ~= "number" or unlock.amount <= 0 then
			return "amount must be a positive number"
		end
	elseif unlock.check == "CategoryUnlockCount" then
		if not Documents.GetCategory(unlock.category) then
			return "category must name a registered category"
		elseif not validPositiveInteger(unlock.count) then -- inferred equivalent call
			return "count must be a positive integer"
		end
	elseif unlock.check == "DistinctWeaponSkinCount" then
		if not validPositiveInteger(unlock.count) then -- inferred equivalent call
			return "count must be a positive integer"
		end
	elseif unlock.check == "SpecificChapterCompleted" then
		if type(unlock.storyId) ~= "string" or unlock.storyId == "" then
			return "storyId must be a non-empty string"
		elseif not validPositiveInteger(unlock.chapter) then -- inferred equivalent call
			return "chapter must be a positive integer"
		end
	elseif unlock.check == "EnemyKilled" then
		if type(unlock.enemy) ~= "string" or unlock.enemy == "" then
			return "enemy must be a non-empty string"
		elseif unlock.enemyModels ~= nil then
			if type(unlock.enemyModels) ~= "table" or #unlock.enemyModels == 0 then
				return "enemyModels must be a non-empty array"
			end
			local count = 0
			for i, enemyModel in pairs(unlock.enemyModels) do
				count += 1
				if type(i) ~= "number" or i % 1 ~= 0 or i < 1 or i > #unlock.enemyModels then
					return "enemyModels must be an array"
				end
				if type(enemyModel) ~= "string" or enemyModel == "" then
					return "enemyModels must contain only non-empty strings"
				end
			end
			if count ~= #unlock.enemyModels then
				return "enemyModels must be an array"
			end
		end
	end
	return nil
end

function Documents.FindContent(document, instance)
	instance = instance or Documents.GetAssetRoot()
	local content = instance and instance:FindFirstChild("Content")
	local child = content and content:FindFirstChild(document.category)
	local moduleScript = child and child:FindFirstChild(document.id)
	return if moduleScript and moduleScript:IsA("ModuleScript") then moduleScript else nil
end

local object2 = setmetatable({}, { __mode = "k" })

function Documents.FindModel(document, instance)
	instance = instance or Documents.GetAssetRoot()
	if not instance or type(document) ~= "table" then
		return nil
	end
	local v = object2[instance]
	if not v then
		v = {}
		object2[instance] = v
	end
	if v[document.id] then
		return v[document.id]
	end

	local tablet = instance:FindFirstChild("Tablet")
	local screenTemplate = instance:FindFirstChild("ScreenTemplate")
	local content = Documents.FindContent(document, instance)
	if not (tablet and tablet:IsA("Model") and screenTemplate and screenTemplate:IsA("SurfaceGui") and content) then
		return nil
	end

	local success, result = pcall(function()
		return require(script.Screen).Build(screenTemplate, require(content))
	end)
	if not success then
		warn(string.format("[Documents] Could not build %s: %s", tostring(document.id), tostring(result)))
		return nil
	end

	local tabletClone = tablet:Clone()
	tabletClone.Name = "document" .. document.id
	result.Parent = tabletClone:FindFirstChild("screen")
	v[document.id] = tabletClone
	return tabletClone
end

function Documents.Audit(storyId: string?, p: number?, instance)
	local v = {
		duplicateIds = {},
		duplicateCategoryIds = {},
		invalidCategories = {},
		invalidConditions = {},
		invalidDocuments = {},
		impossibleConditions = {},
		missingPlacements = {},
		missingModels = {},
		missingSurfaceGuis = {},
	}
	local idSet = {}
	local idSet2 = {}
	local dict = {}

	for _, category in ipairs(Documents.Categories) do
		if idSet2[category.id] then
			table.insert(v.duplicateCategoryIds, category.id)
		end
		idSet2[category.id] = true
		dict[category.id] = 0
	end

	for _, document in ipairs(Documents.Documents) do
		if type(document.id) ~= "string" or document.id == "" then
			table.insert(v.invalidDocuments, "document with missing id")
		elseif idSet[document.id] then
			table.insert(v.duplicateIds, document.id)
		else
			idSet[document.id] = true
		end

		if Documents.GetCategory(document.category) then
			dict[document.category] += 1
		else
			table.insert(
				v.invalidCategories,
				string.format("%s: %s", tostring(document.id), tostring(document.category))
			)
		end

		local unlock = document.unlock
		if type(unlock) ~= "table" then
			table.insert(v.invalidDocuments, tostring(document.id) .. ": missing unlock definition")
		elseif unlock.kind == "condition" then
			local result = validateCondition(document, unlock)
			if result then
				table.insert(v.invalidConditions, string.format("%s: %s", document.id, result))
			end
		elseif unlock.kind == "worldPickup" then
			if type(unlock.storyId) ~= "string" or unlock.storyId == "" then
				table.insert(v.invalidDocuments, document.id .. ": pickup storyId is missing")
			elseif unlock.chapter ~= nil and not validPositiveInteger(unlock.chapter) then -- inferred equivalent call
				table.insert(v.invalidDocuments, document.id .. ": pickup chapter is invalid")
			end
			if (storyId == nil or matchesPlace(document, storyId, p)) and typeof(unlock.cframe) ~= "CFrame" then -- inferred equivalent call
				table.insert(v.missingPlacements, document.id)
			end
		elseif unlock.kind ~= "locked" then
			table.insert(v.invalidDocuments, document.id .. ": unknown unlock kind " .. tostring(unlock.kind))
		end

		if instance then
			local model = Documents.FindModel(document, instance)
			if not model then
				table.insert(
					v.missingModels,
					string.format("%s(Content/%s/%s)", document.id, tostring(document.category), document.id)
				)
			elseif not model:FindFirstChildWhichIsA("SurfaceGui", true) then
				table.insert(v.missingSurfaceGuis, document.id)
			end
		end
	end

	for _, document in ipairs(Documents.Documents) do
		local unlock = document.unlock
		if type(unlock) == "table" and unlock.kind == "condition" and unlock.check == "CategoryUnlockCount" then
			local v2 = dict[unlock.category] or 0
			if validPositiveInteger(unlock.count) and v2 < unlock.count then -- inferred equivalent call
				table.insert(
					v.impossibleConditions,
					string.format(
						"%s needs %d %s documents; %d registered",
						document.id,
						unlock.count,
						unlock.category,
						v2
					)
				)
			end
		end
	end

	for _, list in pairs(v) do
		table.sort(list)
	end
	return v
end

return Documents