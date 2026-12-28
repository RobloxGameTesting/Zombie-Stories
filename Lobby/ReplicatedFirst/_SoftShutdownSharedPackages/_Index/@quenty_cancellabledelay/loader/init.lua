local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local RunService = game:GetService("RunService")

local LegacyLoader = require(script.LegacyLoader)
local StaticLegacyLoader = require(script.StaticLegacyLoader)
local LoaderUtils = require(script.LoaderUtils)

local legacyLoader, v

if RunService:IsRunning() then
	legacyLoader = LegacyLoader.new(script)
	v = {
		__call = function(self, p)
			return legacyLoader:Require(p)
		end,
		__index = function(self, key)
			return legacyLoader:Require(key)
		end,
	}
else
	legacyLoader = StaticLegacyLoader.new()
	v = {
		__call = function(self, p)
			local env = getfenv(2)
			return legacyLoader:Require(env.script, p)
		end,
		__index = function(self, key)
			local env = getfenv(2)
			return legacyLoader:Require(env.script, key)
		end,
	}
end

local function bootstrapGame(instance)
	assert(typeof(instance) == "Instance", "Bad instance")
	assert(RunService:IsRunning(), "Game must be running")

	legacyLoader:Lock()

	local wallyFormat, v, v2 = LoaderUtils.toWallyFormat(instance, false)

	wallyFormat.Parent = ReplicatedStorage
	v2.Parent = ReplicatedStorage
	v.Parent = ServerScriptService

	return v
end

local function bootstrapPlugin(instance)
	assert(typeof(instance) == "Instance", "Bad instance")
	legacyLoader = LegacyLoader.new(script)
	legacyLoader:Lock()

	local wallyFormat = LoaderUtils.toWallyFormat(instance, true)
	wallyFormat.Parent = instance

	return function(value)
		if type(value) ~= "string" then
			return require(value)
		end

		if wallyFormat:FindFirstChild(value) then
			return require(wallyFormat:FindFirstChild(value))
		end

		error(("Unknown module %q"):format((tostring(value))))
	end
end

local function handleLoad(moduleScript)
	assert(typeof(moduleScript) == "Instance", "Bad moduleScript")

	return legacyLoader:GetLoader(moduleScript)
end

return (setmetatable({
	load = handleLoad,
	bootstrapGame = bootstrapGame,
	bootstrapPlugin = bootstrapPlugin,
}, v))