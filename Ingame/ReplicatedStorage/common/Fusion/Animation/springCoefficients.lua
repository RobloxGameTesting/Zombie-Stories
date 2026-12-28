local function springCoefficients(p: number, p2: number, p3: number)
	if p == 0 or p3 == 0 then
		return 1, 0, 0, 1
	end

	local v, v2, v3, v4

	if p2 > 1 then
		local product = p * p3
		local v5 = math.sqrt(p2 ^ 2 - 1)
		local v6 = -0.5 / v5
		local difference = -v5 - p2
		local v7 = 1 / difference
		local v8 = math.exp(product * difference)
		local v9 = math.exp(product * v7)

		v = (v9 * difference - v8 * v7) * v6
		v2 = (v8 - v9) * v6 / p3
		v3 = (v9 - v8) * v6 * p3
		v4 = (v8 * difference - v9 * v7) * v6
	elseif p2 == 1 then
		local product = p * p3
		local v5 = math.exp(-product)

		v = v5 * (product + 1)
		v2 = v5 * p
		v3 = v5 * (-product * p3)
		v4 = v5 * (1 - product)
	else
		local product = p * p3
		local remaining = math.sqrt(1 - p2 ^ 2)

		local angle = remaining * product
		local v5 = math.exp(-product * p2)
		local product2 = v5 * math.sin(angle)
		local product3 = v5 * math.cos(angle)
		local product4 = product2 * (1 / remaining)
		local product5 = product4 * p2

		v = product5 + product3
		v2 = product4
		v3 = -(product5 * p2 + product2 * remaining)
		v4 = product3 - product5
	end

	return v, v2, v3, v4
end

return springCoefficients