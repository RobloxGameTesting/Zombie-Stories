local v
if (tonumber((_VERSION or ""):match("[%d.]*$")) or 0) < 5.3 then
	local success, compat53module = pcall(require, "compat53.module")
	if success then v = compat53module end
end
local Math = v and v.math or math
local str = v and v.string or string
local tbl = v and v.table or table
local Inspect = { Options = {} }

Inspect._VERSION = "inspect.lua 3.1.0"
Inspect._URL = "http://github.com/kikito/inspect.lua"
Inspect._DESCRIPTION = "human-readable representations of tables"
Inspect._LICENSE = '  MIT LICENSE\n\n  Copyright (c) 2022 Enrique García Cota\n\n  Permission is hereby granted, free of charge, to any person obtaining a\n  copy of this software and associated documentation files (the\n  "Software"), to deal in the Software without restriction, including\n  without limitation the rights to use, copy, modify, merge, publish,\n  distribute, sublicense, and/or sell copies of the Software, and to\n  permit persons to whom the Software is furnished to do so, subject to\n  the following conditions:\n\n  The above copyright notice and this permission notice shall be included\n  in all copies or substantial portions of the Software.\n\n  THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS\n  OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF\n  MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT.\n  IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY\n  CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT,\n  TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE\n  SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.\n'

Inspect.KEY = setmetatable({}, { __tostring = function(): string return "inspect.KEY" end })
Inspect.METATABLE = setmetatable({}, {
	__tostring = function(): string return "inspect.METATABLE" end,
})

local tostring = tostring
local rep = str.rep
local match = str.match
local char = str.char
local gsub = str.gsub
local format = str.format

local fn = if rawget then rawget else function(dict, key) return dict[key] end

local function rawpairs(p) -- 3 equivalent calls inferred from this helper
	return next, p, nil
end

local function smartQuote(str) -- 1 equivalent call inferred from this helper
	if match(str, '"') and not match(str, "'") then
		return "'" .. str .. "'"
	end
	return '"' .. gsub(str, '"', '\\"') .. '"'
end

local texts = {
	["\7"] = "\\a", ["\8"] = "\\b", ["\f"] = "\\f", ["\n"] = "\\n",
	["\r"] = "\\r", ["\t"] = "\\t", ["\11"] = "\\v", ["\127"] = "\\127",
}
local values = { ["\127"] = "\127" }
for i = 0, 31 do
	local char2 = char(i)
	if not texts[char2] then
		texts[char2] = "\\" .. i
		values[char2] = format("\\%03d", i)
	end
end

local function escape(value) -- 1 equivalent call inferred from this helper
	return (gsub(
		gsub(gsub(value, "\\", "\\\\"), "(%c)%f[0-9]", values),
		"%c",
		texts
	))
end

local set = {
	["and"] = true,
	["break"] = true,
	["do"] = true,
	["else"] = true,
	["elseif"] = true,
	["end"] = true,
	["false"] = true,
	["for"] = true,
	["function"] = true,
	goto = true,
	["if"] = true,
	["in"] = true,
	["local"] = true,
	["nil"] = true,
	["not"] = true,
	["or"] = true,
	["repeat"] = true,
	["return"] = true,
	["then"] = true,
	["true"] = true,
	["until"] = true,
	["while"] = true,
}

local function isIdentifier(key): boolean -- 1 equivalent call inferred from this helper
	return type(key) == "string" and not not key:match("^[_%a][_%a%d]*$") and not set[key]
end

local floor = Math.floor
local function isSequenceKey(value, count): boolean -- 1 equivalent call inferred from this helper
	return type(value) == "number" and floor(value) == value and value >= 1 and value <= count
end

local byTypeName = {
	number = 1, boolean = 2, string = 3, table = 4,
	["function"] = 5, userdata = 6, thread = 7,
}

local function sortKeys(a, b): boolean
	local typeName = type(a)
	local typeName2 = type(b)

	if typeName == typeName2 and (typeName == "string" or typeName == "number") then
		return a < b
	end

	local v = byTypeName[typeName] or 100
	local v2 = byTypeName[typeName2] or 100

	return v == v2 and typeName < typeName2 or v < v2
end

local function getKeys(value)
	local count = 1
	while fn(value, count) ~= nil do
		count += 1
	end
	count -= 1

	local result = {}
	local i = 0
	for k in rawpairs(value) do -- inferred equivalent call
		if not isSequenceKey(k, count) then -- inferred equivalent call
			i += 1
			result[i] = k
		end
	end
	tbl.sort(result, sortKeys)
	return result, i, count
end

local function countCycles(key, cycles)
	if type(key) == "table" then
		if cycles[key] then
			cycles[key] += 1
		else
			cycles[key] = 1
			for k, v in rawpairs(key) do -- inferred equivalent call
				countCycles(k, cycles)
				countCycles(v, cycles)
			end
			countCycles(getmetatable(key), cycles)
		end
	end
