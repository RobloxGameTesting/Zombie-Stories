local Types = require(script.Parent.Parent.Types)

local ReplicationQueue = {}
ReplicationQueue.__index = ReplicationQueue

function ReplicationQueue.new(resolve, now)
	return setmetatable({
		_resolve = resolve,
		_now = now,
		_pending = {},
	}, ReplicationQueue)
end

function ReplicationQueue:Push(packet)
	if
		type(packet) ~= "table"
		or packet.kind ~= "Player" and packet.kind ~= "NPC"
		or packet.id == nil
		or type(packet.name) ~= "string"
		or packet.op ~= "Apply" and packet.op ~= "Remove"
	then
		return
	end
	if packet.op == "Apply" and type(packet.data) ~= "table" then
		return
	end

	for i = #self._pending, 1, -1 do
		local packet2 = self._pending[i].packet
		if packet2.kind == packet.kind and packet2.id == packet.id and packet2.name == packet.name then
			table.remove(self._pending, i)
		end
	end

	local expiry = packet.data and packet.data.expiry
	local flag = expiry ~= nil and self._now() >= expiry
	local resolved = self._resolve(packet.kind, packet.id)
	if resolved then
		resolved:ApplyReplicated(flag and "Remove" or packet.op, packet.name, packet.data)
	elseif packet.op == "Apply" and not flag then
		if #self._pending >= 1024 then
			table.remove(self._pending, 1)
		end
		table.insert(self._pending, {
			packet = packet,
			deadline = math.min(self._now() + 30, expiry or math.huge),
		})
	end
end

function ReplicationQueue:Flush()
	for _, v in table.clone(self._pending) do
		local index = table.find(self._pending, v)
		if not index then
			continue
		end
		if v.deadline <= self._now() then
			table.remove(self._pending, index)
		else
			local packet = v.packet
			local resolved = self._resolve(packet.kind, packet.id)
			if resolved then
				table.remove(self._pending, index)
				resolved:ApplyReplicated(packet.op, packet.name, packet.data)
			end
		end
	end
end

return ReplicationQueue