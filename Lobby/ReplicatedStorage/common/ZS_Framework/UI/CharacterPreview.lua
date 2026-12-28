local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local AvatarProvider = require(script.Parent.MarauderLoading.AvatarProvider)
local DragYaw = require(script.Parent.DragYaw)
local WepConfig = require(ReplicatedStorage.common.WepConfig)

local CharacterPreview = {}
CharacterPreview.__index = CharacterPreview

local v = {
	HumanoidRootPart = true,
	Head = true,
	Torso = true,
	["Left Arm"] = true,
	["Right Arm"] = true,
	["Left Leg"] = true,
	["Right Leg"] = true,
}

local function cloneModel(model)
	if not model or not model:IsA("Model") then
		return nil
	end
	local archivable = model.Archivable
	model.Archivable = true
	local success, result = pcall(function()
		return model:Clone()
	end)
	model.Archivable = archivable
	return if success and result and result:IsA("Model") then result else nil
end

local function jointParts(instance) -- 1 equivalent call inferred from this helper
	if instance:IsA("JointInstance") or instance:IsA("WeldConstraint") then
		return instance.Part0, instance.Part1
	end
	return nil, nil
end

local function motorKey(motor6D): string
	local part0 = motor6D.Part0
	local part1 = motor6D.Part1
	return table.concat({ motor6D.Name, part0 and part0.Name or "", part1 and part1.Name or "" }, "|")
end

local function neutralizeFromTemplate(instance, instance2)
	local humanoidRootPart = instance:FindFirstChild("HumanoidRootPart")
	local humanoidRootPart2 = instance2 and instance2:FindFirstChild("HumanoidRootPart")
	if
		not (
			humanoidRootPart
			and humanoidRootPart:IsA("BasePart")
			and humanoidRootPart2
			and humanoidRootPart2:IsA("BasePart")
		)
	then
		if humanoidRootPart and humanoidRootPart:IsA("BasePart") then
			instance:PivotTo(CFrame.new())
		end
		for _, motor6D in ipairs(instance:GetDescendants()) do
			if motor6D:IsA("Motor6D") then
				motor6D.Transform = CFrame.new()
			end
		end
		return
	end
	local localCFrames = {}
	for childName in pairs(v) do
		local part = instance2:FindFirstChild(childName)
		if part and part:IsA("BasePart") then
			localCFrames[childName] = humanoidRootPart2.CFrame:ToObjectSpace(part.CFrame)
		end
	end

	local list = {}
	for _, descendant in ipairs(instance:GetDescendants()) do
		local part0, part1 = jointParts(descendant) -- inferred equivalent call
		if part0 and part1 then
			if part0:IsDescendantOf(instance) and part1:IsDescendantOf(instance) then
				table.insert(list, {
					part0 = part0,
					part1 = part1,
					relative = part0.CFrame:ToObjectSpace(part1.CFrame),
				})
			else
				descendant:Destroy()
			end
		end
	end

	local motor6Ds = {}
	for _, motor6D in ipairs(instance2:GetDescendants()) do
		if motor6D:IsA("Motor6D") then
			motor6Ds[motorKey(motor6D)] = motor6D
		end
	end
	for _, motor6D in ipairs(instance:GetDescendants()) do
		if motor6D:IsA("Motor6D") then
			local motor6D2 = motor6Ds[motorKey(motor6D)]
			if motor6D2 then
				motor6D.C0 = motor6D2.C0
				motor6D.C1 = motor6D2.C1
			end
			motor6D.Transform = CFrame.new()
		end
	end

	local partSet = {}
	for childName in pairs(v) do
		local part = instance:FindFirstChild(childName)
		local cframe = localCFrames[childName]
		if part and part:IsA("BasePart") and cframe then
			part.CFrame = cframe
			partSet[part] = true
		end
	end
	humanoidRootPart.CFrame = CFrame.new()
	partSet[humanoidRootPart] = true

	local changed = true
	while changed do
		changed = false
		for _, item in ipairs(list) do
			local part0 = item.part0
			local part1 = item.part1
			if part0.Parent and part1.Parent then
				if partSet[part0] and not partSet[part1] then
					part1.CFrame = part0.CFrame * item.relative
					partSet[part1] = true
					changed = true
				elseif partSet[part1] and not partSet[part0] then
					part0.CFrame = part1.CFrame * item.relative:Inverse()
					partSet[part0] = true
					changed = true
				end
			end
		end
	end

	for _, part in ipairs(instance:GetDescendants()) do
		if part:IsA("BasePart") and not partSet[part] then
			part:Destroy()
		end
	end
