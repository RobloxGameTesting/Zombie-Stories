local LobbyShadowBudget = {}

LobbyShadowBudget.Limits = { High = math.huge, Medium = 2, Low = 0 }
LobbyShadowBudget.__index = LobbyShadowBudget

function LobbyShadowBudget.new()
	return setmetatable({ lights = {}, serial = 0, nextSwap = 0 }, LobbyShadowBudget)
end

function LobbyShadowBudget:Track(p)
	if self.lights[p] or not p.Shadows then
		return
	end
	self.serial += 1
	self.lights[p] = { id = self.serial, authored = p.Shadows }
end

function LobbyShadowBudget:Remove(p)
	local light = self.lights[p]
	if light then
		p.Shadows = light.authored
		self.lights[p] = nil
	end
end

function LobbyShadowBudget:Restore()
	for k in self.lights do
		self:Remove(k)
	end
end

function LobbyShadowBudget.IsFanSpot(light): boolean
	if light:IsA("SpotLight") then
		local parent = light.Parent
		while parent do
			if parent.Name == "fan" or parent:HasTag("LobbyFan") then
				return true
			end
			parent = parent.Parent
		end
	end
	return false
end

local function contains(item, vector, y): boolean
	local min, max = item.min, item.max
	return vector.X >= min.X - y
		and vector.X <= max.X + y
		and vector.Y >= min.Y - y
		and vector.Y <= max.Y + y
		and vector.Z >= min.Z - y
		and vector.Z <= max.Z + y
end

function LobbyShadowBudget:CameraRoom(items, vector, p: number)
	local room

	for k, item in items do
		if
			contains(item, vector, 0)
			and (
				not room
				or item.volume < items[room].volume
				or item.volume == items[room].volume and k.Name < room.Name
			)
		then
			room = k
		end
	end

	if self.room ~= room and items[self.room] and contains(items[self.room], vector, 3) then
		if not self.leaveAt then
			self.leaveAt = p + 0.75
		end
		if p < self.leaveAt then
			return self.room, true
		end
	end
	self.room = room
	self.leaveAt = nil
	return room, false
end

local function closer(a, b): boolean
	if a.score ~= b.score then
		return a.score < b.score
	elseif a.range ~= b.range then
		return a.range > b.range
	end
	return a.id < b.id
end

function LobbyShadowBudget:Apply(p, room, key, kind: string, since)
	local v
	if kind == "all" then
		v = math.huge
	else
		v = tonumber(kind) or LobbyShadowBudget.Limits[key] or LobbyShadowBudget.Limits.High
	end
	local list = {}
	local list2 = {}
	for k, light in self.lights do
		if kind == "all" or not light.fan and light.position and k.Enabled then
			light.range = k.Range
			if light.position then
				light.score = math.max(0, (p - light.position).Magnitude - light.range)
			else
				light.score = math.huge
			end
			if room and light.room ~= room then
				light.score += 30
			end
			table.insert(if light.since then list else list2, light)
		else
			light.since = nil
		end
	end
	table.sort(list, closer)
	table.sort(list2, closer)
	while v < #list do
		table.remove(list).since = nil
	end
	local i = 1
	while v > #list and list2[i] do
		list2[i].since = since
		table.insert(list, list2[i])
		i += 1
	end
	local found = false
	while true do
		table.sort(list, closer)
		local item, item2 = list[#list], list2[i]
		if not (item and item2 and item2.score + 4 < item.score) then
			break
		end

		local flag = room ~= nil and item.room ~= room and item2.room == room
		if not flag and (since < self.nextSwap or since - item.since < 1) then
			found = true
			break
		end
		item.since = nil
		item2.since = since
		list[#list] = item2
		i += 1
		if not flag then
			self.nextSwap = since + 0.5
			found = true
			break
		end
	end
	local count, count2 = 0, 0
	for k, light in self.lights do
		local shadows = light.since ~= nil
		if k.Shadows ~= shadows then
			k.Shadows = shadows
		end
		count2 += 1
		if shadows and k.Enabled then
			count += 1
		end
	end
	return found, count, v == math.huge and "all" or v, count2
end

return LobbyShadowBudget