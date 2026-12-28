local RunService = game:GetService("RunService")

local last = Enum.RenderPriority.Last.Value

local ViewmodelManager = {}

ViewmodelManager.Equipped = {}
ViewmodelManager.ArmAssignments = { Right = nil, Left = nil }
ViewmodelManager.Initialized = false
ViewmodelManager.RenderStepBound = false

function ViewmodelManager:Equip(weapon, armRequest: string, priority: number)
	if not weapon or not weapon.Viewmodel then
		warn("[ViewmodelManager] Cannot equip weapon without viewmodel")
		return
	end

	local v = {
		Weapon = weapon,
		Viewmodel = weapon.Viewmodel,
		ArmRequest = armRequest or "Both",
		Priority = priority or 10,
		GrantedArms = { Right = false, Left = false },
		State = "Hidden",
		PreviousState = nil,
	}

	self.Equipped[weapon] = v

	if weapon.Viewmodel.ManagedByManager ~= nil then
		weapon.Viewmodel.ManagedByManager = true
	end

	self:ResolveArmConflicts()

	self:EnsureRenderStep()
end

function ViewmodelManager:Unequip(key)
	local entry = self.Equipped[key]
	if not entry then
		return
	end

	if self.ArmAssignments.Right == key then
		self.ArmAssignments.Right = nil
	end
	if self.ArmAssignments.Left == key then
		self.ArmAssignments.Left = nil
	end

	if entry.Viewmodel and entry.Viewmodel.ManagedByManager ~= nil then
		entry.Viewmodel.ManagedByManager = false
	end

	self.Equipped[key] = nil

	self:ResolveArmConflicts()

	if next(self.Equipped) == nil then
		self:UnbindRenderStep()
	end
end

function ViewmodelManager:SetPriority(key, priority: number)
	local entry = self.Equipped[key]
	if not entry then
		warn("[ViewmodelManager] Cannot set priority - weapon not equipped")
		return
	end

	entry.Priority = priority
	self:ResolveArmConflicts()
end

function ViewmodelManager:SetArmRequest(key, armRequest: string)
	local entry = self.Equipped[key]
	if not entry then
		warn("[ViewmodelManager] Cannot set arm request - weapon not equipped")
		return
	end

	entry.ArmRequest = armRequest
	self:ResolveArmConflicts()
end

function ViewmodelManager:GetState(key)
	local entry = self.Equipped[key]
	return entry and entry.State or nil
end

function ViewmodelManager:GetGrantedArms(key)
	local entry = self.Equipped[key]
	return entry and entry.GrantedArms or nil
end

function ViewmodelManager:IsArmAvailable(key: string): boolean
	return self.ArmAssignments[key] == nil
end

function ViewmodelManager:GetWeaponWithArm(key: string)
	return self.ArmAssignments[key]
end

function ViewmodelManager:GetEquippedWeapons()
	local equippedWeapons = {}
	for equippedWeapon, _ in self.Equipped do
		table.insert(equippedWeapons, equippedWeapon)
	end
	return equippedWeapons
end

function ViewmodelManager:GetEntry(key)
	return self.Equipped[key]
end

function ViewmodelManager:ResolveArmConflicts()
	self.ArmAssignments = { Right = nil, Left = nil }

	local sorted = self:GetSortedByPriority()

	for _, v in ipairs(sorted) do
		local grantedArms = self:TryGrantArms(v.ArmRequest)
		v.GrantedArms = grantedArms
		v.PreviousState = v.State
		v.State = self:ComputeState(v.ArmRequest, grantedArms)
	end
end

function ViewmodelManager:GetSortedByPriority()
	local sorted = {}
	for _, v in self.Equipped do
		table.insert(sorted, v)
	end

	table.sort(sorted, function(a, b)
		return a.Priority > b.Priority
	end)

	return sorted
end

