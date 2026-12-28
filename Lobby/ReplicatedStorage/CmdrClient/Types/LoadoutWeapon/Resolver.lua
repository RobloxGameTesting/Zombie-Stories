local Resolver = {}

Resolver.LoadoutSlots = { Primary = true, Secondary = true, Melee = true }
Resolver.MaxAutocomplete = 50

local function trim(text: string): string -- 1 equivalent call inferred from this helper
	return (text:gsub("^%s+", ""):gsub("%s+$", ""))
end

function Resolver.Candidates(items)
	local result = {}

	for _, item in items do
		if
			type(item) == "table"
			and item.Id ~= nil
			and type(item.Name) == "string"
			and Resolver.LoadoutSlots[item.Slot]
		then
			table.insert(result, { Id = tostring(item.Id), Name = item.Name, Slot = item.Slot })
		end
	end
	table.sort(result, function(a, b): boolean
		local id = tonumber(a.Id)
		local id2 = tonumber(b.Id)
		if id and id2 and id ~= id2 then
			return id < id2
		end
		return a.Id < b.Id
	end)
	return result
end

function Resolver.Resolve(items, value: string)
	local text = trim(value or "") -- inferred equivalent call
	local state = { Text = text, Matches = {}, Exact = false }
	if text == "" then
		for _, item in items do
			table.insert(state.Matches, item)
		end
		return state
	end

	local id = text:match("^#?(%d+)$")
	if id then
		for _, item in items do
			if item.Id == id then
				state.Matches = { item }
				state.Exact = true
				return state
			end
		end
	end

	local text2 = text:lower()
	local matches = {}
	local list = {}
	local list2 = {}
	for _, item in items do
		local name = item.Name:lower()
		if name == text2 then
			table.insert(matches, item)
		elseif name:sub(1, #text2) == text2 then
			table.insert(list, item)
		elseif name:find(text2, 1, true) then
			table.insert(list2, item)
		end
	end
	if #matches > 0 then
		state.Matches = matches
		state.Exact = true
		return state
	end
	for _, item in list do
		table.insert(state.Matches, item)
	end
	for _, item in list2 do
		table.insert(state.Matches, item)
	end
	return state
end

local function describe(matches, p: number): string
	local texts = {}
	for i = 1, math.min(#matches, p) do
		table.insert(texts, string.format("%s (%s)", matches[i].Name, matches[i].Id))
	end
	if p < #matches then
		table.insert(texts, string.format("+%d more", #matches - p))
	end
	return table.concat(texts, ", ")
end

function Resolver.Validate(value)
	if value.Text == "" then
		return false, "Enter a weapon name or item ID."
	end
	if #value.Matches == 0 then
		return false, string.format('No weapon named or numbered "%s".', value.Text)
	end
	if #value.Matches > 1 then
		return false, string.format(
			'"%s" matches %d weapons: %s. Use the full name or the item ID.',
			value.Text,
			#value.Matches,
			describe(value.Matches, 5)
		)
	end
	return true
end

function Resolver.Autocomplete(p)
	local names = {}
	for i = 1, math.min(#p.Matches, Resolver.MaxAutocomplete) do
		table.insert(names, p.Matches[i].Name)
	end
	return names
end

function Resolver.Parse(p)
	return p.Matches[1].Id
end

return Resolver