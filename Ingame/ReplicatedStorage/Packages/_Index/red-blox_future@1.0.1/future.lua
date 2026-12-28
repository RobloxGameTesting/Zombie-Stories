local Spawn = require(script.Parent.Spawn)

local function IsComplete(p): boolean
	return p.ValueList ~= nil
end

local function IsPending(p): boolean
	return p.ValueList == nil
end

local function Expect(p, message: string)
	assert(p.ValueList, message)

	return table.unpack(p.ValueList)
end

local function Unwrap(object)
	return object:Expect("Attempt to unwrap pending future!")
end

local function UnwrapOr(p, ...)
	if p.ValueList then
		return table.unpack(p.ValueList)
	end
	return ...
end

local function UnwrapOrElse(p, callback)
	if p.ValueList then
		return table.unpack(p.ValueList)
	end
	return callback()
end

local function After(p, callback)
	if p.ValueList then
		Spawn(callback, table.unpack(p.ValueList))
	else
		table.insert(p.AfterList, callback)
	end
end

local function Await(p)
	if p.ValueList then
		return table.unpack(p.ValueList)
	end
	table.insert(p.YieldList, coroutine.running())

	return coroutine.yield()
end

local function Future(callback, ...)
	local v = {
		ValueList = nil,
		AfterList = {},
		YieldList = {},

		IsComplete = IsComplete,
		IsPending = IsPending,
		Expect = Expect,
		Unwrap = Unwrap,
		UnwrapOr = UnwrapOr,
		UnwrapOrElse = UnwrapOrElse,
		After = After,
		Await = Await,
	}

	Spawn(function(state, callback, ...)
		local valueList = { callback(...) }
		state.ValueList = valueList

		for _, callback2 in state.YieldList do
			task.spawn(callback2, table.unpack(valueList))
		end

		for _, after in state.AfterList do
			Spawn(after, table.unpack(valueList))
		end
	end, v, callback, ...)

	return v
end

local function Try(callback, ...)
	return Future(pcall, callback, ...)
end

return {
	new = Future,
	Try = Try,
}