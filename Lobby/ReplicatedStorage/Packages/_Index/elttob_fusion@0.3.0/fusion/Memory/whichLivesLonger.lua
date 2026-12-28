-- 3 of 3 functions are the same as in fusion 0.3.0 (dphfox/Fusion, MIT) and take their names from there

local Package = script.Parent.Parent
local Types = require(Package.Types)
local External = require(Package.External)

local function whichScopeLivesLonger(scopeA, scopeB): string
	local openSet = { scopeA, scopeB }
	local nextOpenSet = {}
	local openSetSize, nextOpenSetSize = 2, 0
	local closedSet = {}
	while openSetSize > 0 do
		for _, scope in openSet do
			closedSet[scope] = true
			for _, inScope in ipairs(scope) do
				if inScope == scopeA then
					return "definitely-b"
				elseif inScope == scopeB then
					return "definitely-a"
				elseif typeof(inScope) == "table" and inScope[1] ~= nil and closedSet[scope] == nil then
					nextOpenSetSize += 1
					nextOpenSet[nextOpenSetSize] = inScope
				end
			end
		end

		table.clear(openSet)
		openSet, nextOpenSet = nextOpenSet, openSet
		openSetSize = nextOpenSetSize
		nextOpenSetSize = 0
	end
	return "unsure"
end

local function whichLivesLonger(scopeA, a, scopeB, b)
	if External.isTimeCritical() then
		return "unsure"
	elseif scopeA == scopeB then
		for index = #scopeA, 1, -1 do
			local value = scopeA[index]
			if value == a then
				return "definitely-b"
			elseif value == b then
				return "definitely-a"
			end
		end
		return "unsure"
	end
	return whichScopeLivesLonger(scopeA, scopeB)
end

return whichLivesLonger