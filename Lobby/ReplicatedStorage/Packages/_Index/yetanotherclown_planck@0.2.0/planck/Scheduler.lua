local DependencyGraph = require(script.Parent.DependencyGraph)
local Pipeline = require(script.Parent.Pipeline)
local Phase = require(script.Parent.Phase)

local utils = require(script.Parent.utils)
local hooks = require(script.Parent.hooks)
local conditions = require(script.Parent.conditions)

local getSystem = utils.getSystem
local getSystemName = utils.getSystemName

local isPhase = utils.isPhase
local isPipeline = utils.isPipeline

local isValidEvent = utils.isValidEvent
local getEventIdentifier = utils.getEventIdentifier

local set = {}
local lastTime = os.clock()

local Scheduler = {}
Scheduler.__index = Scheduler

Scheduler.Hooks = hooks.Hooks

function Scheduler:addPlugin(Plugin)
	Plugin:build(self)
	table.insert(self._plugins, Plugin)
	return self
end

function Scheduler:_addHook(key, p)
	assert(self._hooks[key], `Unknown Hook: {key}`)
	table.insert(self._hooks[key], p)
end

function Scheduler:getDeltaTime()
	local info = debug.info(2, "f")
	if not info or not self._systemInfo[info] then
		error("Scheduler:getDeltaTime() must be used within a registered system")
	end

	return self._systemInfo[info].deltaTime or 0
end

function Scheduler:_handleLogs(state)
	if not state.timeLastLogged then
		state.timeLastLogged = os.clock()
	end

	if not state.recentLogs then
		state.recentLogs = {}
	end

	if os.clock() - state.timeLastLogged > 10 then
		state.timeLastLogged = os.clock()
		state.recentLogs = {}
	end

	local text = debug.info(state.system, "n")

	for _, log in state.logs do
		if not state.recentLogs[log] then
			task.spawn(error, log, 0)
			warn(
				`Planck: Error occurred in system{string.len(text) > 0 and ` '{text}'` or ""}, this error will be ignored for 10 seconds`
			)
			state.recentLogs[log] = true
		end
	end

	table.clear(state.logs)
end

function Scheduler:runSystem(callback)
	if self:_canRun(callback) == false then
		return
	end

	local state = self._systemInfo[callback]
	local now = os.clock()

	state.deltaTime = now - (state.lastTime or now)
	state.lastTime = now

	if not self._thread then
		self._thread = coroutine.create(function()
			while true do
				local fn = coroutine.yield()
				self._yielded = true
				fn()
				self._yielded = false
			end
		end)

		coroutine.resume(self._thread)
	end

	local flag = false

	local function systemCall()
		local function noYield()
			local success, result
			coroutine.resume(self._thread, function()
				success, result = xpcall(callback, function(err)
					return debug.traceback(err)
				end, table.unpack(self._vargs))
			end)

			if success == false then
				flag = true
				table.insert(state.logs, result)
				hooks.systemError(self, state, result)
				return
			end

			if self._yielded then
				flag = true
				local info, line = debug.info(self._thread, 1, "sl")
				local text = `{info}:{line}: System yielded`
				table.insert(state.logs, debug.traceback(self._thread, text, 2))

				hooks.systemError(
					self,
					state,
					debug.traceback(self._thread, text, 2)
				)
			end
		end

		hooks.systemCall(self, "SystemCall", state, noYield)
	end

	local function inner()
		hooks.systemCall(self, "InnerSystemCall", state, systemCall)
	end

	local function outer()
		hooks.systemCall(self, "OuterSystemCall", state, inner)
	end

	if os.clock() - lastTime > 10 then
		lastTime = os.clock()
		set = {}
	end

	local success, result = pcall(outer)
	if not success and not set[result] then
		task.spawn(error, result, 0)
		warn(
			"Planck: Error occurred while running hooks, this error will be ignored for 10 seconds"
		)
		hooks.systemError(
			self,
			state,
			`Error occurred while running hooks: {result}`
		)
		set[result] = true
	end

	if flag then
		coroutine.close(self._thread)

		self._thread = coroutine.create(function()
			while true do
				local fn = coroutine.yield()
				self._yielded = true
				fn()
				self._yielded = false
			end
		end)

		coroutine.resume(self._thread)
	end

	self:_handleLogs(state)
