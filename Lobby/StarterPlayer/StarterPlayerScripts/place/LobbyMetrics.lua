local LobbyMetrics = {}
local list = table.create(600)
local v = 0

function LobbyMetrics.Sample(p: number)
	if p <= 0 or p ~= p then
		return
	end
	v = v % 600 + 1
	list[v] = p * 1000
end

function LobbyMetrics.Reset()
	table.clear(list)
	v = 0
end

function LobbyMetrics.Summary(p): string
	local clone = table.clone(p or list)
	table.sort(clone)
	local len, count = #clone, 0
	if len == 0 then
		return "Frames pending"
	end
	for _, v in clone do
		if v > 50 then
			count += 1
		end
	end
	return string.format(
		"Frames p50 %.2f ms / p99 %.2f ms / >50 ms %d of %d",
		clone[math.ceil(len * 0.5)],
		clone[math.ceil(len * 0.99)],
		count,
		len
	)
end
return LobbyMetrics