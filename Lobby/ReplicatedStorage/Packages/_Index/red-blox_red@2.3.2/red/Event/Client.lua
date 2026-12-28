local Spawn = require(script.Parent.Parent.Parent.Spawn)

local Net = require(script.Parent.Parent.Net)

local function Fire(p, ...)
	if p.Unreliable then
		Net.Client.SendUnreliableEvent(p.Id, table.pack(...))
	else
		Net.Client.SendReliableEvent(p.Id, table.pack(...))
	end
end

local function On(p, callback)
	Net.Client.SetListener(p.Id, function(list)
		Spawn(callback, table.unpack(list))
	end)
end

local function Client(id: string, unreliable: boolean)
	return {
		Id = id,
		Unreliable = unreliable,
		Fire = Fire,
		On = On,
	}
end

return Client