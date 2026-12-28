local DependencyGraph = require(script.Parent.DependencyGraph)
local Phase = require(script.Parent.Phase)

local Pipeline = {}
Pipeline.__index = Pipeline

function Pipeline:__tostring()
	return self._name
end

function Pipeline:insert(startup)
	self.dependencyGraph:insert(startup)
	return self
end

function Pipeline:insertAfter(p, node)
	local index = table.find(self.dependencyGraph.nodes, node)
	assert(index, "Unknown Phase in Pipeline:insertAfter(_, unknown), try adding this Phase to the Pipeline.")

	self.dependencyGraph:insertAfter(p, node)
	return self
end

function Pipeline:insertBefore(p, node)
	local index = table.find(self.dependencyGraph.nodes, node)
	assert(index, "Unknown Phase in Pipeline:insertBefore(_, unknown), try adding this Phase to the Pipeline.")

	self.dependencyGraph:insertBefore(p, node)
	return self
end

function Pipeline.new(name: string?)
	name = name or debug.info(2, "sl")
	return setmetatable({
		_name = name,
		_type = "pipeline",
		dependencyGraph = DependencyGraph.new(),
	}, Pipeline)
end

Pipeline.Startup = Pipeline.new()
	:insert(Phase.PreStartup)
	:insert(Phase.Startup)
	:insert(Phase.PostStartup)

return Pipeline