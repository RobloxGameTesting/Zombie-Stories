local Parser = {}
local dict = { lt = "<", gt = ">", amp = "&", quot = '"', apos = "'" }
local statesBySource = {}
local sources = {}
local sum = 0

local function freeze(state)
	for _, item in pairs(state) do
		if type(item) == "table" and not table.isfrozen(item) then
			freeze(item)
		end
	end
	return table.freeze(state)
end

function Parser.Escape(text): string
	assert(type(text) == "string", "Expected string")
	return (text:gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;"):gsub('"', "&quot;"):gsub("'", "&apos;"))
end

function Parser.Parse(source)
	assert(type(source) == "string", "Expected string")
	assert(#source <= 65536, "RichText source exceeds 64 KiB")
	if statesBySource[source] then
		return statesBySource[source]
	end
	local state = { Source = source, Tokens = {}, Units = {}, Diagnostics = {}, FallbackText = "" }
	local texts = {}
	local function diagnostic(message, start, finish) -- 4 equivalent calls inferred from this helper
		if #state.Diagnostics < 32 then
			table.insert(state.Diagnostics, { Message = message, Start = start, Finish = finish })
		end
	end
	local function decode(text, start): string -- 4 equivalent calls inferred from this helper
		return (text:gsub("&([%w#]+);", function(key)
			if dict[key] then
				return dict[key]
			end
			diagnostic("Unknown entity: &" .. key .. ";", start, start + #text - 1) -- inferred equivalent call
			return "&" .. key .. ";"
		end))
	end

	local function sanitize(text, p): (string, number)
		local v, v2 = utf8.len(text)
		while not v do
			diagnostic("Invalid UTF-8 byte replaced", p + v2 - 1, p + v2 - 1) -- inferred equivalent call
			text = text:sub(1, v2 - 1) .. utf8.char(65533) .. text:sub(v2 + 1)
			v, v2 = utf8.len(text)
		end
		return text:gsub("\r\n", "\n"):gsub("\r", "\n")
	end
	local function emit(kind: string, text, tooltip, start, finish)
		text = sanitize(text, start)

		local token = {
			Kind = kind,
			Text = text,
			Tooltip = tooltip,
			Start = start,
			Finish = finish,
			Id = #state.Tokens + 1,
		}
		table.insert(state.Tokens, token)
		local function unit(text)
			local unit2 = {
				Id = #state.Units + 1,
				TokenId = token.Id,
				Kind = kind,
				Text = text,
				Tooltip = tooltip,
				Start = start,
				Finish = finish,
				Punctuation = kind == "Text" and text:match("^[%.,!%?;:]$") ~= nil,
			}
			table.insert(state.Units, unit2)
		end
		if kind == "Text" then
			for k, last in utf8.graphemes(text) do
				unit(text:sub(k, last))
			end
			table.insert(texts, text)
		else
			unit(text)
			table.insert(texts, "[" .. text .. "]")
		end
	end
	local function literal(text, start, finish) -- 4 equivalent calls inferred from this helper
		emit("Text", decode(text, start), nil, start, finish) -- inferred equivalent call
	end
	local function tagEnd(x): number?
		local lastChar
		for i = x + 1, #source do
			local char = source:sub(i, i)
			if lastChar then
				if char == lastChar then
					lastChar = nil
				end
			elseif char == '"' or char == "'" then
				lastChar = char
			elseif char == ">" then
				return i
			elseif char == "<" then
				return nil
			end
		end
		return nil
	end
	local function attributes(text)
		local texts = {}
		local pos = 1
		while pos <= #text do
			local text2 = text:sub(pos)
			if text2:match("^%s*$") then
				break
			end
			local _, finish, match, match2 = text2:find("^%s+([%a_][%w_]*)%s*=%s*(['\"])")
			if not finish then
				return nil
			end
			local result = text2:find(match2, finish + 1, true)
			if not result or texts[match] ~= nil then
				return nil
			end
			texts[match] = text2:sub(finish + 1, result - 1)
			pos += result
		end
		return texts
	end
	local v, maxValue = 1, 1
	while v <= #source do
		if source:sub(v, v) ~= "<" or not source:sub(v + 1):match("^/?[%a]") then
			v += 1
		else
			if v > maxValue then
				literal(source:sub(maxValue, v - 1), maxValue, v - 1) -- inferred equivalent call
			end
			local v2 = tagEnd(v)
			if not v2 then
				diagnostic("Unterminated markup", v, v) -- inferred equivalent call
				literal("<", v, v) -- inferred equivalent call
				v += 1
			else
				local text = source:sub(v + 1, v2 - 1)
				local match, match2 = text:match("^([%a]+)(.*)$")
				local v3 = match2 and match2:match("/%s*$") ~= nil
				if v3 then
					match2 = match2:gsub("/%s*$", "")
				end
				local texts2 = match2 and attributes(match2)
				local isText = texts2 ~= nil
					and (
						match == "Text"
						or match == "Control"
						or match == "Icon"
						or match == "Status"
						or match == "stat"
					)
				if isText then
					for k in pairs(texts2) do
						if k == "tooltip" then
							continue
						end
						local text2 = match == "Control" and "action"
							or (match == "Icon" or match == "stat") and "name"
							or match == "Status" and "effect"
							or ""
						if k ~= text2 then
							isText = false
						end
					end
				end
				local text2
				if isText and match ~= "Text" then
					text2 = texts2[match == "Control" and "action" or match == "Status" and "effect" or "name"]
					isText = v3 and text2 ~= nil and text2:match("%S") ~= nil
				elseif isText then
					isText = not v3
				end
				local start, finish
				if isText and match == "Text" then
					start, finish = source:find("</Text%s*>", v2 + 1)
					isText = start ~= nil
					if isText and source:sub(v2 + 1, start - 1):find("<[/]?[%a]") then
						v2 = finish
						isText = false
					end
				end
				if isText then
					local tooltip = if texts2.tooltip ~= nil then sanitize(decode(texts2.tooltip, v), v) else nil -- inferred equivalent call
					if match == "Text" then
						emit("Text", decode(source:sub(v2 + 1, start - 1), v2 + 1), tooltip, v, finish) -- inferred equivalent call
						v2 = finish
					else
						emit(match == "stat" and "Stat" or match, decode(text2, v), tooltip, v, v2) -- inferred equivalent call
					end
				else
					diagnostic("Unknown or malformed markup preserved", v, v2) -- inferred equivalent call

					literal(source:sub(v, v2), v, v2) -- inferred equivalent call
				end
				v = v2 + 1
			end
			maxValue = v
		end
	end
	if maxValue <= #source then
		literal(source:sub(maxValue), maxValue, #source) -- inferred equivalent call
	end
	state.FallbackText = table.concat(texts)
	state.UnitCount = #state.Units
	freeze(state)
	while #sources >= 64 or sum + #source > 262144 do
		local v2 = table.remove(sources, 1)
		if not v2 then
			break
		end
		statesBySource[v2] = nil
		sum -= #v2
	end
	statesBySource[source] = state
	table.insert(sources, source)
	sum += #source
	return state
end
return table.freeze(Parser)