end

local function sanitizeRig(model)
	for _, childName in ipairs({ "Vehicle", "Animate", "LoadoutModel" }) do
		local child = model:FindFirstChild(childName)
		if child then
			child:Destroy()
		end
	end

	for _, descendant in ipairs(model:GetDescendants()) do
		if
			descendant:IsA("LuaSourceContainer")
			or descendant:IsA("Tool")
			or descendant:IsA("Sound")
			or descendant:IsA("ParticleEmitter")
			or descendant:IsA("Trail")
			or descendant:IsA("Beam")
			or descendant:IsA("Smoke")
			or descendant:IsA("Fire")
			or descendant:IsA("Sparkles")
			or descendant:IsA("BodyMover")
			or descendant:IsA("LinearVelocity")
			or descendant:IsA("AngularVelocity")
			or descendant:IsA("VectorForce")
			or descendant:IsA("AlignPosition")
			or descendant:IsA("AlignOrientation")
		then
			descendant:Destroy()
		elseif descendant:IsA("BasePart") then
			descendant.Anchored = false
			descendant.CanCollide = false
			descendant.CanTouch = false
			descendant.CanQuery = false
			descendant.Massless = true
			descendant.AssemblyLinearVelocity = Vector3.zero
			descendant.AssemblyAngularVelocity = Vector3.zero
		end
	end

	local humanoid = model:FindFirstChildOfClass("Humanoid")
	if humanoid then
		humanoid.AutoRotate = false
		humanoid.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
		humanoid.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
		humanoid.NameDisplayDistance = 0
	end

	local humanoidRootPart = model:FindFirstChild("HumanoidRootPart")
	if humanoidRootPart and humanoidRootPart:IsA("BasePart") then
		humanoidRootPart.Anchored = true
		model.PrimaryPart = humanoidRootPart
	end
	model.Archivable = true
	return model
end

local function createCanonicalRig(userId, appearanceSource, hasHolsterWeapons)
	local model = cloneModel(appearanceSource)
	if hasHolsterWeapons then
		local holsterCosmetics = model and model:FindFirstChild("HolsterCosmetics")
		if holsterCosmetics then
			holsterCosmetics:Destroy()
		end
	end
	local r6Clone = AvatarProvider.GetR6Clone(userId) or AvatarProvider.GetFallbackR6Clone()

	local v = model or r6Clone and r6Clone:Clone()
	if not v then
		return nil
	end
	if r6Clone then
		neutralizeFromTemplate(v, r6Clone)
	else
		neutralizeFromTemplate(v, v)
	end
	if r6Clone then
		r6Clone:Destroy()
	end
	return sanitizeRig(v)
end

local function cleanViewmodel(previewWeapon): Instance?
	for _, child in ipairs(previewWeapon:GetChildren()) do
		if
			child.Name ~= "KeyParts"
			and child.Name ~= "Weapon"
			and child.Name ~= "Attachments"
			and child.Name ~= "GlobalParts"
			and child.Name ~= "Animations"
		then
			child:Destroy()
		end
	end

	local keyParts = previewWeapon:FindFirstChild("KeyParts")
	if not keyParts then
		return nil
	end
	local mag2 = keyParts:FindFirstChild("Mag2")
	if mag2 then
		mag2:Destroy()
	end
	local viewCenter = keyParts:FindFirstChild("ViewCenter")
	if viewCenter and viewCenter:IsA("BasePart") then
		previewWeapon.PrimaryPart = viewCenter
	end
	return keyParts:FindFirstChild("Handle")
end

