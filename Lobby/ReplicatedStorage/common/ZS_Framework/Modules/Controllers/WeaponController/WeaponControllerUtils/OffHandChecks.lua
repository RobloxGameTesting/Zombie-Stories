local OffHandChecks = {}

function OffHandChecks.CanUseWithCurrentWeapon(p): (boolean, string?)
	if not p then
		return true, nil
	end

	if p.Reloading then
		return false, "Reloading"
	end

	return true, nil
end

function OffHandChecks.CanUseItem(p, p2): (boolean, string?)
	if not p then
		return false, "NoItem"
	end

	if not p.Config.IsOffHand then
		return false, "NotOffHandItem"
	end

	if p.Config.IsTwoHandedAbility then
		return false, "TwoHandedAbility"
	end

	if p == p2 then
		return false, "SameAsCurrentWeapon"
	end

	if not p.Ammo or p.Ammo <= 0 then
		return false, "NoAmmo"
	end

	if p.Config.IsFullyActivated and p.Config.IsFullyActivated(p.Config) then
		return false, "AlreadyActivated"
	end

	return true, nil
end

return OffHandChecks