local LobbyRosterData = {}

function LobbyRosterData.Build(list, instance, byUserId, callback)
	local result = {}
	for _, instance2 in ipairs(list) do
		local result2 = callback(instance2)
		table.insert(result, {
			userId = instance2.UserId,
			name = instance2.Name,
			displayName = instance2.DisplayName,
			level = result2.level,
			hideLevel = result2.hideLevel,
			device = instance2:GetAttribute("LobbyDevice") or "Desktop",
			roleId = instance2:GetAttribute("ZSRoleId"),
			verified = instance2:GetAttribute("ZSVerified") == true,
			premium = instance2:GetAttribute("ZSPremium") == true,
			isSelf = instance2 == instance,
			isSquadMate = byUserId[instance2.UserId] == true and instance2 ~= instance,
		})
	end
	table.sort(result, function(a, b): boolean
		local v = if a.isSquadMate then 1 elseif a.isSelf then 2 else 3
		local v2 = if b.isSquadMate then 1 elseif b.isSelf then 2 else 3
		if v ~= v2 then
			return v < v2
		end
		local displayName = string.lower(a.displayName or a.name)
		local displayName2 = string.lower(b.displayName or b.name)
		return if displayName == displayName2 then a.userId < b.userId else displayName < displayName2
	end)
	for order, v in ipairs(result) do
		v.order = order
		v.isLast = order == #result
	end
	return result
end

function LobbyRosterData.Reconcile(list, snapshots)
	local byUserId = {}
	for _, item in list do
		byUserId[item.snapshot.userId] = item
	end
	local dict = {}
	local v = #list ~= #snapshots
	for k, snapshot in snapshots do
		local v2 = byUserId[snapshot.userId] or { snapshot = snapshot }
		local snapshot2 = v2.snapshot
		local v3 = false
		for k2, v4 in snapshot do
			v3 = v3 or snapshot2[k2] ~= v4
		end
		for k2, v4 in snapshot2 do
			v3 = v3 or snapshot[k2] ~= v4
		end
		if v3 then
			v2.snapshot = snapshot
			if v2.update then
				v2.update(snapshot, snapshot2)
			end
		end
		dict[k] = v2
		v = v or list[k] ~= v2
	end
	return if v then dict else list
end

return LobbyRosterData