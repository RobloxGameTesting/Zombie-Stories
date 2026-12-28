local uid = 0

local UIDManager = {}

function UIDManager:GetUID()
	uid = uid % 65536 + 1
	return uid
end

return UIDManager