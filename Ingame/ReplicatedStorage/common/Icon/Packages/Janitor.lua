-- 18 of 18 functions are the same as in Janitor in topbarplus 3.0.2 (howmanysmall/Janitor, MIT) and take their names from there

local RunService = game:GetService("RunService")
local Heartbeat = RunService.Heartbeat
local function getPromiseReference() -- 2 equivalent calls inferred from this helper
	if RunService:IsRunning() then
		local main = require(game:GetService("ReplicatedStorage").Framework)
		return main.modules.Promise
	end
end

local IndicesReference = newproxy(true)
getmetatable(IndicesReference).__tostring = function(): string
	return "IndicesReference"
end

local LinkToInstanceIndex = newproxy(true)
getmetatable(LinkToInstanceIndex).__tostring = function(): string
	return "LinkToInstanceIndex"
end

local Janitor = {
	IGNORE_MEMORY_DEBUG = true,
	ClassName = "Janitor",
	__index = {
		CurrentlyCleaning = true,
		[IndicesReference] = nil,
	},
}

local TypeDefaults = {
	["function"] = true,
	Promise = "cancel",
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

Janitor.is = Janitor.Is

function Janitor.__index:Add(Object, MethodName, Index)
	if Index then
		self:Remove(Index)

		local This = self[IndicesReference]
		if not This then
			This = {}
			self[IndicesReference] = This
		end

		This[Index] = Object
	end

	local objectType = typeof(Object)
	if objectType == "table" and string.match(tostring(Object), "Promise") then
		objectType = "Promise"
	end

	MethodName = MethodName or TypeDefaults[objectType] or "Destroy"
	if type(Object) ~= "function" and not Object[MethodName] then
		warn(string.format(
			"Object %s doesn't have method %s, are you sure you want to add it? Traceback: %s",
			tostring(Object),
			tostring(MethodName),
			debug.traceback(nil, 2)
		))
	end

	local OriginalTraceback = debug.traceback("")
	self[Object] = { MethodName, OriginalTraceback }
	return Object
end
Janitor.__index.Give = Janitor.__index.Add

function Janitor.__index:AddPromise(PromiseObject)
	local Promise = getPromiseReference() -- inferred equivalent call
	if Promise then
		if not Promise.is(PromiseObject) then
			error(string.format(
				"Invalid argument #1 to 'Janitor:AddPromise' (Promise expected, got %s (%s))",
				typeof(PromiseObject),
				tostring(PromiseObject)
			))
		end
		if PromiseObject:getStatus() == Promise.Status.Started then
			local Id = newproxy(false)
			local NewPromise = self:Add(Promise.new(function(Resolve, _, OnCancel)
				if OnCancel(function()
					PromiseObject:cancel()
				end) then
					return
				end

				Resolve(PromiseObject)
			end), "cancel", Id)

			NewPromise:finallyCall(self.Remove, self, Id)
			return NewPromise
		end
		return PromiseObject
	end

	return PromiseObject
end

Janitor.__index.GivePromise = Janitor.__index.AddPromise

function Janitor.__index:AddObject(Object)
	local Id = newproxy(false)
	local Promise = getPromiseReference() -- inferred equivalent call
	if Promise and Promise.is(Object) then
		if Object:getStatus() == Promise.Status.Started then
			local NewPromise = self:Add(Promise.resolve(Object), "cancel", Id)
			NewPromise:finallyCall(self.Remove, self, Id)
			return NewPromise, Id
		end
		return Object
	end

	return self:Add(Object, false, Id), Id
end

Janitor.__index.GiveObject = Janitor.__index.AddObject

function Janitor.__index:Remove(Index)
	local This = self[IndicesReference]
	if This then
		local Object = This[Index]

		if Object then
			local ObjectDetail = self[Object]
			local MethodName = ObjectDetail and ObjectDetail[1]

			if MethodName then
				if MethodName == true then
					Object()
				else
					local ObjectMethod = Object[MethodName]
					if ObjectMethod then
						ObjectMethod(Object)
					end
				end

				self[Object] = nil
			end

			This[Index] = nil
		end
	end

	return self
end

function Janitor.__index.Get(self, Index)
	local This = self[IndicesReference]
	if This then
		return This[Index]
	end
end

function Janitor.__index:Cleanup()
	if not self.CurrentlyCleaning then
		self.CurrentlyCleaning = nil
		for Object, ObjectDetail in next, self do
			if Object == IndicesReference then
				continue
			end

			local TypeOf = type(Object)
			if TypeOf ~= "string" and TypeOf ~= "number" then
				local MethodName = ObjectDetail[1]
				local OriginalTraceback = ObjectDetail[2]
				local function warnUser(warning)
					local cleanupLine = debug.traceback("", 3)

					warn(
						"-------- Janitor Error --------"
							.. "\n" .. tostring(warning) .. "\n" .. cleanupLine .. "" .. OriginalTraceback
					)
				end
				if MethodName == true then
					local success, warning = pcall(Object)
					if not success then
						local cleanupLine = debug.traceback("", 3)

						warn(
							"-------- Janitor Error --------"
								.. "\n" .. tostring(warning) .. "\n" .. cleanupLine .. "" .. OriginalTraceback
						)
					end
				else
					local ObjectMethod = Object[MethodName]
					if ObjectMethod then
						local success, warning = pcall(ObjectMethod, Object)
						local isAnInstanceBeingDestroyed = typeof(Object) == "Instance" and ObjectMethod == "Destroy"
						if not success and not isAnInstanceBeingDestroyed then
							local cleanupLine = debug.traceback("", 3)

							warn(
								"-------- Janitor Error --------"
									.. "\n" .. tostring(warning) .. "\n" .. cleanupLine .. "" .. OriginalTraceback
							)
						end
					end
				end
			end

			self[Object] = nil
		end

		local This = self[IndicesReference]
		if This then
			for Index in next, This do
				This[Index] = nil
			end

			self[IndicesReference] = {}
		end

		self.CurrentlyCleaning = false
	end
end

Janitor.__index.Clean = Janitor.__index.Cleanup

function Janitor.__index:Destroy()
	self:Cleanup()
end

Janitor.__call = Janitor.__index.Cleanup

local Disconnect = { Connected = true }
Disconnect.__index = Disconnect
function Disconnect:Disconnect()
	if self.Connected then
		self.Connected = false
		self.Connection:Disconnect()
	end
end

function Disconnect:__tostring(): string
	return "Disconnect<" .. tostring(self.Connected) .. ">"
end

function Janitor.__index:LinkToInstance(Object, AllowMultiple)
	local Connection
	local IndexToUse = AllowMultiple and newproxy(false) or LinkToInstanceIndex
	local IsNilParented = Object.Parent == nil
	local ManualDisconnect = setmetatable({}, Disconnect)

	local function ChangedFunction(_DoNotUse, NewParent) -- 1 equivalent call inferred from this helper
		if ManualDisconnect.Connected then
			IsNilParented = NewParent == nil

			if IsNilParented then
				coroutine.wrap(function()
					Heartbeat:Wait()
					if not ManualDisconnect.Connected then
						return
					elseif Connection.Connected then
						while IsNilParented and Connection.Connected and ManualDisconnect.Connected do
							Heartbeat:Wait()
						end

						if ManualDisconnect.Connected and IsNilParented then
							self:Cleanup()
						end
					else
						self:Cleanup()
					end
				end)()
			end
		end
	end

	Connection = Object.AncestryChanged:Connect(ChangedFunction)
	ManualDisconnect.Connection = Connection

	if IsNilParented then
		ChangedFunction(nil, Object.Parent) -- inferred equivalent call
	end

	return self:Add(ManualDisconnect, "Disconnect", IndexToUse)
end

function Janitor.__index:LinkToInstances(...)
	local ManualCleanup = Janitor.new()
	for _, Object in ipairs({ ... }) do
		ManualCleanup:Add(self:LinkToInstance(Object, true), "Disconnect")
	end

	return ManualCleanup
end

for FunctionName, Function in next, Janitor.__index do
	local NewFunctionName = string.sub(string.lower(FunctionName), 1, 1) .. string.sub(FunctionName, 2)
	Janitor.__index[NewFunctionName] = Function
end

return Janitor