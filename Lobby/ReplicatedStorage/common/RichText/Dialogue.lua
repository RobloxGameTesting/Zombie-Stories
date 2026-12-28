local Dialogue = {}

function Dialogue.document(text, options)
	local units = {}
	local stops = {}
	local styles = {}
	local styles2 = {}
	for _, option in options or {} do
		local start, finish = text:find(option.Text, 1, true)
		if start and start <= finish then
			table.insert(styles2, { start, finish, option })
		end
	end
	local duration = 0
	for i, v in utf8.graphemes(text) do
		local unit = text:sub(i, v)
		local index = #units + 1
		units[index] = unit
		local speed, pause = 1, 0
		for _, style in styles2 do
			if i >= style[1] and v <= style[2] then
				local style2 = style[3]
				styles[index] = style2
				speed = math.clamp(style2.Speed or 1, 0.25, 4)
				if v == style[2] then
					pause = style2.Pause or 0
				end
			end
		end
		duration += 0.04 / speed
		stops[index] = duration
		duration += pause
		if unit:match("[,.!?]") or unit == "…" then
			duration += 0.2
		end
	end
	return { Units = units, Stops = stops, Styles = styles, Duration = duration }
end

function Dialogue.pages(p, p2, count, callback)
	local units = p.Units
	local states = {}
	local first = 1
	while first <= #units do
		local state = { First = first, Rows = {} }
		local list, list2
		for i = 1, count do
			if first > #units then
				break
			end
			local limit = first
			local v = math.min(first + 255, #units)
			while limit < v do
				local midpoint = math.ceil((limit + v) / 2)
				if callback(table.concat(units, "", first, midpoint)) <= p2 then
					limit = midpoint
				else
					v = midpoint - 1
				end
			end
			local limit2 = limit
			local foundIndex
			for j = first, limit do
				if units[j] == "\n" then
					limit2 = j
					break
				elseif units[j]:match("%s") then
					foundIndex = j
				end
				if j == limit and j < #units and foundIndex and first < foundIndex and not units[j + 1]:match("%s") then
					limit2 = foundIndex
				end
			end
			for j = first, limit2 do
				if j >= state.First + (limit2 - state.First) * 0.5 and i >= math.ceil(count / 2) then
					if units[j]:match("[.!?]") or units[j] == "…" then
						list = { i, j }
					elseif units[j]:match("[,:;]") or units[j] == "—" then
						list2 = { i, j }
					end
				end
			end
			table.insert(state.Rows, { first, limit2 })
			first = limit2 + 1
		end
		local v = list or list2
		if first <= #units and v and v[2] - state.First >= (first - state.First) * 0.55 then
			while #state.Rows > v[1] do
				table.remove(state.Rows)
			end
			state.Rows[v[1]][2] = v[2]
			first = v[2] + 1
		end
		while first <= #units and units[first]:match("^[ \t]$") do
			first += 1
		end
		state.Last = first - 1
		table.insert(states, state)
	end
	return states
end

function Dialogue.visible(data, p, p2: number, options)
	local foundMidpoint, v = 0, #data.Units
	if p2 <= 0 or p >= p2 then
		return v
	end
	local foundStop, duration, time, v2 = 0, data.Duration, 0, p2
	for _, option in options or {} do
		local stop = data.Stops[option.Unit]
		if stop and time < option.Time and option.Time < p2 then
			if p < option.Time then
				duration = stop
				v2 = option.Time
				break
			end
			foundStop = stop
			time = option.Time
		end
	end
	local sum = foundStop + (duration - foundStop) * (p - time) / (v2 - time)
	while foundMidpoint < v do
		local midpoint = math.ceil((foundMidpoint + v) / 2)
		if sum >= data.Stops[midpoint] then
			foundMidpoint = midpoint
		else
			v = midpoint - 1
		end
	end
	return foundMidpoint
end

return table.freeze(Dialogue)