end

function Scheduler:runPhase(ordered)
	if self:_canRun(ordered) == false then
		return
	end

	hooks.phaseBegan(self, ordered)

	if not self._phaseToSystems[ordered] then
		self._phaseToSystems[ordered] = {}
	end

	for _, callback in self._phaseToSystems[ordered] do
		self:runSystem(callback)
	end
end

function Scheduler:runPipeline(p)
	if self:_canRun(p) == false then
		return
	end

	local orderedList = p.dependencyGraph:getOrderedList()
	assert(orderedList, `Pipeline {p} contains a circular dependency, check it's Phases`)

	for _, ordered in orderedList do
		self:runPhase(ordered)
	end
end

function Scheduler:_canRun(key): boolean
	local runIfCondition = self._runIfConditions[key]

	if runIfCondition then
		for _, fn in runIfCondition do
			if fn(table.unpack(self._vargs)) == false then
				return false
			end
		end
	end

	return true
end

function Scheduler:run(ordered)
	if not ordered then
		error("No dependent specified in Scheduler:run(_)")
	end

	self:runPipeline(Pipeline.Startup)

	if getSystem(ordered) then
		self:runSystem(ordered)
	elseif isPhase(ordered) then
		self:runPhase(ordered)
	elseif isPipeline(ordered) then
		self:runPipeline(ordered)
	else
		error("Unknown dependent passed into Scheduler:run(unknown)")
	end

	return self
end

function Scheduler:runAll()
	local orderedList = self._defaultDependencyGraph:getOrderedList()
	assert(orderedList, "Default Group contains a circular dependency, check your Pipelines/Phases")

	for _, ordered in orderedList do
		self:run(ordered)
	end

	for k, eventDependencyGraph in self._eventDependencyGraphs do
		local orderedList2 = eventDependencyGraph:getOrderedList()
		assert(orderedList, `Event Group '{k}' contains a circular dependency, check your Pipelines/Phases`)

		for _, ordered in orderedList2 do
			self:run(ordered)
		end
	end

	return self
end

function Scheduler:insert(key, value, p)
	assert(isPhase(key) or isPipeline(key), "Unknown dependency passed to Scheduler:insert(unknown, _, _)")

	if value then
		assert(isValidEvent(value, p), "Unknown instance/event passed to Scheduler:insert(_, instance, event)")

		local eventDependencyGraph = self:_getEventDependencyGraph(value, p)
		eventDependencyGraph:insert(key)
	else
		local defaultDependencyGraph = self._defaultDependencyGraph
		defaultDependencyGraph:insertBefore(key, self._defaultPhase)
	end

	if isPhase(key) then
		self._phaseToSystems[key] = {}
		hooks.phaseAdd(self, key)
	end

	return self
end

function Scheduler:insertAfter(key, node)
	assert(isPhase(node) or isPipeline(node), "Unknown dependency passed in Scheduler:insertAfter(_, unknown)")

	assert(isPhase(key) or isPipeline(key), "Unknown dependent passed in Scheduler:insertAfter(unknown, _)")

	local graphOfDependency = self:_getGraphOfDependency(node)
	graphOfDependency:insertAfter(key, node)

	if isPhase(key) then
		self._phaseToSystems[key] = {}
		hooks.phaseAdd(self, key)
	end

	return self
end

function Scheduler:insertBefore(key, node)
	assert(isPhase(node) or isPipeline(node), "Unknown dependency passed in Scheduler:insertBefore(_, unknown)")

	assert(isPhase(key) or isPipeline(key), "Unknown dependent passed in Scheduler:insertBefore(unknown, _)")

	local graphOfDependency = self:_getGraphOfDependency(node)
	graphOfDependency:insertBefore(key, node)

	if isPhase(key) then
		self._phaseToSystems[key] = {}
		hooks.phaseAdd(self, key)
	end

	return self
