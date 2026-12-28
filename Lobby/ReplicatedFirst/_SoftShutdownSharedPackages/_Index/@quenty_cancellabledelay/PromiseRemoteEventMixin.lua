local loaded = require(script.Parent.loader).load(script)

local fn = loaded("promiseChild")

local PromiseRemoteEventMixin = {}

function PromiseRemoteEventMixin.Add(p, class, remoteEventName)
	assert(type(class) == "table", "Bad class")
	assert(type(remoteEventName) == "string", "Bad remoteEventName")
	assert(not class.PromiseRemoteEventMixin, "Class already has PromiseRemoteEventMixin defined")
	assert(not class._remoteEventName, "Class already has _remoteEventName defined")

	class.PromiseRemoteEvent = p.PromiseRemoteEvent
	class._remoteEventName = remoteEventName
end

function PromiseRemoteEventMixin.PromiseRemoteEvent(self)
	return self._maid:GivePromise(fn(self._obj, self._remoteEventName))
end

return PromiseRemoteEventMixin