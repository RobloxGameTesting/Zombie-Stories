local Players = game:GetService("Players")

local Spawn = require(script.Parent.Parent.Parent.Spawn)

local Net = require(script.Parent.Parent.Net)

local function Fire(p, Value, ...)
	if p.Unreliable then
		Net.Server.SendUnreliableEvent(Value, p.Id, table.pack(...))
	else
		Net.Server.SendReliableEvent(Value, p.Id, table.pack(...))
	end
end

local function FireAll(Value, ...)
	local args = table.pack(...)

	for _, player in Players:GetPlayers() do
		if Value.Unreliable then
			Net.Server.SendUnreliableEvent(player, Value.Id, args)
		else
			Net.Server.SendReliableEvent(player, Value.Id, args)
		end
	end
end

local function FireAllExcept(p, Value, ...)
	local args = table.pack(...)

	for _, player in Players:GetPlayers() do
		if player ~= Value then
			if p.Unreliable then
				Net.Server.SendUnreliableEvent(player, p.Id, args)
			else
				Net.Server.SendReliableEvent(player, p.Id, args)
			end
		end
	end
end

local function FireList(p, items, ...)
	local args = table.pack(...)

	for _, item in items do
		if p.Unreliable then
			Net.Server.SendUnreliableEvent(item, p.Id, args)
		else
			Net.Server.SendReliableEvent(item, p.Id, args)
		end
	end
end

local function FireWithFilter(p, callback, ...)
	local args = table.pack(...)

	for _, player in Players:GetPlayers() do
		if callback(player) then
			if p.Unreliable then
				Net.Server.SendUnreliableEvent(player, p.Id, args)
			else
				Net.Server.SendReliableEvent(player, p.Id, args)
			end
		end
	end
end

local function On(p, callback)
	Net.Server.SetListener(p.Id, function(p2, list)
		Spawn(
			function(p, p3, ...)
				if pcall(p.Validate, ...) then
					callback(p3, ...)
				end
			end,
			p,
			p2,
			table.unpack(list)
		)
	end)
end

local function Server(id: string, validate, unreliable: boolean)
	return {
		Id = id,
		Validate = validate,
		Unreliable = unreliable,
		Fire = Fire,
		FireAll = FireAll,
		FireAllExcept = FireAllExcept,
		FireList = FireList,
		FireWithFilter = FireWithFilter,
		On = On,
	}
end

return Server