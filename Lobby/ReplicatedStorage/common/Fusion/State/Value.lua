local Package = script.Parent.Parent
local Types = require(Package.Types)
local useDependency = require(Package.Dependencies.useDependency)
local initDependency = require(Package.Dependencies.initDependency)
local updateAll = require(Package.Dependencies.updateAll)
local isSimilar = require(Package.Utility.isSimilar)

local class = {}

local v = { __index = class }
local v2 = { __mode = "k" }

function class:get(flag: boolean?)
	if flag ~= false then
		useDependency(self)
	end
	return self._value
end

function class:set(value, flag: boolean?)
	local _value = self._value
	if flag or not isSimilar(_value, value) then
		self._value = value
		updateAll(self)
	end
end

local function Value(value)
	local self = setmetatable({
		type = "State",
		kind = "Value",

		dependentSet = setmetatable({}, v2),
		_value = value,
	}, v)

	initDependency(self)

	return self
end

return Value