local AttachmentEntitlements = {}

function AttachmentEntitlements.IsEntitlementGated(p): boolean
	return p.EntitlementKey ~= nil
end

function AttachmentEntitlements.HasEntitlement(p, p2)
	local entitlementKey = p2.EntitlementKey
	if entitlementKey == nil then
		return false
	end

	local stats = p and p.Stats
	local uniqueAwards = stats and stats.UniqueAwards
	return uniqueAwards and uniqueAwards[entitlementKey] ~= nil or false
end

return AttachmentEntitlements