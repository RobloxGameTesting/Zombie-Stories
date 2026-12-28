local function isSimilar(p, p2): boolean
	if typeof(p) == "table" then
		return false
	end
	return p == p2
end

return isSimilar