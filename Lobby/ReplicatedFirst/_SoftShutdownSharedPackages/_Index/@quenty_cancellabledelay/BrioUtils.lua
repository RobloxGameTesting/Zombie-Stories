local loaded = require(script.Parent.loader).load(script)

local Maid = loaded("Maid")
local Brio = loaded("Brio")

local BrioUtils = {}

function BrioUtils.clone(brio)
	assert(brio, "Bad brio")

	if brio:IsDead() then
		return Brio.DEAD
	end

	local brio2 = Brio.new(brio:GetValue())

	brio2:ToMaid():GiveTask(brio:GetDiedSignal():Connect(function()
		brio2:Kill()
	end))

	return brio2
end

function BrioUtils.aliveOnly(items)
	local result = {}
	for _, item in pairs(items) do
		if not item:IsDead() then
			table.insert(result, item)
		end
	end
	return result
end

function BrioUtils.firstAlive(items)
	for _, item in pairs(items) do
		if not item:IsDead() then
			return item
		end
	end
	return nil
end

function BrioUtils.flatten(items)
	local dict = {}
	local list = {}

	for k, item in pairs(items) do
		if Brio.isBrio(item) then
			if item:IsDead() then
				return Brio.DEAD
			end
			table.insert(list, item)
			dict[k] = item:GetValue()
		else
			dict[k] = item
		end
	end

	return BrioUtils.first(list, dict)
end

function BrioUtils.first(items, ...)
	for _, item in pairs(items) do
		if Brio.isBrio(item) and item:IsDead() then
			return Brio.DEAD
		end
	end

	local maid = Maid.new()
	local brio = Brio.new(...)

	for _, item in pairs(items) do
		if Brio.isBrio(item) then
			maid:GiveTask(item:GetDiedSignal():Connect(function()
				brio:Kill()
			end))
		end
	end

	maid:GiveTask(brio:GetDiedSignal():Connect(function()
		maid:DoCleaning()
	end))

	return brio
end

function BrioUtils.withOtherValues(brio, ...)
	assert(brio, "Bad brio")

	if brio:IsDead() then
		return Brio.DEAD
	end

	local brio2 = Brio.new(...)

	brio2:ToMaid():GiveTask(brio:GetDiedSignal():Connect(function()
		brio2:Kill()
	end))

	return brio2
end

function BrioUtils.extend(self, ...)
	if self:IsDead() then
		return Brio.DEAD
	end

	local values = self._values
	local list = {}
	for i = 1, values.n do
		list[i] = values[i]
	end
	local args = table.pack(...)
	for i = 1, args.n do
		list[values.n + i] = args[i]
	end

	local maid = Maid.new()
	local brio = Brio.new(unpack(list, 1, values.n + args.n))

	maid:GiveTask(self:GetDiedSignal():Connect(function()
		brio:Kill()
	end))

	maid:GiveTask(brio:GetDiedSignal():Connect(function()
		maid:DoCleaning()
	end))

	return brio
end

function BrioUtils.prepend(self, ...)
	if self:IsDead() then
		return Brio.DEAD
	end

	local values = self._values
	local list = {}
	local args = table.pack(...)
	for i = 1, args.n do
		list[i] = args[i]
	end
	for i = 1, values.n do
		list[args.n + i] = values[i]
	end

	local maid = Maid.new()
	local brio = Brio.new(unpack(list, 1, values.n + args.n))

	maid:GiveTask(self:GetDiedSignal():Connect(function()
		brio:Kill()
	end))

	maid:GiveTask(brio:GetDiedSignal():Connect(function()
		maid:DoCleaning()
	end))

	return brio
end

function BrioUtils.merge(self, b)
	assert(Brio.isBrio(self), "Not a brio")
	assert(Brio.isBrio(b), "Not a brio")

	if self:IsDead() or b:IsDead() then
		return Brio.DEAD
	end

	local values = self._values
	local list = {}
	for i = 1, values.n do
		list[i] = values[i]
	end

	local _values = b._values
	for i = 1, _values.n do
		list[values.n + i] = _values[i]
	end

	local maid = Maid.new()
	local brio = Brio.new(unpack(list, 1, values.n + _values.n))

	maid:GiveTask(self:GetDiedSignal():Connect(function()
		brio:Kill()
	end))
	maid:GiveTask(b:GetDiedSignal():Connect(function()
		brio:Kill()
	end))

	maid:GiveTask(brio:GetDiedSignal():Connect(function()
		maid:DoCleaning()
	end))

	return brio
end

return BrioUtils