function ViewmodelManager:TryGrantArms(armRequest: string)
	local state = { Right = false, Left = false }

	if armRequest == "Both" then
		if self.ArmAssignments.Right == nil and self.ArmAssignments.Left == nil then
			state.Right = true
			state.Left = true
		elseif self.ArmAssignments.Right == nil then
			state.Right = true
		elseif self.ArmAssignments.Left == nil then
			state.Left = true
		end
	elseif armRequest == "Right" then
		if self.ArmAssignments.Right == nil then
			state.Right = true
		end
	elseif armRequest == "Left" then
		if self.ArmAssignments.Left == nil then
			state.Left = true
		end
	elseif armRequest == "Either" then
		if self.ArmAssignments.Right == nil then
			state.Right = true
		elseif self.ArmAssignments.Left == nil then
			state.Left = true
		end
	end

	return state
end

function ViewmodelManager:ComputeState(armRequest: string, grantedArms): string
	local right = grantedArms.Right
	local left = grantedArms.Left
	local v = right or left
	local v2 = right and left

	if armRequest == "Both" then
		if v2 then
			return "Full"
		elseif v then
			return "OneHanded"
		end
		return "Lowered"
	end

	if armRequest == "Right" then
		if right then
			return "Full"
		end
		return "Lowered"
	end

	if armRequest == "Left" then
		if left then
			return "Full"
		end
		return "Lowered"
	end

	if armRequest == "Either" then
		if v then
			return "Full"
		end
		return "Lowered"
	end

	return "Hidden"
end

function ViewmodelManager:ResolveArmConflicts()
	self.ArmAssignments = { Right = nil, Left = nil }

	local sorted = self:GetSortedByPriority()

	for _, v in ipairs(sorted) do
		local grantedArms = { Right = false, Left = false }
		local armRequest = v.ArmRequest

		if armRequest == "Both" then
			if self.ArmAssignments.Right == nil and self.ArmAssignments.Left == nil then
				grantedArms.Right = true
				grantedArms.Left = true
				self.ArmAssignments.Right = v.Weapon
				self.ArmAssignments.Left = v.Weapon
			elseif self.ArmAssignments.Right == nil then
				grantedArms.Right = true
				self.ArmAssignments.Right = v.Weapon
			elseif self.ArmAssignments.Left == nil then
				grantedArms.Left = true
				self.ArmAssignments.Left = v.Weapon
			end
		elseif armRequest == "Right" then
			if self.ArmAssignments.Right == nil then
				grantedArms.Right = true
				self.ArmAssignments.Right = v.Weapon
			end
		elseif armRequest == "Left" then
			if self.ArmAssignments.Left == nil then
				grantedArms.Left = true
				self.ArmAssignments.Left = v.Weapon
			end
		elseif armRequest == "Either" then
			if self.ArmAssignments.Right == nil then
				grantedArms.Right = true
				self.ArmAssignments.Right = v.Weapon
			elseif self.ArmAssignments.Left == nil then
				grantedArms.Left = true
				self.ArmAssignments.Left = v.Weapon
			end
		end

		v.GrantedArms = grantedArms
		v.PreviousState = v.State
		v.State = self:ComputeState(armRequest, grantedArms)

		local viewmodel = v.Viewmodel
		if viewmodel and viewmodel.ApplyManagerState then
			viewmodel:ApplyManagerState(v.State, v.GrantedArms)
		end
	end
end

function ViewmodelManager:EnsureRenderStep()
	if self.RenderStepBound then
		return
	end

	self.RenderStepBound = true
	RunService:BindToRenderStep("ViewmodelManager", last - 1, function(dt)
		self:Update(dt)
	end)
end

function ViewmodelManager:UnbindRenderStep()
	if not self.RenderStepBound then
		return
	end

	self.RenderStepBound = false
	RunService:UnbindFromRenderStep("ViewmodelManager")
end

function ViewmodelManager:Update(_: number)
	for _, v in self.Equipped do
		local viewmodel = v.Viewmodel

		if viewmodel and viewmodel.ApplyManagerState then
			viewmodel:ApplyManagerState(v.State, v.GrantedArms)
		end
	end
end

function ViewmodelManager:Init()
	if self.Initialized then
		return
	end
	self.Initialized = true
end

return ViewmodelManager