local function scaleModel(previewWeapon, worldScaleValue)
	for _, descendant in ipairs(previewWeapon:GetDescendants()) do
		if descendant:IsA("BasePart") then
			descendant.Size *= worldScaleValue
		elseif descendant:IsA("JointInstance") and descendant.Name ~= "Grip" then
			descendant.C0 = descendant.C0 - descendant.C0.Position + descendant.C0.Position * worldScaleValue
			descendant.C1 = descendant.C1 - descendant.C1.Position + descendant.C1.Position * worldScaleValue
		end
	end
end

local function getRootCenteredExtents(previewModel)
	local pivot = previewModel:GetPivot()
	local minY = math.huge
	local maxY = -math.huge
	local maxMagnitude = 0
	for _, part in ipairs(previewModel:GetDescendants()) do
		if part:IsA("BasePart") and part.Name ~= "PreviewPivot" then
			local halfSize = part.Size * 0.5
			for i = -1, 1, 2 do
				for j = -1, 1, 2 do
					for k = -1, 1, 2 do
						local localPoint = pivot:PointToObjectSpace(
							part.CFrame:PointToWorldSpace(
								Vector3.new(halfSize.X * i, halfSize.Y * j, halfSize.Z * k)
							)
						)
						minY = math.min(minY, localPoint.Y)
						maxY = math.max(maxY, localPoint.Y)
						maxMagnitude = math.max(maxMagnitude, Vector2.new(localPoint.X, localPoint.Z).Magnitude)
					end
				end
			end
		end
	end
	if minY == math.huge then
		return -3, 3, 3
	end
	return minY, maxY, math.max(maxMagnitude, 0.1)
end

function CharacterPreview:_playAnimation(animation)
	if self.destroyed or not animation or not animation:IsA("Animation") or not self.rig then
		return
	end
	local humanoid = self.rig:FindFirstChildOfClass("Humanoid")
	if not humanoid then
		return
	end
	local animator = humanoid:FindFirstChildOfClass("Animator") or Instance.new("Animator")
	animator.Parent = humanoid
	local success, result = pcall(function()
		return animator:LoadAnimation(animation)
	end)
	if not success or not result or self.destroyed then
		return
	end
	if self.animationTrack then
		pcall(function()
			self.animationTrack:Stop(0.1)
		end)
	end
	result.Looped = true
	result:Play(0.1)
	self.animationTrack = result
end

function CharacterPreview:_fitCamera()
	local viewport = self.viewport
	local previewModel = self.previewModel
	local camera = self.camera

	if
		self.destroyed
		or not viewport
		or not previewModel
		or not camera
		or viewport.AbsoluteSize.X <= 0
		or viewport.AbsoluteSize.Y <= 0
	then
		return
	end

	local rootCenteredExtents, v, v2 = getRootCenteredExtents(previewModel)
	local clamped = math.max(v - rootCenteredExtents, 0.1)
	local y = (rootCenteredExtents + v) * 0.5 + clamped * (self.focusOffset or 0.08)
	local max = math.max(v - y, y - rootCenteredExtents)
	local angle = math.rad(camera.FieldOfView * 0.5)
	local ratio = viewport.AbsoluteSize.X / viewport.AbsoluteSize.Y
	local angle2 = math.atan(math.tan(angle) * ratio)
	local sum = v2 + v2 / math.tan(angle2)
	local sum2 = v2 + max / math.tan(angle)
	local z = math.max(sum, sum2) * (self.cameraPadding or 1.04)
	local vector3 = Vector3.new(0, y, 0)
	camera.CFrame = CFrame.lookAt(Vector3.new(0, y, z), vector3)
end

function CharacterPreview:_applyRotation()
	if not self.destroyed and self.previewModel and self.previewModel.Parent then
		self.previewModel:PivotTo(CFrame.Angles(0, self.yaw, 0))
	end
end

function CharacterPreview:_bindDrag()
	self.drag = DragYaw.bind({
		Surface = self.viewport,
		Sensitivity = self.dragSensitivity,
		InitialYaw = self.yaw,
		OnChanged = function(yaw)
			self.yaw = yaw
			self:_applyRotation()
		end,
	})
end

