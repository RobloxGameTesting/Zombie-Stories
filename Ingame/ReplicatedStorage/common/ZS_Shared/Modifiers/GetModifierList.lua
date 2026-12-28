local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Fusion = require(ReplicatedStorage.Packages.Fusion)
local peek = Fusion.peek
local ModifierData = require(ReplicatedStorage.common.ZS_Shared.Data.ModifierData)

return function(scope)
	local modifierList = {}

	local function turnOnModifier(key): boolean
		local modifierData = ModifierData[key]
		if not modifierData or not modifierList[key] then
			return false
		end

		for k, modifier in modifierList do
			local modifierData2 = ModifierData[k]
			if modifierData2.Grouping == modifierData.Grouping then
				modifier.IsActive:set(false)
			end
		end

		modifierList[key].IsActive:set(true)
		return true
	end

	for k, _ in ModifierData do
		modifierList[k] = {
			IsLocked = scope:Value(false),
			IsActive = scope:Value(false),
		}
	end

	local function activateModifier(p: string)
		return turnOnModifier(p)
	end

	local function deactivateModifier(key: string): boolean
		local modifier = modifierList[key]
		if not modifier then
			return false
		end
		modifier.IsActive:set(false)
		return true
	end

	local function toggleModifier(key: string)
		local modifier = modifierList[key]
		if not modifier then
			return false
		end
		if peek(modifier.IsActive) then
			modifier.IsActive:set(false)
			return true
		end
		return turnOnModifier(key)
	end

	local function getSelected()
		local selected = {}
		for k, modifier in modifierList do
			if peek(modifier.IsActive) then
				selected[k] = true
			end
		end
		return selected
	end

	local function clear()
		for _, modifier in modifierList do
			modifier.IsActive:set(false)
		end
	end

	local function isGroupActive(grouping: string, callback): boolean
		for k, modifier in modifierList do
			local modifierData = ModifierData[k]
			if modifierData and modifierData.Grouping == grouping and callback(modifier.IsActive) then
				return true
			end
		end
		return false
	end

	return {
		ModifierList = modifierList,
		ActivateModifier = activateModifier,
		DeactivateModifier = deactivateModifier,
		ToggleModifier = toggleModifier,
		GetSelected = getSelected,
		Clear = clear,
		IsGroupActive = isGroupActive,
	}
end