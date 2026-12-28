local Reconcile = {}

function Reconcile.Run(callback, callback2, callback3, callback4)
	local v
	for _, v2 in { 0.25, 0.5, 1, 2 } do
		callback(v2)
		if callback4 and callback4() then
			break
		end
		local result = callback2()
		if callback4 and callback4() then
			break
		end
		if result then
			v = result
			if callback3(result) then
				return true, result
			end
		end
	end
	return false, v
end

return Reconcile