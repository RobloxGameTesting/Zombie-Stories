-- 3 of 12 functions are the same as in trove 1.0.1 (Sleitnick/RbxUtil, MIT) and take their names from there; others: AssertPromiseLike, new, Construct, BindToRenderStep, AddPromise and 4 more

local FN_MARKER = newproxy()
local THREAD_MARKER = newproxy()

local RunService = game:GetService("RunService")

local function GetObjectCleanupFunction(object, cleanupMethod)
	local typeName = typeof(object)
	if typeName == "function" then
		return FN_MARKER
	elseif typeName == "thread" then
		return THREAD_MARKER
	end
	if cleanupMethod then
		return cleanupMethod
	end
	if typeName == "Instance" then
		return "Destroy"
	elseif typeName == "RBXScriptConnection" then
		return "Disconnect"
	elseif typeName == "table" then
		if typeof(object.Destroy) == "function" then
			return "Destroy"
		elseif typeof(object.Disconnect) == "function" then
			return "Disconnect"
		end
	end
	error("Failed to get cleanup function for object " .. typeName .. ": " .. tostring(object), 3)
end

local function AssertPromiseLike(data) -- 1 equivalent call inferred from this helper
	if
		type(data) ~= "table"
		or type(data.getStatus) ~= "function"
		or type(data.finally) ~= "function"
		or type(data.cancel) ~= "function"
	then
		error("Did not receive a Promise as an argument", 3)
	end
end

local Trove = {}
Trove.__index = Trove

function Trove.new()
	local self = setmetatable({}, Trove)
	self._objects = {}
	return self
end

function Trove:Extend()
	return self:Construct(Trove)
end

function Trove:Clone(instance)
	return self:Add(instance:Clone())
end

function Trove:Construct(Trove, ...)
	local trove
	local typeName = type(Trove)
	if typeName == "table" then
		trove = Trove.new(...)
	elseif typeName == "function" then
		trove = Trove(...)
	end
	return self:Add(trove)
end

function Trove:Connect(destroying, fn)
	return self:Add(destroying:Connect(fn))
end

function Trove:BindToRenderStep(name: string, priority: number, callback)
	RunService:BindToRenderStep(name, priority, callback)
	self:Add(function()
		RunService:UnbindFromRenderStep(name)
	end)
end

function Trove:AddPromise(object)
	AssertPromiseLike(object) -- inferred equivalent call

	if object:getStatus() == "Started" then
		object:finally(function()
			return self:_findAndRemoveFromObjects(object, false)
		end)
		self:Add(object, "cancel")
	end
	return object
end

function Trove:Add(object, cleanupMethod: string?)
	local objectCleanupFunction = GetObjectCleanupFunction(object, cleanupMethod)
	table.insert(self._objects, { object, objectCleanupFunction })
	return object
end

function Trove:Remove(object)
	return self:_findAndRemoveFromObjects(object, true)
end

function Trove:Clean()
	for _, object in ipairs(self._objects) do
		self:_cleanupObject(object[1], object[2])
	end
	table.clear(self._objects)
end

function Trove:_findAndRemoveFromObjects(object, cleanup: boolean): boolean
	local objects = self._objects
	for i, obj in ipairs(objects) do
		if obj[1] == object then
			local len = #objects
			objects[i] = objects[len]
			objects[len] = nil
			if cleanup then
				self:_cleanupObject(obj[1], obj[2])
			end
			return true
		end
	end
	return false
end

function Trove:_cleanupObject(thread, key)
	if key == FN_MARKER then
		thread()
	elseif key == THREAD_MARKER then
		coroutine.close(thread)
	else
		thread[key](thread)
	end
end

function Trove:AttachToInstance(instance)
	assert(instance:IsDescendantOf(game), "Instance is not a descendant of the game hierarchy")
	return self:Connect(instance.Destroying, function()
		self:Destroy()
	end)
end

function Trove:Destroy()
	self:Clean()
end

return Trove