function CharacterPreview:_attachWeapon()
	if self.destroyed or not self.weaponName or not self.rig then
		return
	end
	local rig = self.rig
	WepConfig:StreamViewmodel(self.weaponName)
		:andThen(function(instance)
			if self.destroyed or not rig.Parent then
				return
			end
			local previewWeapon = instance:Clone()
			local weaponConfig = WepConfig:GetWeaponConfig(self.weaponId or self.weaponName)
			local part = cleanViewmodel(previewWeapon)
			if not part or not part:IsA("BasePart") then
				previewWeapon:Destroy()
				return
			end
			scaleModel(previewWeapon, weaponConfig and weaponConfig.WorldScaleValue or 1)

			local rightArm = rig:FindFirstChild("Right Arm") or rig:FindFirstChild("RightHand")
			if not rightArm or not rightArm:IsA("BasePart") then
				previewWeapon:Destroy()
				return
			end
			local grip = part:FindFirstChild("Grip")
			if grip and grip:IsA("Motor6D") then
				local bodyPart = grip:FindFirstChild("BodyPart")

				local rigPart = bodyPart and bodyPart:IsA("StringValue") and rig:FindFirstChild(bodyPart.Value)
				grip.Part0 = if rigPart and rigPart:IsA("BasePart") then rigPart else rightArm
				grip.Part1 = part
				grip.Parent = rightArm
			else
				local part0 = rightArm
				if grip and grip:IsA("StringValue") then
					local rigPart = rig:FindFirstChild(grip.Value)
					if rigPart and rigPart:IsA("BasePart") then
						part0 = rigPart
					end
				end
				if grip then
					grip:Destroy()
				end
				local grip2 = Instance.new("Motor6D")
				grip2.Name = "Grip"
				grip2.Part0 = part0
				grip2.Part1 = part
				grip2.C0 = CFrame.new(0, -1.1, -0.2) * CFrame.Angles(math.pi, 0, 0)
				grip2.Parent = rightArm
			end
			previewWeapon.Name = "PreviewWeapon"
			previewWeapon.Parent = rig

			local v
			if weaponConfig and weaponConfig.UseIdleForPreview then
				local animations = previewWeapon:FindFirstChild("Animations")
				local _3p = animations and animations:FindFirstChild("3P")
				v = _3p and _3p:FindFirstChild("Idle3P")
			end
			if not v and self.animations then
				local childName = weaponConfig and weaponConfig.IsMelee and "StandingMeleeV1" or "StandingGunV1"
				v = self.animations:FindFirstChild(childName)
			end
			self:_playAnimation(v)
			task.defer(function()
				if self.destroyed then
					return
				end
				RunService.RenderStepped:Wait()
				RunService.RenderStepped:Wait()
				self:_fitCamera()
			end)
		end)
		:catch(function() end)
end

function CharacterPreview:_attachHolsters()
	if self.destroyed or not self.rig or not self.holsterWeapons or not self.attachHolster then
		return
	end
	local rig = self.rig
	local holsterCosmetics = Instance.new("Folder")
	holsterCosmetics.Name = "HolsterCosmetics"
	holsterCosmetics.Parent = rig
	for removeHolster, holsterWeapon in pairs(self.holsterWeapons) do
		if not table.find(self.removeHolsters, removeHolster) then
			WepConfig:StreamViewmodel(holsterWeapon)
				:andThen(function(instance)
					if self.destroyed or not rig.Parent then
						instance:Destroy()
						return
					end
					local success, result = pcall(self.attachHolster, instance, rig, removeHolster, holsterCosmetics)
					if not success or not result then
						instance:Destroy()
						return
					end
					self:_fitCamera()
				end)
				:catch(function() end)
		end
	end
end