end

function Scheduler:addSystem(data, phase)
	local system = getSystem(data)

	if not system then
		error("Unknown system passed to Scheduler:addSystem(unknown, phase?)")
	end

	local name = getSystemName(system)
	if type(data) == "table" and data.name then
		name = data.name
	end

	local state = {
		system = system,
		phase = phase,
		name = name,
		logs = {},
	}

	if not phase then
		if type(data) == "table" and data.phase then
			state.phase = data.phase
		else
			state.phase = self._defaultPhase
		end
	end

	self._systemInfo[system] = state

	if not self._phaseToSystems[state.phase] then
		self._phaseToSystems[state.phase] = {}
	end

	table.insert(self._phaseToSystems[state.phase], system)

	hooks.systemAdd(self, state)

	if type(data) == "table" and data.runConditions then
		for _, runCondition in data.runConditions do
			self:addRunCondition(system, runCondition)
		end
	end

	return self
end

function Scheduler:addSystems(items, phase)
	if type(items) ~= "table" then
		error("Unknown systems passed to Scheduler:addSystems(unknown, phase?)")
	end

	local flag = false
	local count = 0

	for _, item in items do
		count += 1
		if getSystem(item) then
			flag = true
			self:addSystem(item, phase)
		end
	end

	if count == 0 then
		error("Empty table passed to Scheduler:addSystems({ }, phase?)")
	end

	if not flag then
		error("Unknown table passed to Scheduler:addSystems({ unknown }, phase?)")
	end

	return self
end

function Scheduler:editSystem(p, phase)
	local system = getSystem(p)
	local entry = self._systemInfo[system]
	assert(entry, "Attempt to remove a non-exist system in Scheduler:removeSystem(_)")

	assert(
		phase and self._phaseToSystems[phase] ~= nil or true,
		"Phase never initialized before using Scheduler:editSystem(_, Phase)"
	)

	local phaseToSystem = self._phaseToSystems[entry.phase]

	local index = table.find(phaseToSystem, system)
	assert(index, "Unable to find system within phase")

	table.remove(phaseToSystem, index)

	if not self._phaseToSystems[phase] then
		self._phaseToSystems[phase] = {}
	end
	table.insert(self._phaseToSystems[phase], system)

	entry.phase = phase
	return self
end

function Scheduler:_removeCondition(key, p)
	self._runIfConditions[key] = nil

	for _, list in self._runIfConditions do
		if table.find(list, p) then
			return
		end
	end

	conditions.cleanupCondition(p)
end

function Scheduler:removeSystem(key)
	local system = getSystem(key)
	local entry = self._systemInfo[system]
	assert(entry, "Attempt to remove a non-exist system in Scheduler:removeSystem(_)")

	local phaseToSystem = self._phaseToSystems[entry.phase]

	local index = table.find(phaseToSystem, system)
	assert(index, "Unable to find system within phase")

	table.remove(phaseToSystem, index)
	self._systemInfo[system] = nil

	if self._runIfConditions[key] then
		for _, v in self._runIfConditions[key] do
			self:_removeCondition(key, v)
		end

		self._runIfConditions[key] = nil
	end

	hooks.systemRemove(self, entry)

	return self
end

function Scheduler:replaceSystem(p, p2)
	local system = getSystem(p)
	local entry = self._systemInfo[system]
	assert(entry, "Attempt to replace a non-existent system in Scheduler:replaceSystem(unknown, _)")

	local system2 = getSystem(p2)
	assert(system2, "Attempt to pass non-system in Scheduler:replaceSystem(_, unknown)")

	local phaseToSystem = self._phaseToSystems[entry.phase]

	local index = table.find(phaseToSystem, system)
	assert(index, "Unable to find system within phase")

	table.remove(phaseToSystem, index)
	table.insert(phaseToSystem, index, system2)

	local clone = table.clone(entry)

	entry.system = system2
	entry.name = getSystemName(system2)

	hooks.systemReplace(self, clone, entry)

	self._systemInfo[system2] = self._systemInfo[system]
	self._systemInfo[system] = nil

	return self
