local TypeDefinitions = require("./TypeDefinitions")

local TypeMarshaller = require("./TypeMarshaller")

local ActiveCast = {}
ActiveCast.__index = ActiveCast
ActiveCast.__type = "ActiveCast"

local RunService = game:GetService("RunService")
local Table = require("./Table")
local currentStaticFastCastReference

local function GetFastCastVisualizationContainer(): Instance? -- 2 equivalent calls inferred from this helper
	local fastCastVisualizationObjects = workspace.Terrain:FindFirstChild("FastCastVisualizationObjects")
	if fastCastVisualizationObjects ~= nil then
		return fastCastVisualizationObjects
	end

	local fastCastVisualizationObjects2 = Instance.new("Folder")
	fastCastVisualizationObjects2.Name = "FastCastVisualizationObjects"
	fastCastVisualizationObjects2.Archivable = false
	fastCastVisualizationObjects2.Parent = workspace.Terrain
	return fastCastVisualizationObjects2
end

local function PrintDebug(text: string) -- 9 equivalent calls inferred from this helper
	if currentStaticFastCastReference.DebugLogging == true then
		print(text)
	end
end

function DbgVisualizeSegment(cframe: CFrame, height: number): Instance?
	if currentStaticFastCastReference.VisualizeCasts ~= true then return nil end
	local coneHandleAdornment = Instance.new("ConeHandleAdornment")
	coneHandleAdornment.Adornee = workspace.Terrain
	coneHandleAdornment.CFrame = cframe
	coneHandleAdornment.Height = height
	coneHandleAdornment.Color3 = Color3.new()
	coneHandleAdornment.Radius = 0.25
	coneHandleAdornment.Transparency = 0.5
	coneHandleAdornment.Parent = GetFastCastVisualizationContainer() -- inferred equivalent call
	return coneHandleAdornment
end

function DbgVisualizeHit(cframe: CFrame, flag: boolean): Instance?
	if currentStaticFastCastReference.VisualizeCasts ~= true then return nil end
	local sphereHandleAdornment = Instance.new("SphereHandleAdornment")
	sphereHandleAdornment.Adornee = workspace.Terrain
	sphereHandleAdornment.CFrame = cframe
	sphereHandleAdornment.Radius = 0.4
	sphereHandleAdornment.Transparency = 0.25
	sphereHandleAdornment.Color3 = flag == false and Color3.new(0.2, 1, 0.5) or Color3.new(1, 0.2, 0.2)
	sphereHandleAdornment.Parent = GetFastCastVisualizationContainer() -- inferred equivalent call
	return sphereHandleAdornment
end

local function GetPositionAtTime(p: number, origin: Vector3, initialVelocity: Vector3, acceleration: Vector3): Vector3 -- 7 equivalent calls inferred from this helper
	local vector3 = Vector3.new(acceleration.X * p ^ 2 / 2, acceleration.Y * p ^ 2 / 2, acceleration.Z * p ^ 2 / 2)
	return origin + initialVelocity * p + vector3
end

local function GetVelocityAtTime(p: number, initialVelocity: Vector3, acceleration: Vector3): Vector3 -- 7 equivalent calls inferred from this helper
	return initialVelocity + acceleration * p
end

local function GetTrajectoryInfo(p, len: number)
	assert(p.StateInfo.UpdateConnection ~= nil, "This ActiveCast has been terminated. It can no longer be used.")
	local trajectories = p.StateInfo.Trajectories
	local trajectory = trajectories[len]
	local timeDifference = trajectory.EndTime - trajectory.StartTime

	local origin = trajectory.Origin
	local initialVelocity = trajectory.InitialVelocity
	local acceleration = trajectory.Acceleration

	return {
		GetPositionAtTime(timeDifference, origin, initialVelocity, acceleration), -- inferred equivalent call
		GetVelocityAtTime(timeDifference, initialVelocity, acceleration), -- inferred equivalent call
	}
end

