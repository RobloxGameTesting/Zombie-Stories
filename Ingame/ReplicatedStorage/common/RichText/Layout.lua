local Layout = {}
function Layout.Compute(list, p: number, p2, p3: number, kind: string, kind2: string)
	assert(p > 0 and p3 > 0, "Layout requires positive width and line height")
	local list2 = {}
	local items = {}
	local sum = 0
	local count = 1
	local function finish() -- 5 equivalent calls inferred from this helper
		table.insert(list2, { Items = items, Width = sum })
		items, sum = {}, 0
		count += 1
	end
	local function place(item, width) -- 3 equivalent calls inferred from this helper
		table.insert(items, { Item = item, X = sum, Y = (count - 1) * p3, Width = width })
		sum += width
	end
	local start, flag = 1, false
	while start <= #list do
		local item = list[start]
		if item.Newline then
			place(item, 0) -- inferred equivalent call
			finish() -- inferred equivalent call
			flag = false
			start += 1
		elseif item.Whitespace then
			local width = if flag and sum == 0 then 0 else item.Width
			if sum > 0 and p < sum + width then
				finish() -- inferred equivalent call
				flag = true
				width = 0
			end
			place(item, width) -- inferred equivalent call
			start += 1
		else
			local limit, width = start, item.Width

			if not item.Atomic then
				while limit + 1 <= #list do
					local item2 = list[limit + 1]
					if item2.Whitespace or item2.Newline or item2.Atomic then
						break
					end
					limit += 1
					width += item2.Width
				end
			end
			if sum > 0 and p < sum + width then
				finish() -- inferred equivalent call
			end
			for i = start, limit do
				local item2 = list[i]
				if sum > 0 and p < sum + item2.Width then
					finish() -- inferred equivalent call
				end
				place(item2, item2.Width) -- inferred equivalent call
			end
			flag = false
			start = limit + 1
		end
	end
	finish() -- inferred equivalent call
	local height = if #list == 0 then 0 else #list2 * p3
	local v
	if kind2 == "Center" then
		v = (p2 - height) / 2
	elseif kind2 == "Bottom" then
		v = p2 - height
	else
		v = 0
	end

	local placements = {}
	local width = 0
	for _, item in ipairs(list2) do
		width = math.max(width, item.Width)
		local v2
		if kind == "Center" then
			v2 = (p - item.Width) / 2
		elseif kind == "Right" then
			v2 = p - item.Width
		else
			v2 = 0
		end

		for _, item2 in ipairs(item.Items) do
			item2.X += v2
			item2.Y += v
			table.insert(placements, item2)
		end
	end
	return { Placements = placements, Width = width, Height = height, Lines = #list2 }
end
return table.freeze(Layout)