local LatestLookAngles = {}

function LatestLookAngles.new(callback)
	local dict = {}
	local functions = {}
	function functions.Push(p)
		local player = p.Player
		if not player or not callback(player) then
			return
		end
		local entry = dict[player]
		if not entry or p.ClientTick >= entry.ClientTick then
			dict[player] = p
		end
	end
	function functions.Take(key)
		local entry = dict[key]
		dict[key] = nil
		return entry
	end
	function functions.Remove(key)
		dict[key] = nil
	end
	return functions
end

return LatestLookAngles