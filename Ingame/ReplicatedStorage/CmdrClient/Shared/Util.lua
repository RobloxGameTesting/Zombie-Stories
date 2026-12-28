-- 39 of 39 functions are the same as in cmdr 1.12.0 (evaera/Cmdr, MIT) and take their names from there

local TextService = game:GetService("TextService")

local Util = {}

function Util.MakeDictionary(array)
	local dictionary = {}

	for i = 1, #array do
		dictionary[array[i]] = true
	end

	return dictionary
end

function Util.DictionaryKeys(dict)
	local keys = {}

	for key in pairs(dict) do
		table.insert(keys, key)
	end

	return keys
end

local function transformInstanceSet(instances) -- 2 equivalent calls inferred from this helper
	local names = {}

	for i = 1, #instances do
		names[i] = instances[i].Name
	end

	return names, instances
end

function Util.MakeFuzzyFinder(setOrContainer)
	local names
	local instances = {}

	if typeof(setOrContainer) == "Enum" then
		setOrContainer = setOrContainer:GetEnumItems()
	end

	if typeof(setOrContainer) == "Instance" then
		names, instances = transformInstanceSet(setOrContainer:GetChildren()) -- inferred equivalent call
	elseif typeof(setOrContainer) == "table" then
		if
			typeof(setOrContainer[1]) == "Instance"
			or typeof(setOrContainer[1]) == "EnumItem"
			or typeof(setOrContainer[1]) == "table" and typeof(setOrContainer[1].Name) == "string"
		then
			names, instances = transformInstanceSet(setOrContainer) -- inferred equivalent call
		elseif type(setOrContainer[1]) == "string" then
			names = setOrContainer
		elseif setOrContainer[1] ~= nil then
			error("MakeFuzzyFinder only accepts tables of instances or strings.")
		else
			names = {}
		end
	else
		error("MakeFuzzyFinder only accepts a table, Enum, or Instance.")
	end

	return function(text, returnFirst)
		local results = {}

		for i, name in pairs(names) do
			local value = instances and instances[i] or name

			if name:lower() == text:lower() then
				if returnFirst then
					return value
				end
				table.insert(results, 1, value)
			elseif name:lower():find(text:lower(), 1, true) then
				results[#results + 1] = value
			end
		end

		if returnFirst then
			return results[1]
		end

		return results
	end
end

function Util.GetNames(instances)
	local names = {}

	for i = 1, #instances do
		names[i] = instances[i].Name or tostring(instances[i])
	end

	return names
end

function Util.SplitStringSimple(inputstr, sep)
	if sep == nil then
		sep = "%s"
	end
	local strs = {}
	local i = 1
	for str in string.gmatch(inputstr, "([^" .. sep .. "]+)") do
		strs[i] = str
		i += 1
	end
	return strs
end

local function charCode(code): string
	return utf8.char(tonumber(code, 16))
end

function Util.ParseEscapeSequences(text): (string, number)
	return text:gsub("\\(.)", { t = "\t", n = "\n" }):gsub("\\u(%x%x%x%x)", charCode)
		:gsub("\\x(%x%x)", charCode)
end

function Util.EncodeEscapedOperator(text, op): (string, number)
	local first = op:sub(1, 1)
	local escapedOp = op:gsub(".", "%%%1")
	return text:gsub("(" .. ("%" .. first) .. "+)(" .. escapedOp .. ")", function(esc, op)
		return (esc:sub(1, #esc - 1) .. op):gsub(".", function(char)
			return "\\u" .. string.format("%04x", string.byte(char), 16)
		end)
	end)
end

local OPERATORS = { "&&", "||", ";" }
function Util.EncodeEscapedOperators(text)
	for _, operator in ipairs(OPERATORS) do
		text = Util.EncodeEscapedOperator(text, operator)
	end

	return text
end

local function encodeControlChars(text): string -- 1 equivalent call inferred from this helper
	return (text:gsub("\\\\", "___!CMDR_ESCAPE!___")
		:gsub('\\"', "___!CMDR_QUOTE!___")
		:gsub("\\'", "___!CMDR_SQUOTE!___")
		:gsub("\\\n", "___!CMDR_NL!___"))
end

local function decodeControlChars(text): string -- 2 equivalent calls inferred from this helper
	return (text:gsub("___!CMDR_ESCAPE!___", "\\")
		:gsub("___!CMDR_QUOTE!___", '"')
		:gsub("___!CMDR_NL!___", "\n"))
end

function Util.SplitString(text, max)
	text = encodeControlChars(text) -- inferred equivalent call
	max = max or math.huge
	local controlChars = {}

	local buf, quoted
	for str in text:gmatch("[^ ]+") do
		str = Util.ParseEscapeSequences(str)
		local squoted = str:match("^(['\"])")
		local equoted = str:match("(['\"])$")
		local escaped = str:match("(\\*)['\"]$")
		if squoted and not quoted and not equoted then
			buf = str
			quoted = squoted
		elseif buf and equoted == quoted and #escaped % 2 == 0 then
			str = buf .. " " .. str
			buf = nil
			quoted = nil
		elseif buf then
			buf ..= " " .. str
		end
		if not buf then
			controlChars[#controlChars + (max < #controlChars and 0 or 1)] = decodeControlChars( -- inferred equivalent call
				str:gsub("^(['\"])", ""):gsub("(['\"])$", "")
			)
		end
	end

	if buf then
		controlChars[#controlChars + (max < #controlChars and 0 or 1)] = decodeControlChars(buf) -- inferred equivalent call
	end

	return controlChars
end

function Util.MashExcessArguments(arguments, max)
	local result = {}
	for i = 1, #arguments do
		if i > max then
			result[max] = ("%s %s"):format(result[max] or "", arguments[i])
		else
			result[i] = arguments[i]
		end
	end
	return result
end

function Util.TrimString(str)
	local _, from = string.find(str, "^%s*")

	return from == #str and "" or string.match(str, ".*%S", from + 1)
end

function Util.GetTextSize(text, label, size)
	return TextService:GetTextSize(text, label.TextSize, label.Font, size or Vector2.new(label.AbsoluteSize.X, 0))
end

function Util.MakeEnumType(name, values)
	local findValue = Util.MakeFuzzyFinder(values)
	return {
		Validate = function(text): (boolean, string)
			return findValue(text, true) ~= nil, ("Value %q is not a valid %s."):format(text, name)
		end,
		Autocomplete = function(text)
			local list = findValue(text)
			return type(list[1]) ~= "string" and Util.GetNames(list) or list
		end,
		Parse = function(p)
			return findValue(p, true)
		end,
	}
end

function Util.ParsePrefixedUnionType(typeValue, rawValue)
	local split = Util.SplitStringSimple(typeValue)

	local types = {}
	for i = 1, #split, 2 do
		types[#types + 1] = {
			prefix = split[i - 1] or "",
			type = split[i],
		}
	end

	table.sort(types, function(a, b)
		return #a.prefix > #b.prefix
	end)

	for i = 1, #types do
		local kind = types[i]

		if rawValue:sub(1, #kind.prefix) == kind.prefix then
			return kind.type, rawValue:sub(#kind.prefix + 1), kind.prefix
		end
	end
end

function Util.MakeListableType(type, override)
	local listableType = {
		Listable = true,
		Transform = type.Transform,
		Validate = type.Validate,
		ValidateOnce = type.ValidateOnce,
		Autocomplete = type.Autocomplete,
		Default = type.Default,
		ArgumentOperatorAliases = type.ArgumentOperatorAliases,
		Parse = function(...)
			return { type.Parse(...) }
		end,
	}

	if override then
		for key, value in pairs(override) do
			listableType[key] = value
		end
	end

	return listableType
end

local function encodeCommandEscape(str): string -- 2 equivalent calls inferred from this helper
	return (str:gsub("\\%$", "___!CMDR_DOLLAR!___"))
end

local function decodeCommandEscape(text): string -- 2 equivalent calls inferred from this helper
	return (text:gsub("___!CMDR_DOLLAR!___", "$"))
end

function Util.RunCommandString(dispatcher, commandString)
	commandString = Util.ParseEscapeSequences(commandString)
	commandString = Util.EncodeEscapedOperators(commandString)

	local commands = commandString:split("&&")

	local output = ""
	for i, command in ipairs(commands) do
		local outputEncoded = output:gsub("%$", "\\x24"):gsub("%%", "%%%%")
		command = command:gsub("||", output:find("%s") and ("%q"):format(outputEncoded) or outputEncoded)

		output = tostring(dispatcher:EvaluateAndRun((Util.RunEmbeddedCommands(dispatcher, command))))

		if i == #commands then
			return output
		end
	end
end

function Util.RunEmbeddedCommands(dispatcher, str)
	str = encodeCommandEscape(str) -- inferred equivalent call

	local results = {}

	for text in str:gmatch("$(%b{})") do
		local doQuotes = true
		local commandString = text:sub(2, #text - 1)

		if commandString:match("^{.+}$") then
			doQuotes = false
			commandString = commandString:sub(2, #commandString - 1)
		end

		results[text] = Util.RunCommandString(dispatcher, commandString)

		if doQuotes and (results[text]:find("%s") or results[text] == "") then
			results[text] = string.format("%q", results[text])
		end
	end

	return decodeCommandEscape(str:gsub("$(%b{})", results)) -- inferred equivalent call
end

function Util.SubstituteArgs(str, replace)
	str = encodeCommandEscape(str) -- inferred equivalent call

	if type(replace) == "table" then
		for i = 1, #replace do
			local text = tostring(i)
			replace[text] = replace[i]

			if replace[text]:find("%s") then
				replace[text] = string.format("%q", replace[text])
			end
		end
	end
	return decodeCommandEscape(str:gsub("($%d+)%b{}", "%1"):gsub("$(%w+)", replace)) -- inferred equivalent call
end

function Util.MakeAliasCommand(name, commandString)
	local commandName, commandDescription = unpack(name:split("|"))
	local args = {}

	commandString = Util.EncodeEscapedOperators(commandString)

	local seenArgs = {}

	for arg in commandString:gmatch("$(%d+)") do
		if seenArgs[arg] == nil then
			seenArgs[arg] = true
			local options = commandString:match(`${arg}(%b\{})`)

			local argType, argName, argDescription
			if options then
				options = options:sub(2, #options - 1)
				argType, argName, argDescription = unpack(options:split("|"))
			end

			local argOptional = argType and not not argType:match("%?$")
			local argType = if argType then argType:match("^%w+") else "string"
			local argName = argName or `Argument {arg}`
			argDescription = argDescription or ""

			table.insert(args, {
				Type = argType,
				Name = argName,
				Description = argDescription,
				Optional = argOptional,
			})
		end
	end

	return {
		Name = commandName,
		Aliases = {},
		Description = `<Alias> {commandDescription or commandString}`,
		Group = "UserAlias",
		Args = args,
		Run = function(context)
			return Util.RunCommandString(context.Dispatcher, Util.SubstituteArgs(commandString, context.RawArguments))
		end,
	}
end

function Util.MakeSequenceType(options)
	options = options or {}

	assert(
		options.Parse ~= nil or options.Constructor ~= nil,
		"MakeSequenceType: Must provide one of: Constructor, Parse"
	)

	options.TransformEach = options.TransformEach or function(...)
		return ...
	end

	options.ValidateEach = options.ValidateEach or function(): boolean
		return true
	end

	return {
		Prefixes = options.Prefixes,

		Transform = function(text)
			return Util.Map(Util.SplitPrioritizedDelimeter(text, { ",", "%s" }), function(p)
				return options.TransformEach(p)
			end)
		end,

		Validate = function(components)
			if options.Length and #components > options.Length then
				return false, ("Maximum of %d values allowed in sequence"):format(options.Length)
			end

			for i = 1, options.Length or #components do
				local valid, reason = options.ValidateEach(components[i], i)

				if not valid then
					return false, reason
				end
			end

			return true
		end,

		Parse = options.Parse or function(list)
			return options.Constructor(unpack(list))
		end,
	}
end

function Util.SplitPrioritizedDelimeter(text, delimeters)
	for i, delimeter in ipairs(delimeters) do
		if text:find(delimeter) or i == #delimeters then
			return Util.SplitStringSimple(text, delimeter)
		end
	end
end

function Util.Map(array, callback)
	local results = {}

	for i, item in ipairs(array) do
		results[i] = callback(item, i)
	end

	return results
end

function Util.Each(callback, ...)
	local results = {}
	for i, value in ipairs({ ... }) do
		results[i] = callback(value)
	end
	return unpack(results)
end

function Util.EmulateTabstops(text, tabWidth): string
	local column = 0
	local textLength = #text
	local result = table.create(textLength)
	for i = 1, textLength do
		local char = string.sub(text, i, i)
		if char == "\t" then
			local spaces = tabWidth - column % tabWidth
			table.insert(result, string.rep(" ", spaces))
			column += spaces
		else
			table.insert(result, char)
			if char == "\n" then
				column = 0
			elseif char ~= "\r" then
				column += 1
			end
		end
	end
	return table.concat(result)
end

function Util.Mutex()
	local queue = {}
	local locked = false

	return function()
		if locked then
			table.insert(queue, coroutine.running())
			coroutine.yield()
		else
			locked = true
		end

		return function()
			if #queue > 0 then
				coroutine.resume(table.remove(queue, 1))
			else
				locked = false
			end
		end
	end
end

return Util