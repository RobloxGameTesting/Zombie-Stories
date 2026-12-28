local function systemAdd(scheduler, system)
	local hook = scheduler._hooks[scheduler.Hooks.SystemAdd]
	local v = {
		scheduler = scheduler,
		system = system,
	}

	for _, callback in hook do
		local success, result = pcall(callback, v)
		if not success then
			warn("Unexpected error in hook:", result)
		end
	end
end

local function systemRemove(scheduler, system)
	local hook = scheduler._hooks[scheduler.Hooks.SystemRemove]
	local v = {
		scheduler = scheduler,
		system = system,
	}

	for _, callback in hook do
		local success, result = pcall(callback, v)
		if not success then
			warn("Unexpected error in hook:", result)
		end
	end
end

local function systemReplace(scheduler, old, new)
	local hook = scheduler._hooks[scheduler.Hooks.SystemReplace]
	local v = {
		scheduler = scheduler,
		new = new,
		old = old,
	}

	for _, callback in hook do
		local success, result = pcall(callback, v)
		if not success then
			warn("Unexpected error in hook:", result)
		end
	end
end

local function systemCall(p, key, system, nextFn)
	local hook = p._hooks[p.Hooks[key]]

	if hook then
		for _, fn in hook do
			nextFn = fn({
				scheduler = nil,
				system = system,
				nextFn = nextFn,
			})

			if not nextFn then
				local info, line = debug.info(fn, "sl")
				warn(`{info}:{line}: Expected 'SystemCall' hook to return a function`)
			end
		end
	end

	nextFn()
end

local function systemError(scheduler, system, err)
	local hook = scheduler._hooks[scheduler.Hooks.SystemError]

	if hook then
		for _, fn in hook do
			fn({
				scheduler = scheduler,
				system = system,
				error = err,
			})
		end
	end
end

local function phaseAdd(scheduler, phase)
	local hook = scheduler._hooks[scheduler.Hooks.PhaseAdd]
	local v = {
		scheduler = scheduler,
		phase = phase,
	}

	for _, callback in hook do
		local success, result = pcall(callback, v)
		if not success then
			warn("Unexpected error in hook:", result)
		end
	end
end

local function phaseBegan(scheduler, phase)
	local hook = scheduler._hooks[scheduler.Hooks.PhaseBegan]
	local v = {
		scheduler = scheduler,
		phase = phase,
	}

	for _, callback in hook do
		local success, result = pcall(callback, v)
		if not success then
			warn("Unexpected error in hook:", result)
		end
	end
end

return {
	Hooks = {
		SystemAdd = "SystemAdd",
		SystemRemove = "SystemRemove",
		SystemReplace = "SystemReplace",
		SystemError = "SystemError",
		OuterSystemCall = "OuterSystemCall",
		InnerSystemCall = "InnerSystemCall",
		SystemCall = "SystemCall",
		PhaseAdd = "PhaseAdd",
		PhaseBegan = "PhaseBegan",
	},

	systemAdd = systemAdd,
	systemRemove = systemRemove,
	systemReplace = systemReplace,
	systemCall = systemCall,
	systemError = systemError,
	phaseAdd = phaseAdd,
	phaseBegan = phaseBegan,
}