local function GetLatestTrajectoryEndInfo(p) -- 1 equivalent call inferred from this helper
	assert(p.StateInfo.UpdateConnection ~= nil, "This ActiveCast has been terminated. It can no longer be used.")
	return GetTrajectoryInfo(p, #p.StateInfo.Trajectories)
end

local function CloneCastParams(parameters): RaycastParams -- 1 equivalent call inferred from this helper
	local raycastParams = RaycastParams.new()
	raycastParams.CollisionGroup = parameters.CollisionGroup
	raycastParams.FilterType = parameters.FilterType
	raycastParams.FilterDescendantsInstances = parameters.FilterDescendantsInstances
	raycastParams.IgnoreWater = parameters.IgnoreWater
	return raycastParams
end

local function SendRayHit(object, raycastResult: RaycastResult, velocityAtTime: Vector3, cosmeticBulletObject) -- 3 equivalent calls inferred from this helper
	object.Caster.RayHit:Fire(object, raycastResult, velocityAtTime, cosmeticBulletObject)
end

local function SendRayPierced(object, raycastResult: RaycastResult, velocityAtTime: Vector3, cosmeticBulletObject) -- 2 equivalent calls inferred from this helper
	object.Caster.RayPierced:Fire(object, raycastResult, velocityAtTime, cosmeticBulletObject)
end

local function SendLengthChanged(
	object,
	positionAtTime: Vector3,
	unit: Vector3,
	distance: number,
	velocityAtTime: Vector3,
	cosmeticBulletObject
) -- 1 equivalent call inferred from this helper
	object.Caster.LengthChanged:Fire(object, positionAtTime, unit, distance, velocityAtTime, cosmeticBulletObject)
end

local function SimulateCast(object, amount: number, flag: boolean)
	assert(object.StateInfo.UpdateConnection ~= nil, "This ActiveCast has been terminated. It can no longer be used.")
	PrintDebug("Casting for frame.") -- inferred equivalent call
	local trajectory = object.StateInfo.Trajectories[#object.StateInfo.Trajectories]

	local origin = trajectory.Origin
	local difference = object.StateInfo.TotalRuntime - trajectory.StartTime
	local initialVelocity = trajectory.InitialVelocity
	local acceleration = trajectory.Acceleration
	local positionAtTime = GetPositionAtTime(difference, origin, initialVelocity, acceleration) -- inferred equivalent call
	GetVelocityAtTime(difference, initialVelocity, acceleration) -- inferred equivalent call

	local difference2 = object.StateInfo.TotalRuntime - trajectory.StartTime

	object.StateInfo.TotalRuntime += amount

	local difference3 = object.StateInfo.TotalRuntime - trajectory.StartTime
	local positionAtTime2 = GetPositionAtTime(difference3, origin, initialVelocity, acceleration) -- inferred equivalent call
	local velocityAtTime = GetVelocityAtTime(difference3, initialVelocity, acceleration) -- inferred equivalent call
	local difference4 = positionAtTime2 - positionAtTime

	local direction = difference4.Unit * velocityAtTime.Magnitude * amount
	local worldRoot = object.RayInfo.WorldRoot
	local raycastResult = worldRoot:Raycast(positionAtTime, direction, object.RayInfo.Parameters)

	local position = positionAtTime2
	local instance
	local material = Enum.Material.Air
	local _ = Vector3.new()

	if raycastResult ~= nil then
		position = raycastResult.Position
		instance = raycastResult.Instance
		material = raycastResult.Material
		local _normal = raycastResult.Normal
	end

	local distance = (position - positionAtTime).Magnitude

	SendLengthChanged( -- inferred equivalent call
		object, positionAtTime, direction.Unit, distance, velocityAtTime, object.RayInfo.CosmeticBulletObject
	)
	object.StateInfo.DistanceCovered += distance

	local coneHandleAdornment
	if amount > 0 then
		coneHandleAdornment = DbgVisualizeSegment(CFrame.new(positionAtTime, positionAtTime + direction), distance)
	end

	if instance and instance ~= object.RayInfo.CosmeticBulletObject then
		local _now = tick()
		PrintDebug("Hit something, testing now.") -- inferred equivalent call

		if object.RayInfo.CanPierceCallback ~= nil then
			if flag == false and object.StateInfo.IsActivelySimulatingPierce then
				object:Terminate()
				error("ERROR: The latest call to CanPierceCallback took too long to complete! This cast is going to suffer desyncs which WILL cause unexpected behavior and errors. Please fix your performance problems, or remove statements that yield (e.g. wait() calls)")
			end

			object.StateInfo.IsActivelySimulatingPierce = true
		end

		if
			object.RayInfo.CanPierceCallback == nil
			or object.RayInfo.CanPierceCallback ~= nil
				and object.RayInfo.CanPierceCallback(
					object,
					raycastResult,
					velocityAtTime,
					object.RayInfo.CosmeticBulletObject
				) == false
		then
			PrintDebug("Piercing function is nil or it returned FALSE to not pierce this hit.") -- inferred equivalent call
			object.StateInfo.IsActivelySimulatingPierce = false

			if
				object.StateInfo.HighFidelityBehavior == 2
				and trajectory.Acceleration ~= Vector3.new()
				and object.StateInfo.HighFidelitySegmentSize ~= 0
			then
				object.StateInfo.CancelHighResCast = false

				if object.StateInfo.IsActivelyResimulating then
					object:Terminate()
					error("Cascading cast lag encountered! The caster attempted to perform a high fidelity cast before the previous one completed, resulting in exponential cast lag. Consider increasing HighFidelitySegmentSize.")
				end

				object.StateInfo.IsActivelyResimulating = true
				PrintDebug("Hit was registered, but recalculation is on for physics based casts. Recalculating to verify a real hit...") -- inferred equivalent call

				local ratio = distance / object.StateInfo.HighFidelitySegmentSize
				local count = math.floor(ratio)
				local _ = distance / count

				local ratio2 = amount / count
				for i = 1, count do
					if object.StateInfo.CancelHighResCast then
						object.StateInfo.CancelHighResCast = false
						break
					end

					local positionAtTime3 = GetPositionAtTime( -- inferred equivalent call
						difference2 + ratio2 * i,
						origin,
						initialVelocity,
						acceleration
					)
					local velocityAtTime2 = GetVelocityAtTime(difference2 + ratio2 * i, initialVelocity, acceleration) -- inferred equivalent call
					local worldRootRaycastResult = worldRoot:Raycast(
						positionAtTime3,
						velocityAtTime2 * amount,
						object.RayInfo.Parameters
					)

					local distance2 = (positionAtTime3 - (positionAtTime3 + velocityAtTime2)).Magnitude

					if worldRootRaycastResult ~= nil then
						local distance3 = (positionAtTime3 - worldRootRaycastResult.Position).Magnitude
						local coneHandleAdornment2 = DbgVisualizeSegment(
							CFrame.new(positionAtTime3, positionAtTime3 + velocityAtTime2),
							distance3
						)
						if coneHandleAdornment2 ~= nil then
							coneHandleAdornment2.Color3 = Color3.new(0.286275, 0.329412, 0.247059)
						end

						if
							object.RayInfo.CanPierceCallback == nil
							or object.RayInfo.CanPierceCallback ~= nil
								and object.RayInfo.CanPierceCallback(
									object,
									worldRootRaycastResult,
									velocityAtTime2,
									object.RayInfo.CosmeticBulletObject
								) == false
						then
							object.StateInfo.IsActivelyResimulating = false

							SendRayHit( -- inferred equivalent call
								object,
								worldRootRaycastResult,
								velocityAtTime2,
								object.RayInfo.CosmeticBulletObject
							)
							object:Terminate()
							local sphereHandleAdornment = DbgVisualizeHit(CFrame.new(position), false)
							if sphereHandleAdornment ~= nil then
								sphereHandleAdornment.Color3 = Color3.new(0.0588235, 0.87451, 1)
							end
							return
						end

						SendRayPierced( -- inferred equivalent call
							object,
							worldRootRaycastResult,
							velocityAtTime2,
							object.RayInfo.CosmeticBulletObject
						)
						local sphereHandleAdornment = DbgVisualizeHit(CFrame.new(position), true)
						if sphereHandleAdornment ~= nil then
							sphereHandleAdornment.Color3 = Color3.new(1, 0.113725, 0.588235)
						end
						if coneHandleAdornment2 ~= nil then
							coneHandleAdornment2.Color3 = Color3.new(0.305882, 0.243137, 0.329412)
						end
					else
						local coneHandleAdornment2 = DbgVisualizeSegment(
							CFrame.new(positionAtTime3, positionAtTime3 + velocityAtTime2),
							distance2
						)
						if coneHandleAdornment2 ~= nil then
							coneHandleAdornment2.Color3 = Color3.new(0.286275, 0.329412, 0.247059)
						end
					end
				end

				object.StateInfo.IsActivelyResimulating = false
			elseif object.StateInfo.HighFidelityBehavior ~= 1 and object.StateInfo.HighFidelityBehavior ~= 3 then
				object:Terminate()
				error("Invalid value " .. object.StateInfo.HighFidelityBehavior .. " for HighFidelityBehavior.")
			else
				PrintDebug("Hit was successful. Terminating.") -- inferred equivalent call

				SendRayHit(object, raycastResult, velocityAtTime, object.RayInfo.CosmeticBulletObject) -- inferred equivalent call
				object:Terminate()
				DbgVisualizeHit(CFrame.new(position), false)
				return
			end
		else
			PrintDebug("Piercing function returned TRUE to pierce this part.") -- inferred equivalent call

			if coneHandleAdornment ~= nil then
				coneHandleAdornment.Color3 = Color3.new(0.4, 0.05, 0.05)
			end
			DbgVisualizeHit(CFrame.new(position), true)

			local parameters = object.RayInfo.Parameters
			local v = {}
			local count = 0
			local filterDescendantsInstances = parameters.FilterDescendantsInstances
			local found = false

			while true do
				if raycastResult.Instance:IsA("Terrain") then
					if material == Enum.Material.Water then
						object:Terminate()
						error(
							"Do not add Water as a piercable material. If you need to pierce water, set cast.RayInfo.Parameters.IgnoreWater = true instead",
							0
						)
					end
					warn("WARNING: The pierce callback for this cast returned TRUE on Terrain! This can cause severely adverse effects.")
				end

				if parameters.FilterType == Enum.RaycastFilterType.Blacklist then
					local filterDescendantsInstances2 = parameters.FilterDescendantsInstances
					Table.insert(filterDescendantsInstances2, raycastResult.Instance)
					Table.insert(v, raycastResult.Instance)
					parameters.FilterDescendantsInstances = filterDescendantsInstances2
				else
					local filterDescendantsInstances2 = parameters.FilterDescendantsInstances
					Table.removeObject(filterDescendantsInstances2, raycastResult.Instance)
					Table.insert(v, raycastResult.Instance)
					parameters.FilterDescendantsInstances = filterDescendantsInstances2
				end

				SendRayPierced(object, raycastResult, velocityAtTime, object.RayInfo.CosmeticBulletObject) -- inferred equivalent call

				raycastResult = worldRoot:Raycast(positionAtTime, direction, parameters)

				if raycastResult == nil then
					break
				end

				if count >= 100 then
					warn(
						"WARNING: Exceeded maximum pierce test budget for a single ray segment (attempted to test the same segment "
							.. 100 .. " times!)"
					)
					break
				end
				count += 1

				if object.RayInfo.CanPierceCallback(
					object,
					raycastResult,
					velocityAtTime,
					object.RayInfo.CosmeticBulletObject
				) == false then
					found = true
					break
				end
			end

			object.RayInfo.Parameters.FilterDescendantsInstances = filterDescendantsInstances
			object.StateInfo.IsActivelySimulatingPierce = false

			if found then
				PrintDebug( -- inferred equivalent call
					"Broke because the ray hit something solid (" .. tostring(raycastResult.Instance)
						.. ") while testing for a pierce. Terminating the cast."
				)
				SendRayHit(object, raycastResult, velocityAtTime, object.RayInfo.CosmeticBulletObject) -- inferred equivalent call
				object:Terminate()
				DbgVisualizeHit(CFrame.new(raycastResult.Position), false)
				return
			end
		end
	end

	if object.StateInfo.DistanceCovered >= object.RayInfo.MaxDistance then
		object:Terminate()
		DbgVisualizeHit(CFrame.new(positionAtTime2), false)
	end
end

function ActiveCast.new(caster, origin: Vector3, vector3: Vector3, initialVelocity, state)
	if TypeMarshaller(initialVelocity) == "number" then
		initialVelocity = vector3.Unit * initialVelocity
	end

	if state.HighFidelitySegmentSize <= 0 then
		error("Cannot set FastCastBehavior.HighFidelitySegmentSize <= 0!", 0)
	end

	local self = {
		Caster = caster,
		StateInfo = {
			UpdateConnection = nil,
			Paused = false,
			TotalRuntime = 0,
			DistanceCovered = 0,
			HighFidelitySegmentSize = state.HighFidelitySegmentSize,
			HighFidelityBehavior = state.HighFidelityBehavior,
			IsActivelySimulatingPierce = false,
			IsActivelyResimulating = false,
			CancelHighResCast = false,
			Trajectories = {
				{
					StartTime = 0,
					EndTime = -1,
					Origin = origin,
					InitialVelocity = initialVelocity,
					Acceleration = state.Acceleration,
				},
			},
		},

		RayInfo = {
			Parameters = state.RaycastParams,
			WorldRoot = workspace,
			MaxDistance = state.MaxDistance or 1000,
			CosmeticBulletObject = state.CosmeticBulletTemplate,
			CanPierceCallback = state.CanPierceFunction,
		},

		UserData = {},
	}

	if self.StateInfo.HighFidelityBehavior == 2 then
		self.StateInfo.HighFidelityBehavior = 3
	end

	if self.RayInfo.Parameters ~= nil then
		self.RayInfo.Parameters = CloneCastParams(self.RayInfo.Parameters) -- inferred equivalent call
	else
		self.RayInfo.Parameters = RaycastParams.new()
	end

	local flag = false
	if state.CosmeticBulletProvider == nil then
		if self.RayInfo.CosmeticBulletObject ~= nil then
			self.RayInfo.CosmeticBulletObject = self.RayInfo.CosmeticBulletObject:Clone()
			self.RayInfo.CosmeticBulletObject.CFrame = CFrame.new(origin, origin + vector3)
			self.RayInfo.CosmeticBulletObject.Parent = state.CosmeticBulletContainer
		end
	elseif TypeMarshaller(state.CosmeticBulletProvider) == "PartCache" then
		if self.RayInfo.CosmeticBulletObject ~= nil then
			warn("Do not define FastCastBehavior.CosmeticBulletTemplate and FastCastBehavior.CosmeticBulletProvider at the same time! The provider will be used, and CosmeticBulletTemplate will be set to nil.")
			self.RayInfo.CosmeticBulletObject = nil
			state.CosmeticBulletTemplate = nil
		end

		self.RayInfo.CosmeticBulletObject = state.CosmeticBulletProvider:GetPart()
		self.RayInfo.CosmeticBulletObject.CFrame = CFrame.new(origin, origin + vector3)
		flag = true
	else
		warn("FastCastBehavior.CosmeticBulletProvider was not an instance of the PartCache module (an external/separate model)! Are you inputting an instance created via PartCache.new? If so, are you on the latest version of PartCache? Setting FastCastBehavior.CosmeticBulletProvider to nil.")
		state.CosmeticBulletProvider = nil
	end

	local v
	if flag then
		v = state.CosmeticBulletProvider.CurrentCacheParent
	else
		v = state.CosmeticBulletContainer
	end

	if state.AutoIgnoreContainer == true and v ~= nil then
		local filterDescendantsInstances = self.RayInfo.Parameters.FilterDescendantsInstances
		if Table.find(filterDescendantsInstances, v) == nil then
			Table.insert(filterDescendantsInstances, v)
			self.RayInfo.Parameters.FilterDescendantsInstances = filterDescendantsInstances
		end
	end

	local v2 = if RunService:IsClient() then RunService.RenderStepped else RunService.Heartbeat

	setmetatable(self, ActiveCast)

	self.StateInfo.UpdateConnection = v2:Connect(function(amount)
		if self.StateInfo.Paused then return end
		PrintDebug("Casting for frame.") -- inferred equivalent call

		local trajectory = self.StateInfo.Trajectories[#self.StateInfo.Trajectories]
		if
			self.StateInfo.HighFidelityBehavior == 3
			and trajectory.Acceleration ~= Vector3.new()
			and self.StateInfo.HighFidelitySegmentSize > 0
		then
			local startTime = tick()

			if self.StateInfo.IsActivelyResimulating then
				self:Terminate()
				error("Cascading cast lag encountered! The caster attempted to perform a high fidelity cast before the previous one completed, resulting in exponential cast lag. Consider increasing HighFidelitySegmentSize.")
			end

			self.StateInfo.IsActivelyResimulating = true

			local origin = trajectory.Origin
			local difference = self.StateInfo.TotalRuntime - trajectory.StartTime
			local initialVelocity = trajectory.InitialVelocity
			local acceleration = trajectory.Acceleration
			local positionAtTime = GetPositionAtTime(difference, origin, initialVelocity, acceleration) -- inferred equivalent call
			GetVelocityAtTime(difference, initialVelocity, acceleration) -- inferred equivalent call

			local _ = self.StateInfo.TotalRuntime - trajectory.StartTime

			self.StateInfo.TotalRuntime += amount

			local difference2 = self.StateInfo.TotalRuntime - trajectory.StartTime
			local positionAtTime2 = GetPositionAtTime(difference2, origin, initialVelocity, acceleration) -- inferred equivalent call
			local velocityAtTime = GetVelocityAtTime(difference2, initialVelocity, acceleration) -- inferred equivalent call
			local difference3 = positionAtTime2 - positionAtTime

			local direction = difference3.Unit * velocityAtTime.Magnitude * amount
			local worldRoot = self.RayInfo.WorldRoot
			local raycastResult = worldRoot:Raycast(positionAtTime, direction, self.RayInfo.Parameters)

			local currentPositionAtTime = positionAtTime2

			if raycastResult ~= nil then
				currentPositionAtTime = raycastResult.Position
			end

			local distance = (currentPositionAtTime - positionAtTime).Magnitude

			self.StateInfo.TotalRuntime -= amount

			local ratio = distance / self.StateInfo.HighFidelitySegmentSize
			local count = math.floor(ratio)
			if count == 0 then
				count = 1
			end

			local amount2 = amount / count

			for i = 1, count do
				if getmetatable(self) == nil then return end
				if self.StateInfo.CancelHighResCast then
					self.StateInfo.CancelHighResCast = false
					break
				end
				PrintDebug("[" .. i .. "] Subcast of time increment " .. amount2) -- inferred equivalent call
				SimulateCast(self, amount2, true)
			end

			if getmetatable(self) == nil then return end
			self.StateInfo.IsActivelyResimulating = false

			if tick() - startTime > 0.08 then
				warn("Extreme cast lag encountered! Consider increasing HighFidelitySegmentSize.")
			end
		else
			SimulateCast(self, amount, false)
		end
	end)

	return self
end

function ActiveCast.SetStaticFastCastReference(staticFastCastReference)
	currentStaticFastCastReference = staticFastCastReference
end

local function ModifyTransformation(p, initialVelocity: Vector3?, acceleration: Vector3?, origin: Vector3?)
	local trajectories = p.StateInfo.Trajectories
	local trajectory = trajectories[#trajectories]

	if trajectory.StartTime == p.StateInfo.TotalRuntime then
		if initialVelocity == nil then
			initialVelocity = trajectory.InitialVelocity
		end
		if acceleration == nil then
			acceleration = trajectory.Acceleration
		end
		if origin == nil then
			origin = trajectory.Origin
		end

		trajectory.Origin = origin
		trajectory.InitialVelocity = initialVelocity
		trajectory.Acceleration = acceleration
	else
		trajectory.EndTime = p.StateInfo.TotalRuntime

		local v, v2 = unpack(GetLatestTrajectoryEndInfo(p)) -- inferred equivalent call

		if initialVelocity == nil then
			initialVelocity = v2
		end
		if acceleration == nil then
			acceleration = trajectory.Acceleration
		end
		if origin == nil then
			origin = v
		end
		Table.insert(p.StateInfo.Trajectories, {
			StartTime = p.StateInfo.TotalRuntime,
			EndTime = -1,
			Origin = origin,
			InitialVelocity = initialVelocity,
			Acceleration = acceleration,
		})
		p.StateInfo.CancelHighResCast = true
	end
end

function ActiveCast:SetVelocity(initialVelocity: Vector3)
	assert(
		getmetatable(self) == ActiveCast,
		("Cannot statically invoke method '%s' - It is an instance method. Call it on an instance of this class created via %s"):format(
			"SetVelocity",
			"ActiveCast.new(...)"
		)
	)
	assert(self.StateInfo.UpdateConnection ~= nil, "This ActiveCast has been terminated. It can no longer be used.")
	ModifyTransformation(self, initialVelocity, nil, nil)
end

function ActiveCast:SetAcceleration(acceleration: Vector3)
	assert(
		getmetatable(self) == ActiveCast,
		("Cannot statically invoke method '%s' - It is an instance method. Call it on an instance of this class created via %s"):format(
			"SetAcceleration",
			"ActiveCast.new(...)"
		)
	)
	assert(self.StateInfo.UpdateConnection ~= nil, "This ActiveCast has been terminated. It can no longer be used.")
	ModifyTransformation(self, nil, acceleration, nil)
end

function ActiveCast:SetPosition(position: Vector3)
	assert(
		getmetatable(self) == ActiveCast,
		("Cannot statically invoke method '%s' - It is an instance method. Call it on an instance of this class created via %s"):format(
			"SetPosition",
			"ActiveCast.new(...)"
		)
	)
	assert(self.StateInfo.UpdateConnection ~= nil, "This ActiveCast has been terminated. It can no longer be used.")
	ModifyTransformation(self, nil, nil, position)
end

function ActiveCast:GetVelocity()
	assert(
		getmetatable(self) == ActiveCast,
		("Cannot statically invoke method '%s' - It is an instance method. Call it on an instance of this class created via %s"):format(
			"GetVelocity",
			"ActiveCast.new(...)"
		)
	)
	assert(self.StateInfo.UpdateConnection ~= nil, "This ActiveCast has been terminated. It can no longer be used.")
	local trajectory = self.StateInfo.Trajectories[#self.StateInfo.Trajectories]
	return GetVelocityAtTime( -- inferred equivalent call
		self.StateInfo.TotalRuntime - trajectory.StartTime,
		trajectory.InitialVelocity,
		trajectory.Acceleration
	)
end

function ActiveCast:GetAcceleration()
	assert(
		getmetatable(self) == ActiveCast,
		("Cannot statically invoke method '%s' - It is an instance method. Call it on an instance of this class created via %s"):format(
			"GetAcceleration",
			"ActiveCast.new(...)"
		)
	)
	assert(self.StateInfo.UpdateConnection ~= nil, "This ActiveCast has been terminated. It can no longer be used.")
	local trajectory = self.StateInfo.Trajectories[#self.StateInfo.Trajectories]
	return trajectory.Acceleration
end

function ActiveCast:GetPosition()
	assert(
		getmetatable(self) == ActiveCast,
		("Cannot statically invoke method '%s' - It is an instance method. Call it on an instance of this class created via %s"):format(
			"GetPosition",
			"ActiveCast.new(...)"
		)
	)
	assert(self.StateInfo.UpdateConnection ~= nil, "This ActiveCast has been terminated. It can no longer be used.")
	local trajectory = self.StateInfo.Trajectories[#self.StateInfo.Trajectories]
	return GetPositionAtTime( -- inferred equivalent call
		self.StateInfo.TotalRuntime - trajectory.StartTime,
		trajectory.Origin,
		trajectory.InitialVelocity,
		trajectory.Acceleration
	)
end

function ActiveCast:AddVelocity(vector3: Vector3)
	assert(
		getmetatable(self) == ActiveCast,
		("Cannot statically invoke method '%s' - It is an instance method. Call it on an instance of this class created via %s"):format(
			"AddVelocity",
			"ActiveCast.new(...)"
		)
	)
	assert(self.StateInfo.UpdateConnection ~= nil, "This ActiveCast has been terminated. It can no longer be used.")
	self:SetVelocity(self:GetVelocity() + vector3)
end

function ActiveCast:AddAcceleration(vector3: Vector3)
	assert(
		getmetatable(self) == ActiveCast,
		("Cannot statically invoke method '%s' - It is an instance method. Call it on an instance of this class created via %s"):format(
			"AddAcceleration",
			"ActiveCast.new(...)"
		)
	)
	assert(self.StateInfo.UpdateConnection ~= nil, "This ActiveCast has been terminated. It can no longer be used.")
	self:SetAcceleration(self:GetAcceleration() + vector3)
end

function ActiveCast:AddPosition(vector3: Vector3)
	assert(
		getmetatable(self) == ActiveCast,
		("Cannot statically invoke method '%s' - It is an instance method. Call it on an instance of this class created via %s"):format(
			"AddPosition",
			"ActiveCast.new(...)"
		)
	)
	assert(self.StateInfo.UpdateConnection ~= nil, "This ActiveCast has been terminated. It can no longer be used.")
	self:SetPosition(self:GetPosition() + vector3)
end

function ActiveCast:Pause()
	assert(
		getmetatable(self) == ActiveCast,
		("Cannot statically invoke method '%s' - It is an instance method. Call it on an instance of this class created via %s"):format(
			"Pause",
			"ActiveCast.new(...)"
		)
	)
	assert(self.StateInfo.UpdateConnection ~= nil, "This ActiveCast has been terminated. It can no longer be used.")
	self.StateInfo.Paused = true
end

function ActiveCast:Resume()
	assert(
		getmetatable(self) == ActiveCast,
		("Cannot statically invoke method '%s' - It is an instance method. Call it on an instance of this class created via %s"):format(
			"Resume",
			"ActiveCast.new(...)"
		)
	)
	assert(self.StateInfo.UpdateConnection ~= nil, "This ActiveCast has been terminated. It can no longer be used.")
	self.StateInfo.Paused = false
end

function ActiveCast:Terminate()
	assert(
		getmetatable(self) == ActiveCast,
		("Cannot statically invoke method '%s' - It is an instance method. Call it on an instance of this class created via %s"):format(
			"Terminate",
			"ActiveCast.new(...)"
		)
	)
	assert(self.StateInfo.UpdateConnection ~= nil, "This ActiveCast has been terminated. It can no longer be used.")

	local trajectories = self.StateInfo.Trajectories
	local trajectory = trajectories[#trajectories]
	trajectory.EndTime = self.StateInfo.TotalRuntime

	self.StateInfo.UpdateConnection:Disconnect()

	self.Caster.CastTerminating:FireSync(self)

	self.StateInfo.UpdateConnection = nil

	self.Caster = nil
	self.StateInfo = nil
	self.RayInfo = nil
	self.UserData = nil
	setmetatable(self, nil)
end

return ActiveCast