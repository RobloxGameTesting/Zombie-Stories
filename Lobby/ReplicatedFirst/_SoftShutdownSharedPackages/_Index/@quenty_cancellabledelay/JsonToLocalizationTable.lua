local LocalizationService = game:GetService("LocalizationService")
local HttpService = game:GetService("HttpService")
local RunService = game:GetService("RunService")

local JsonToLocalizationTable = {}

local function recurseAdd(localizationTable, kind: string, kind2, items)
	if kind2 ~= "" then
		kind2 ..= "."
	end

	for k, item in pairs(items) do
		local text = kind2 .. k
		if type(item) == "table" then
			recurseAdd(localizationTable, kind, text, item)
		elseif type(item) == "string" then
			local v = ""

			if kind == "en" then
				v = item
			end

			localizationTable:SetEntryValue(text, v, "", kind, item)
		else
			error("Bad type for value in '" .. text .. "'.")
		end
	end
end

function JsonToLocalizationTable.localeFromName(name)
	if name:sub(-5) == ".json" then
		return name:sub(1, #name - 5)
	end
	return name
end

function JsonToLocalizationTable.getOrCreateLocalizationTable()
	local generatedJSONTable = LocalizationService:FindFirstChild("GeneratedJSONTable")

	if not generatedJSONTable then
		generatedJSONTable = Instance.new("LocalizationTable")
		generatedJSONTable.Name = "GeneratedJSONTable"

		if RunService:IsRunning() then
			generatedJSONTable.Parent = LocalizationService
		end
	end

	return generatedJSONTable
end

function JsonToLocalizationTable.loadFolder(instance)
	local localizationTable = JsonToLocalizationTable.getOrCreateLocalizationTable()

	for _, descendant in pairs(instance:GetDescendants()) do
		if descendant:IsA("StringValue") then
			local localeFromName = JsonToLocalizationTable.localeFromName(descendant.Name)
			JsonToLocalizationTable.addJsonToTable(localizationTable, localeFromName, descendant.Value)
		elseif descendant:IsA("ModuleScript") then
			local localeFromName = JsonToLocalizationTable.localeFromName(descendant.Name)
			recurseAdd(localizationTable, localeFromName, "", require(descendant))
		end
	end
	return localizationTable
end

function JsonToLocalizationTable.toLocalizationTable(value, items)
	if typeof(value) == "Instance" then
		local folder = JsonToLocalizationTable.loadFolder(value)

		return folder
	elseif type(value) == "string" and type(items) == "table" then
		local tbl = JsonToLocalizationTable.loadTable(value, items)
		return tbl
	end
	error("Bad args")
end

function JsonToLocalizationTable.loadTable(value, items)
	local localizationTable = JsonToLocalizationTable.getOrCreateLocalizationTable()

	recurseAdd(localizationTable, value, "", items)

	return localizationTable
end

function JsonToLocalizationTable.addJsonToTable(localizationTable, localeFromName, json)
	local items = HttpService:JSONDecode(json)
	recurseAdd(localizationTable, localeFromName, "", items)
end

return JsonToLocalizationTable