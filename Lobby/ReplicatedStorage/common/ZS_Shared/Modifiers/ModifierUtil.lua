local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ModifierData = require(ReplicatedStorage.common.ZS_Shared.Data.ModifierData)
local ModifierGroupData = require(ReplicatedStorage.common.ZS_Shared.Data.ModifierGroupData)

local ModifierUtil = {}

function ModifierUtil.AreModifiersDisabled(key: string?, p: number?): boolean
	local StoryData = require(ReplicatedStorage.common.StoryData)
	local storyData = key and StoryData[key]
	local chapter = storyData and storyData.Chapters and storyData.Chapters[tonumber(p) or 0]
	return chapter ~= nil and chapter.DisableModifiers == true
end

function ModifierUtil.IsAvailable(key: string, p: number?): boolean
	local modifierData = ModifierData[key]
	if not modifierData or ReplicatedStorage:GetAttribute("ModifierDisabled_" .. key) == true then
		return false
	end
	if ReplicatedStorage:GetAttribute("ModifierForced_" .. key) == true then
		local GameState = require(ReplicatedStorage.common.ZS_Shared.Data.GameState)
		if game:GetService("RunService"):IsStudio() or GameState.Data.IsTestUniverse then
			return true
		end
	end
	if modifierData.InDev then
		return false
	end
	p = p or workspace:GetServerTimeNow()
	return (modifierData.ActiveFrom == nil or p >= modifierData.ActiveFrom)
		and (modifierData.ActiveUntil == nil or p <= modifierData.ActiveUntil)
end

function ModifierUtil.GetGroupingIcon(grouping)
	if not grouping then return nil end
	return ModifierGroupData[grouping]
end

function ModifierUtil.GetModifierIcon(key)
	local modifierData = ModifierData[key]
	if not modifierData then return nil end
	return modifierData.Icon or ModifierUtil.GetGroupingIcon(modifierData.Grouping or modifierData.Group)
end

function ModifierUtil.GetModifierStatText(key)
	local modifierData = ModifierData[key]
	if not modifierData then return "" end
	if modifierData.StatText then return modifierData.StatText end

	if modifierData.VariableAdditions then
		for k, variableAddition in pairs(modifierData.VariableAdditions) do
			if k:find("Rate") or k:find("Speed") or k:find("Health") then
				if variableAddition > 0 then
					return "+" .. math.floor(variableAddition * 100) .. "%"
				end
				return math.floor(variableAddition * 100) .. "%"
			end
		end
	end

	if modifierData.VariableSets and modifierData.VariableSets.HeadshotOnly then
		return "HEAD"
	end

	return ""
end

return ModifierUtil