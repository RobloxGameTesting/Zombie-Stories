local RunService = game:GetService("RunService")

local Identifier = require(script.Parent.Identifier)

local Server2 = require(script.Server)
local Client2 = require(script.Client)

local function Server(state)
	assert(RunService:IsServer(), "Server events can only be accessed from the server")

	if not state.ServerEvent then
		state.ServerEvent = Server2(state.Id, state.Validate, state.Unreliable)
	end

	return state.ServerEvent
end

local function Client(state)
	assert(RunService:IsClient(), "Client events can only be accessed from the client")

	if not state.ClientEvent then
		state.ClientEvent = Client2(state.Id, state.Unreliable)
	end

	return state.ClientEvent
end

local function Event(value, validate)
	local v, unreliable

	if type(value) == "string" then
		v = value
		unreliable = false
	else
		v = value.Name
		unreliable = value.Unreliable or false
	end

	assert(not Identifier.Exists(v), "Cannot use same name twice")

	return {
		Id = Identifier.Shared(v):Await(),
		Validate = validate,
		Unreliable = unreliable,
		ServerEvent = nil,
		ClientEvent = nil,

		Server = Server,
		Client = Client,
	}
end

return Event