function CharacterPreview:_build()
	local canonicalRig = createCanonicalRig(self.userId, self.appearanceSource, self.holsterWeapons ~= nil)
	if self.destroyed then
		if canonicalRig then
			canonicalRig:Destroy()
		end
		return
	end
	if not canonicalRig then
		return
	end
	self.rig = canonicalRig

	local holsterCosmetics = canonicalRig:FindFirstChild("HolsterCosmetics")
	for _, childName in ipairs(self.removeHolsters) do
		local holsterCosmetic = holsterCosmetics and holsterCosmetics:FindFirstChild(childName)
		if holsterCosmetic then
			holsterCosmetic:Destroy()
		end
	end

	local worldModel = Instance.new("WorldModel")
	worldModel.Name = self.worldName
	self.world = worldModel

	local centeredCharacter = Instance.new("Model")
	centeredCharacter.Name = "CenteredCharacter"
	centeredCharacter.Parent = worldModel
	canonicalRig.Parent = centeredCharacter
	local previewPivot = Instance.new("Part")
	previewPivot.Name = "PreviewPivot"
	previewPivot.Size = Vector3.new(0.05, 0.05, 0.05)
	previewPivot.CFrame = CFrame.new()
	previewPivot.Transparency = 1
	previewPivot.Anchored = true
	previewPivot.CanCollide = false
	previewPivot.CanTouch = false
	previewPivot.CanQuery = false
	previewPivot.Parent = centeredCharacter
	centeredCharacter.PrimaryPart = previewPivot
	self.previewModel = centeredCharacter

	local characterPreviewCamera = Instance.new("Camera")
	characterPreviewCamera.Name = "CharacterPreviewCamera"
	characterPreviewCamera.FieldOfView = self.fieldOfView
	characterPreviewCamera.Parent = self.viewport
	self.camera = characterPreviewCamera
	worldModel.Parent = self.viewport
	self.viewport.CurrentCamera = characterPreviewCamera

	self:_playAnimation(self.animations and self.animations:FindFirstChild("StandingGunV1"))
	self:_applyRotation()
	self:_bindDrag()

	for _ = 1, 2 do
		if self.viewport.AbsoluteSize.X > 0 and self.viewport.AbsoluteSize.Y > 0 then
			break
		end
		RunService.RenderStepped:Wait()
	end
	if self.destroyed then
		return
	end
	RunService.RenderStepped:Wait()
	self:_fitCamera()
	self:_attachHolsters()
	self:_attachWeapon()
	if self.onReady then
		task.defer(self.onReady, self)
	end
end

function CharacterPreview:Destroy()
	if self.destroyed then
		return
	end
	self.destroyed = true
	if self.drag then
		self.drag:Destroy()
		self.drag = nil
	end
	for _, connection in ipairs(self.connections) do
		connection:Disconnect()
	end
	table.clear(self.connections)
	if self.animationTrack then
		pcall(function()
			self.animationTrack:Stop(0)
		end)
		self.animationTrack = nil
	end
	if self.viewport and self.viewport.CurrentCamera == self.camera then
		self.viewport.CurrentCamera = nil
	end
	if self.world then
		self.world:Destroy()
		self.world = nil
	end
	if self.camera then
		self.camera:Destroy()
		self.camera = nil
	end
	self.rig = nil
	self.previewModel = nil
end

function CharacterPreview.Mount(player)
	assert(type(player) == "table", "CharacterPreview.Mount requires a config table")
	assert(player.ViewportFrame and player.ViewportFrame:IsA("ViewportFrame"), "ViewportFrame is required")

	local self = setmetatable({
		viewport = player.ViewportFrame,
		userId = tonumber(player.UserId) or 0,
		appearanceSource = player.AppearanceSource,
		weaponId = player.WeaponId,
		weaponName = player.WeaponName,
		animations = player.Animations,
		worldName = player.WorldName or "CharacterPreviewWorld",
		fieldOfView = tonumber(player.FieldOfView) or 35,
		cameraPadding = tonumber(player.CameraPadding) or 1.04,
		focusOffset = tonumber(player.FocusOffset) or 0.08,
		dragSensitivity = tonumber(player.DragSensitivity) or 0.012,
		yaw = tonumber(player.InitialYaw) or math.pi,
		removeHolsters = player.RemoveHolsters or { "HolsterPrimary" },

		holsterWeapons = player.HolsterWeapons,
		attachHolster = player.AttachHolster,
		onReady = player.OnReady,
		connections = {},
		destroyed = false,
	}, CharacterPreview)

	task.spawn(function()
		self:_build()
	end)
	return self
end

return CharacterPreview