local coreTiers = {
	{ "core1", "core2", "core3", "core4", "core5" },
}

local combatTiers = {
	{ "steadyAim", "fastHands" },
	{ "deepPockets", "quickInteract", "sleightSwitch", "meleeTempo" },
	{ "fury", "deadEye", "parryMaster" },
	{ "quickDraw" },
}

local survivalTiers = {
	{ "thickSkin", "grit" },
	{ "adrenaline", "ironWill", "desperateSprint" },
	{ "secondChance", "swanSong", "secondWind", "lastStand" },
	{ "theSpartan" },
}

local positions = {}

for i, key in coreTiers[1] do
	positions[key] = {
		row = (i - 1) * 1.5,
		column = 0,
	}
end

for k, survivalTier in survivalTiers do
	local len = #survivalTier

	for i, key in survivalTier do
		local difference = (len - 1) / 2 - (i - 1)
		positions[key] = {
			row = 1.5 + difference,
			column = -k,
		}
	end
end

for column, combatTier in combatTiers do
	local len = #combatTier

	for i, key in combatTier do
		local difference = (len - 1) / 2 - (i - 1)
		positions[key] = {
			row = 3 + difference,
			column = column,
		}
	end
end

return {
	positions = positions,
	combatTiers = combatTiers,
	survivalTiers = survivalTiers,
	coreTiers = coreTiers,
	getPosition = function(key: string)
		return positions[key]
	end,

	getTierInfo = function(p: string)
		for tier, combatTier in combatTiers do
			for _, v in combatTier do
				if v == p then
					return { branch = "combat", tier = tier }
				end
			end
		end
		for tier, survivalTier in survivalTiers do
			for _, v in survivalTier do
				if v == p then
					return { branch = "survival", tier = tier }
				end
			end
		end
		for _, v in coreTiers[1] do
			if v == p then
				return { branch = "core", tier = 0 }
			end
		end
		return nil
	end,
}