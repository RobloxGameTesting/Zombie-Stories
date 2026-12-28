local Red = require(game.ReplicatedStorage.Packages.Red)

return Red.SharedEvent("TurkeyWeaponSelection", function(p)
	if typeof(p) ~= "table" then
		return nil
	end

	return p
end)