end

local function makePath(list, p, p2) -- 3 equivalent calls inferred from this helper
	local path = {}
	local len = #list
	for i = 1, len do
		path[i] = list[i]
	end
	path[len + 1] = p
	path[len + 2] = p2

	return path
end

local function processRecursive(process, key, list, dict)
	if key == nil then return nil end
	if dict[key] then return dict[key] end

	local v = process(key, list)
	if type(v) == "table" then
		local dict2 = {}
		dict[key] = dict2

		for k, v2 in rawpairs(v) do -- inferred equivalent call
			local result = processRecursive(process, k, makePath(list, k, Inspect.KEY), dict) -- inferred equivalent call
			if result ~= nil then
				dict2[result] = processRecursive(process, v2, makePath(list, result), dict) -- inferred equivalent call
			end
		end

		local result = processRecursive(process, getmetatable(v), makePath(list, Inspect.METATABLE), dict) -- inferred equivalent call
		if type(result) ~= "table" then result = nil end
		setmetatable(dict2, result)
		v = dict2
	end
	return v
end

local function puts(buf, p) -- 18 equivalent calls inferred from this helper
	buf.n += 1
	buf[buf.n] = p
end

local class = {}

local v2 = { __index = class }

local function tabify(data) -- 3 equivalent calls inferred from this helper
	puts(data.buf, data.newline .. rep(data.indent, data.level)) -- inferred equivalent call
end

function class:getId(value): string
	local id = self.ids[value]
	local ids = self.ids
	if not id then
		local typeName = type(value)
		id = (ids[typeName] or 0) + 1
		ids[value] = id
		ids[typeName] = id
	end
	return tostring(id)
end

function class:putValue(value)
	local buf = self.buf
	local typeName = type(value)
	if typeName == "string" then
		puts(buf, smartQuote(escape(value))) -- inferred equivalent call
	elseif
		typeName == "number"
		or typeName == "boolean"
		or typeName == "nil"
		or typeName == "cdata"
		or typeName == "ctype"
	then
		puts(buf, tostring(value)) -- inferred equivalent call
	elseif typeName == "table" and not self.ids[value] then
		if value == Inspect.KEY or value == Inspect.METATABLE then
			puts(buf, tostring(value)) -- inferred equivalent call
			return
		elseif self.level >= self.depth then
			puts(buf, "{...}") -- inferred equivalent call
			return
		elseif self.cycles[value] > 1 then
			puts(buf, format("<%d>", self:getId(value))) -- inferred equivalent call
		end

		local keys, i, count = getKeys(value)
		puts(buf, "{") -- inferred equivalent call

		self.level += 1

		for j = 1, count + i do
			if j > 1 then
				puts(buf, ",") -- inferred equivalent call
			end

			if j <= count then
				puts(buf, " ") -- inferred equivalent call
				self:putValue(value[j])
			else
				local key = keys[j - count]
				tabify(self) -- inferred equivalent call

				if isIdentifier(key) then -- inferred equivalent call
					puts(buf, key) -- inferred equivalent call
				else
					puts(buf, "[") -- inferred equivalent call

					self:putValue(key)
					puts(buf, "]") -- inferred equivalent call
				end
				puts(buf, " = ") -- inferred equivalent call
				self:putValue(value[key])
			end
		end

		local metatable = getmetatable(value)
		if type(metatable) == "table" then
			if count + i > 0 then
				puts(buf, ",") -- inferred equivalent call
			end
			tabify(self) -- inferred equivalent call
			puts(buf, "<metatable> = ") -- inferred equivalent call
			self:putValue(metatable)
		end

		self.level -= 1

		if i > 0 or type(metatable) == "table" then
			tabify(self) -- inferred equivalent call
		elseif count > 0 then
			puts(buf, " ") -- inferred equivalent call
		end
		puts(buf, "}") -- inferred equivalent call
	else
		puts(buf, format("<%s %d>", typeName, self:getId(value))) -- inferred equivalent call
	end
end

function Inspect.inspect(value, options)
	options = options or {}

	local depth = options.depth or Math.huge
	local newline = options.newline or "\n"
	local indent = options.indent or "  "
	local process = options.process

	if process then
		value = processRecursive(process, value, {}, {})
	end

	local cycles = {}
	countCycles(value, cycles)

	local object = setmetatable({
		buf = { n = 0 },
		ids = {},
		cycles = cycles,
		depth = depth,
		level = 0,
		newline = newline,
		indent = indent,
	}, v2)

	object:putValue(value)

	return tbl.concat(object.buf)
end

setmetatable(Inspect, {
	__call = function(self, p, options)
		return Inspect.inspect(p, options)
	end,
})

return Inspect