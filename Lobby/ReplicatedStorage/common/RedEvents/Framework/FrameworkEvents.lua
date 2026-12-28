local Red = require(game.ReplicatedStorage.Packages.Red)
local Guard = require(game.ReplicatedStorage.Packages.Guard)

local fn = Guard.Or(Guard.String, Guard.List(Guard.String))

local function sanitizeWeaponUseArgs(items)
	if type(items) ~= "table" then
		return nil
	end
	local result = {}
	local count = 0
	for k, item in items do
		if type(k) ~= "string" or #k > 32 then
			continue
		end
		local typeName = type(item)
		if typeName == "number" then
			if item ~= item or item == math.huge or item == -math.huge then
				continue
			end
		elseif typeName == "string" then
			if #item > 32 then
				continue
			end
		elseif typeName ~= "boolean" then
			continue
		end
		count += 1
		if count > 8 then
			break
		end
		result[k] = item
	end
	return result
end

return {
	CustomHit = Red.SharedEvent("CustomHit", function(p)
		return p
	end),

	PreloadWeapon = Red.SharedEvent("PreloadWeapon", function(p)
		return fn(p)
	end),

	UpdateAmmo = Red.SharedEvent("UpdateAmmo", function(p)
		return p
	end),

	Reloading = Red.SharedEvent("Reloading", function(p)
		return p
	end),

	CancelReload = Red.Function("CancelReload", function(p)
		return p
	end),

	ReloadingFunction = Red.Function("ReloadingFunction", function(p)
		return p
	end, function(p)
		return p
	end),

	SetLoadout = Red.SharedEvent("SetLoadout", function(p)
		return p
	end),

	RequestLoadout = Red.Function(
		"RequestLoadout",
		function() end,
		function(p)
			return p
		end
	),

	RequestPendingTeleport = Red.Function(
		"RequestPendingTeleport",
		function() end,
		function(p)
			return p
		end
	),

	RollbackHP = Red.SharedEvent("RollbackHP", function(p)
		return p
	end),

	LookAngle = Red.SharedEvent("LookAngle", function(p)
		return p
	end),

	Shoot = Red.SharedEvent("Shoot", function(p)
		return p
	end),

	MeleeSwing = Red.SharedEvent("MeleeSwing", function(p)
		return p
	end),

	MeleeReg = Red.SharedEvent("MeleeReg", function(p)
		return p
	end),

	HitReplication = Red.SharedEvent("HitReplication", function(p)
		return p
	end),

	Equipped = Red.SharedEvent("Equipped", function(p)
		return Guard.Optional(Guard.Or(Guard.String, Guard.Number))(p)
	end),

	CharacterLoaded = Red.SharedEvent("CharacterLoaded", function() end),

	WeaponUse = Red.SharedEvent("WeaponUse", sanitizeWeaponUseArgs),

	OffHandUse = Red.SharedEvent("OffHandUse", function(p)
		return p
	end),
}