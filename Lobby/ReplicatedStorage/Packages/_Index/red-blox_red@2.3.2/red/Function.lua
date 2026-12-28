local RunService = game:GetService("RunService")

local Future = require(script.Parent.Parent.Future)
local Spawn = require(script.Parent.Parent.Spawn)

local Net = require(script.Parent.Net)
local Identifier = require(script.Parent.Identifier)

local function SetCallback(p, callback)
	assert(RunService:IsServer(), "Cannot set callback to function on client")

	Net.Server.SetListener(p.Id, function(p2, list)
		local v = table.remove(list, 1)

		if type(v) ~= "string" then
			return
		end

		Spawn(
			function(p3, p4: string, ...)
				if pcall(p.Validate, ...) then
					Net.Server.SendCallReturn(p3, p4, table.pack(pcall(callback, p3, ...)))
				end
			end,
			p2,
			v,
			unpack(list)
		)
	end)
end

local function Call(p, ...)
	return Future.new(function(...)
		local unique = Identifier.Unique()

		return unpack(Net.Client.CallAsync(p.Id, table.pack(unique, ...)))
	end, ...)
end

local function Function(p: string, validate, _)
	assert(not Identifier.Exists(p), "Cannot use same name twice")

	return {
		Id = Identifier.Shared(p):Await(),
		Validate = validate,
		SetCallback = SetCallback,
		Call = Call,
	}
end

return Function