end

function Scheduler:addRunCondition(key, p)
	local system = getSystem(key)
	if system then
		key = system
	end

	assert(
		system or isPhase(key) or isPipeline(key),
		"Attempt to pass unknown dependent into Scheduler:addRunCondition(unknown, _)"
	)

	if not self._runIfConditions[key] then
		self._runIfConditions[key] = {}
	end

	table.insert(self._runIfConditions[key], p)

	return self
end

function Scheduler:_addBuiltins()
	self._defaultPhase = Phase.new("Default")
	self._defaultDependencyGraph = DependencyGraph.new()

	self._defaultDependencyGraph:insert(Pipeline.Startup)
	self._defaultDependencyGraph:insert(self._defaultPhase)

	self:addRunCondition(Pipeline.Startup, conditions.runOnce())
	for _, node in Pipeline.Startup.dependencyGraph.nodes do
		self:addRunCondition(node, conditions.runOnce())
	end
end

function Scheduler:_scheduleEvent(p, p2)
	local connectFunction = utils.getConnectFunction(p, p2)
	assert(
		connectFunction,
		"Couldn't connect to event as no valid connect methods were found! Ensure the passed event has a 'Connect' or an 'on' method!"
	)

	local eventIdentifier = getEventIdentifier(p, p2)

	local dependencyGraph = DependencyGraph.new()

	local function fn()
		local orderedList = dependencyGraph:getOrderedList()

		if orderedList == nil then
			local text = `Event Group '{eventIdentifier}' contains a circular dependency, check your Pipelines/Phases`
			if not set[text] then
				task.spawn(error, text, 0)
				warn(
					"Planck: Error occurred while running event, this error will be ignored for 10 seconds"
				)
				set[text] = true
			end
		end

		for _, ordered in orderedList do
			self:run(ordered)
		end
	end

	self._connectedEvents[eventIdentifier] = connectFunction(fn)
	self._eventDependencyGraphs[eventIdentifier] = dependencyGraph
end

function Scheduler:_getEventDependencyGraph(p, p2)
	local eventIdentifier = getEventIdentifier(p, p2)

	if not self._connectedEvents[eventIdentifier] then
		self:_scheduleEvent(p, p2)
	end

	return self._eventDependencyGraphs[eventIdentifier]
end

function Scheduler:_getGraphOfDependency(node)
	if table.find(self._defaultDependencyGraph.nodes, node) then
		return self._defaultDependencyGraph
	end

	for _, eventDependencyGraph in self._eventDependencyGraphs do
		if table.find(eventDependencyGraph.nodes, node) then
			return eventDependencyGraph
		end
	end

	error("Dependency does not belong to a DependencyGraph")
end

function Scheduler:cleanup()
	for _, connectedEvent in self._connectedEvents do
		utils.disconnectEvent(connectedEvent)
	end

	for _, Plugin in self._plugins do
		if Plugin.cleanup then
			Plugin:cleanup()
		end
	end

	if self._thread then
		coroutine.close(self._thread)
	end

	for _, runIfCondition in self._runIfConditions do
		for _, v in runIfCondition do
			conditions.cleanupCondition(v)
		end
	end
end

function Scheduler.new(...)
	local self = {
		_hooks = {},

		_vargs = { ... },

		_eventDependencyGraphs = {},
		_connectedEvents = {},

		_phaseToSystems = {},
		_systemInfo = {},

		_runIfConditions = {},

		_plugins = {},
	}
	setmetatable(self, Scheduler)

	for _, hook in hooks.Hooks do
		if not self._hooks[hook] then
			self._hooks[hook] = {}
		end
	end

	self:_addBuiltins()

	return self
end

return Scheduler