local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Packages = ReplicatedStorage.Packages
local Children = require(Packages.Fusion).Children

local SkillConfig = require(ReplicatedStorage.common.skillTree.config.SkillConfig)
local SkillTreeData = require(ReplicatedStorage.common.skillTree.SkillTreeData)
local Controls = require("../Controls/Controls")
local Costs = require("../Costs/Costs")

return function(data)
	local scope = data.scope

	local costs = scope:Computed(function(use)
		local selectedSkillId = use(data.SelectedSkillId)
		if not selectedSkillId then
			return {}
		end

		local skill = SkillConfig.getSkill(selectedSkillId)
		if not skill or not skill.costs then
			return {}
		end

		local currentRank = data.CurrentRank and use(data.CurrentRank) or 0
		local v = currentRank + 1

		if currentRank >= skill.maxRank then
			return {}
		end

		local firstRankOnlyCostSet = {}
		if skill.firstRankOnlyCosts then
			for _, firstRankOnlyCost in skill.firstRankOnlyCosts do
				firstRankOnlyCostSet[firstRankOnlyCost] = true
			end
		end

		local result = {}
		for _, cost in skill.costs do
			if firstRankOnlyCostSet[cost.type] and v > 1 then
				continue
			end

			local amount = cost.amount
			if cost.type ~= "SP" then
				amount = math.floor(cost.amount * v)
			end

			table.insert(result, {
				type = cost.type,
				amount = amount,
			})
		end

		return result
	end)

	local buyEnabled = scope:Computed(function(use): boolean
		local currentCosts = use(costs)
		if #currentCosts == 0 then
			return false
		end
		for _, currentCost in currentCosts do
			if currentCost.type == "SP" and use(SkillTreeData.SP) < currentCost.amount then
				return false
			end
		end

		return true
	end)
	local visible = scope:Computed(function(use)
		local visible = data.Visible
		return visible == nil or use(visible)
	end)

	return scope:New("Frame")({
		Name = "SkillsUI",
		AnchorPoint = Vector2.new(0.5, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Position = UDim2.fromScale(0.5, 1),
		Size = UDim2.fromScale(1, 0.2),
		Visible = visible,
		[Children] = {
			scope:New("UIListLayout")({
				Name = "UIListLayout",
				HorizontalAlignment = Enum.HorizontalAlignment.Center,
				SortOrder = Enum.SortOrder.LayoutOrder,
			}),

			Costs({
				scope = scope,
				Costs = costs,
			}),

			Controls({
				scope = scope,
				OnBuy = data.OnBuy,
				OnExit = data.OnExit,
				BuyEnabled = buyEnabled,
			}),
		},
	})
end