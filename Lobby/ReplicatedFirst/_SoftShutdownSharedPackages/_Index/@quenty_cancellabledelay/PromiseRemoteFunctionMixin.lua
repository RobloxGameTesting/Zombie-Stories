local loaded = require(script.Parent.loader).load(script)

local fn = loaded("promiseChild")

local PromiseRemoteFunctionMixin = {}

function PromiseRemoteFunctionMixin.Add(p, class, remoteFunctionName)
	assert(type(class) == "table", "Bad class")
	assert(type(remoteFunctionName) == "string", "Bad remoteFunctionName")
	assert(not class.PromiseRemoteFunctionMixin, "Class already has PromiseRemoteFunctionMixin defined")
	assert(not class._remoteFunctionName, "Class already has _remoteFunctionName defined")

	class.PromiseRemoteFunction = p.PromiseRemoteFunction
	class._remoteFunctionName = remoteFunctionName
end

function PromiseRemoteFunctionMixin.PromiseRemoteFunction(self)
	return self._maid:GivePromise(fn(self._obj, self._remoteFunctionName))
end

return PromiseRemoteFunctionMixin