-- 7 of 17 functions are the same as in janitor 1.13.15 (howmanysmall/Janitor, MIT) and take their names from there; others: Add, AddPromise, Remove, RemoveList, the main chunk and 5 more

local GetPromiseLibrary = require("@self/GetPromiseLibrary")
local RbxScriptConnection = require("@self/RbxScriptConnection")
local Symbol = require("@self/Symbol")
local promiseLibrary, v = GetPromiseLibrary()

local IndicesReference = Symbol("IndicesReference")
local LinkToInstanceIndex = Symbol("LinkToInstanceIndex")

local Janitor = {}
Janitor.ClassName = "Janitor"
Janitor.CurrentlyCleaning = true
Janitor[IndicesReference] = nil
Janitor.__index = Janitor

local byTypeName = {
	["function"] = true,
	thread = true,
	RBXScriptConnection = "Disconnect",
}

function Janitor.new()
	return setmetatable({
		CurrentlyCleaning = false,
		[IndicesReference] = nil,
	}, Janitor)
end

function Janitor.Is(Object): boolean
	return type(Object) == "table" and getmetatable(Object) == Janitor
end

function Janitor:Add(value, p, key)
	if key then
		self:Remove(key)

		local indicesReference = self[IndicesReference]
		if not indicesReference then
			indicesReference = {}
			self[IndicesReference] = indicesReference
		end

		indicesReference[key] = value
	end

	local typeName = typeof(value)
	local v = p or byTypeName[typeName] or "Destroy"

	if typeName == "function" or typeName == "thread" then
		if v ~= true then
			warn(string.format(
				"Object is a %s and as such expected `true?` for the method name and instead got %s. Traceback: %s",
				typeName,
				tostring(v),
				debug.traceback(nil, 2)
			))
		end
	elseif not value[v] then
		warn(string.format(
			"Object %s doesn't have method %s, are you sure you want to add it? Traceback: %s",
			tostring(value),
			tostring(v),
			debug.traceback(nil, 2)
		))
	end

	self[value] = v
	return value
end

function Janitor:AddPromise(PromiseObject)
	if promiseLibrary then
		if not v.is(PromiseObject) then
			error(string.format(
				"Invalid argument #1 to 'Janitor:AddPromise' (Promise expected, got %s (%s)) Traceback: %s",
				typeof(PromiseObject),
				tostring(PromiseObject),
				debug.traceback(nil, 2)
			))
		end

		if PromiseObject:getStatus() == v.Status.Started then
			local proxy = newproxy(false)
			local result = self:Add(v.new(function(Resolve, _, OnCancel)
				if OnCancel(function()
					PromiseObject:cancel()
				end) then
					return
				end

				Resolve(PromiseObject)
			end), "cancel", proxy)

			result:finallyCall(self.Remove, self, proxy)
			return result
		end
		return PromiseObject
	end

	return PromiseObject
end

function Janitor:Remove(key)
	local indicesReference = self[IndicesReference]

	if indicesReference then
		local thread = indicesReference[key]

		if thread then
			local indicesReference2 = self[thread]

			if indicesReference2 then
				if indicesReference2 == true then
					if type(thread) == "function" then
						thread()
					else
						task.cancel(thread)
					end
				else
					local fn = thread[indicesReference2]
					if fn then
						fn(thread)
					end
				end

				self[thread] = nil
			end

			indicesReference[key] = nil
		end
	end

	return self
end

function Janitor:RemoveList(...)
	local indicesReference = self[IndicesReference]
	if indicesReference then
		local count = select("#", ...)
		if count == 1 then
			return self:Remove(...)
		end

		for i = 1, count do
			local thread = indicesReference[select(i, ...)]
			if thread then
				local indicesReference2 = self[thread]

				if indicesReference2 then
					if indicesReference2 == true then
						if type(thread) == "function" then
							thread()
						else
							task.cancel(thread)
						end
					else
						local fn = thread[indicesReference2]
						if fn then
							fn(thread)
						end
					end

					self[thread] = nil
				end

				indicesReference[i] = nil
			end
		end
	end

	return self
end

function Janitor:Get(key)
	local indicesReference = self[IndicesReference]
	return if indicesReference then indicesReference[key] else nil
end

local function GetFenv(indicesReferences) -- 1 equivalent call inferred from this helper
	return function()
		for k, indicesReference in next, indicesReferences do
			if k ~= IndicesReference then
				return k, indicesReference
			end
		end
	end
end

function Janitor:Cleanup()
	if not self.CurrentlyCleaning then
		self.CurrentlyCleaning = nil
		local fenv = GetFenv(self) -- inferred equivalent call
		local thread, v = fenv()

		while thread and v do
			if v == true then
				if type(thread) == "function" then
					thread()
				else
					task.cancel(thread)
				end
			else
				local fn = thread[v]
				if fn then
					fn(thread)
				end
			end

			self[thread] = nil
			thread, v = fenv()
		end

		local indicesReference = self[IndicesReference]
		if indicesReference then
			table.clear(indicesReference)
			self[IndicesReference] = {}
		end

		self.CurrentlyCleaning = false
	end
end

function Janitor:Destroy()
	self:Cleanup()
	table.clear(self)
	setmetatable(self, nil)
end

Janitor.__call = Janitor.Cleanup

function Janitor:LinkToInstance(Object, flag: boolean?)
	local v = flag and newproxy(false) or LinkToInstanceIndex

	return self:Add(Object.Destroying:Connect(function()
		self:Cleanup()
	end), "Disconnect", v)
end

function Janitor:LegacyLinkToInstance(instance, flag: boolean?)
	local Connection
	local v = flag and newproxy(false) or LinkToInstanceIndex
	local IsNilParented = instance.Parent == nil
	local ManualDisconnect = setmetatable({}, RbxScriptConnection)

	local function ChangedFunction(_DoNotUse, NewParent) -- 1 equivalent call inferred from this helper
		if ManualDisconnect.Connected then
			IsNilParented = NewParent == nil

			if IsNilParented then
				task.defer(function()
					if not ManualDisconnect.Connected then
						return
					elseif Connection.Connected then
						while IsNilParented and Connection.Connected and ManualDisconnect.Connected do
							task.wait()
						end

						if ManualDisconnect.Connected and IsNilParented then
							self:Cleanup()
						end
					else
						self:Cleanup()
					end
				end)
			end
		end
	end

	Connection = instance.AncestryChanged:Connect(ChangedFunction)
	ManualDisconnect.Connection = Connection

	if IsNilParented then
		ChangedFunction(nil, instance.Parent) -- inferred equivalent call
	end

	return self:Add(ManualDisconnect, "Disconnect", v)
end

function Janitor:LinkToInstances(...)
	local ManualCleanup = Janitor.new()
	for _, Object in ipairs({ ... }) do
		ManualCleanup:Add(self:LinkToInstance(Object, true), "Disconnect")
	end

	return ManualCleanup
end

function Janitor:__tostring(): string
	return "Janitor"
end

table.freeze(Janitor)
return Janitor