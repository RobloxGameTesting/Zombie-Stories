local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Fusion = require(ReplicatedStorage.Packages.Fusion)
local Theme = require("../../Theme")

return function(p)
	local scope = p.scope

	local computed = scope:Computed(function(use)
		if use(p.Quest.IsCompleted) then
			return Theme.Menu.Positive
		end
		if use(p.Quest.IsBonus or false) then
			return Theme.Menu.Accent
		end
		return Theme.Menu.Border
	end)

	local scopeComputed = scope:Computed(function(use)
		return if use(p.Quest.IsCompleted) then Theme.Menu.Positive else Theme.Menu.Accent
	end)

	local computed2 = scope:Computed(function(use)
		return if use(p.Quest.IsCompleted) then Theme.Menu.Panel else Theme.Menu.PanelDeep
	end)

	local computed3 = scope:Computed(function(use)
		return if use(p.Quest.IsCompleted) then Theme.Menu.TextMuted else Theme.Menu.Text
	end)

	return computed, scopeComputed, computed2, computed3
end