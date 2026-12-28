local class = {}
class.__index = class

function class:__tostring()
	local text = "\n"

	for i = 1, self.length do
		if i == 1 then
			text ..= "\n"
		end

		local text2 = ""
		for j = 1, self.width do
			if j == self.width then
				text2 ..= `{self.matrix[i][j]}`
			else
				text2 ..= `{self.matrix[i][j]}, `
			end
		end
		text2 ..= "\n"
		text ..= text2
	end

	return text
end

function class:extend()
	self.length += 1
	self.width = self.length + 1

	self.matrix[self.length] = {}
	for i = 1, self.width do
		self.matrix[self.length][i] = 0
	end

	for i = 1, self.length do
		self.matrix[i][self.width] = 0
	end
end

function class:setEdge(key, key2, value)
	self.matrix[key][key2] = value
end

function class:toAdjacencyList()
	local adjacencyList = {}

	for i = 1, self.length do
		adjacencyList[i] = {}
		for j = 1, self.width do
			if self.matrix[i][j] ~= 0 then
				table.insert(adjacencyList[i], j)
			end
		end
	end

	return adjacencyList
end

function class:topologicalSort()
	local adjacencyList = self:toAdjacencyList()

	local result = {}
	local list = table.create(self.length, 0)

	for i = 1, self.length do
		for _, key in adjacencyList[i] do
			list[key] += 1
		end
	end

	local list2 = {}
	for i = 1, self.length do
		if list[i] == 0 then
			table.insert(list2, i)
		end
	end

	while #list2 ~= 0 do
		local v = table.remove(list2, 1)
		table.insert(result, v)

		for _, v2 in adjacencyList[v] do
			list[v2] -= 1
			if list[v2] == 0 then
				table.insert(list2, v2)
			end
		end
	end

	if #result ~= self.length then
		return nil
	end

	return result
end

function class.new()
	return setmetatable({
		matrix = {},
		length = 0,
		width = 0,
	}, class)
end

local DependencyGraph = {}
DependencyGraph.__index = DependencyGraph

function DependencyGraph:getOrderedList()
	local nodes = {}

	local topologicalSort = self.matrix:topologicalSort()
	if not topologicalSort then
		return nil
	end

	for _, key in topologicalSort do
		table.insert(nodes, self.nodes[key])
	end

	return nodes
end

function DependencyGraph:insertBefore(node, node2)
	if not table.find(self.nodes, node2) then
		error("Node not found in DependencyGraph:insertBefore(_, unknown)")
	end

	local index = table.find(self.nodes, node)
	if not index then
		table.insert(self.nodes, node)
		index = #self.nodes
	end

	local index2 = table.find(self.nodes, node2)

	self.matrix:extend()
	self.matrix:setEdge(index, index2, 1)

	return self
end

function DependencyGraph:insertAfter(node, node2)
	if not table.find(self.nodes, node2) then
		error("Node not found in DependencyGraph:insertAfter(_, unknown)")
	end

	local index = table.find(self.nodes, node)
	if not index then
		table.insert(self.nodes, node)
		index = #self.nodes
	end

	local index2 = table.find(self.nodes, node2)

	self.matrix:extend()
	self.matrix:setEdge(index2, index, 1)

	return self
end

function DependencyGraph:insert(node)
	local len = #self.nodes
	table.insert(self.nodes, node)
	local len2 = #self.nodes

	self.matrix:extend()

	if len ~= 0 then
		self.matrix:setEdge(len, len2, 1)
	end

	return self
end

function DependencyGraph.new()
	return setmetatable({
		nodes = {},
		matrix = class.new(),
		length = 0,
		width = 0,
	}, DependencyGraph)
end

return DependencyGraph