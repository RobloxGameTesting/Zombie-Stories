local LobbyHUDLayout = {}

function LobbyHUDLayout.rosterScale(p: number, p2: number): number
	if p <= 0 or p2 <= 0 then
		return 1
	end
	local clamped = if p <= 900 or p2 < 500 then 1 else math.clamp(p / 1024, 1, 1.5)
	return math.min(clamped, p / 880, p2 / 412)
end

function LobbyHUDLayout.measure(p: number, p2: number, flag, flag2, flag3, flag4)
	if p <= 0 or p2 <= 0 then
		p = 880
		p2 = 412
	end

	local v = if flag2 then 4 else 3
	local difference = v - (flag3 and 1 or 0)
	local railWidth = v * 78 + (flag3 and 0 or 122) + difference * 8
	local railHeight = if flag3 then 78 else 92
	local railScale = math.clamp(p / 1440, 0.6, if flag and p2 < 600 then 0.75 else 1)
	if flag4 then
		local compact = p2 < 500 or p < 900
		local railScale2 = math.clamp(p / 1280, 0.6, if compact then 0.72 else 1)
		local xpHeight = if compact then 19 else 24
		local barBottom = (compact and 6 or 10) + xpHeight + (compact and 5 or 8)
		local squadBottom = barBottom + math.ceil(railHeight * railScale2) + (compact and 6 or 10)
		local squadHeight = if compact then 36 else 42
		return {
			centered = true,
			compact = compact,
			railWidth = railWidth,
			railHeight = railHeight,
			railScale = railScale2,
			barBottom = barBottom,
			xpHeight = xpHeight,
			xpWidth = math.min(p - 24, math.max(300, math.floor(railWidth * railScale2 + 28))),
			squadBottom = squadBottom,
			squadHeight = squadHeight,
			toastBottom = squadBottom + squadHeight + 8,
		}
	end
	local v2 = (p - railWidth * railScale) / 2 - 28

	local squadWidth = if v2 < 162.84 then 168 else 354

	local squadScale = math.min(LobbyHUDLayout.rosterScale(p, p2), 1.4, math.max(1, v2) / squadWidth)
	return {
		railWidth = railWidth,
		railHeight = railHeight,
		railScale = railScale,
		squadWidth = squadWidth,
		squadScale = squadScale,
		toastBottom = math.ceil(math.max(railHeight * railScale, squadScale * 78) + 14 + 10),
	}
end

local function flyoutHeightAvailable(p, p2, rosterScale) -- 2 equivalent calls inferred from this helper
	local measured = LobbyHUDLayout.measure(p, p2, false, true, false, true)
	local difference = p - 406 * rosterScale
	local bottom
	if difference < p / 2 + 104 then
		bottom = measured.toastBottom
	elseif difference < (p + measured.xpWidth) / 2 then
		bottom = measured.squadBottom
	else
		bottom = 8
	end

	return (p2 - bottom) / rosterScale
end

function LobbyHUDLayout.flyoutScale(p: number, p2: number, p3): number
	if p <= 0 or p2 <= 0 then
		return 1
	end
	local rosterScale = LobbyHUDLayout.rosterScale(p, p2)
	return math.clamp((flyoutHeightAvailable(p, p2, rosterScale) - 54) / p3, 0.45, 1) -- inferred equivalent call
end

function LobbyHUDLayout.flyoutY(value: number, p, p2, p3, flag): number
	local rosterScale = LobbyHUDLayout.rosterScale(p, p2)
	local v

	if flag then
		v = flyoutHeightAvailable(p, p2, rosterScale) -- inferred equivalent call
		p3 *= LobbyHUDLayout.flyoutScale(p, p2, p3)
	else
		v = (p2 - LobbyHUDLayout.measure(p, p2, false, true, false).toastBottom) / rosterScale
	end
	local difference = math.min(400, v) - p3
	return math.clamp(value, 54, math.max(54, difference))
end

function LobbyHUDLayout.queueControls(p: number, p2: number, p3, flag, p4): (number, number)
	local max = if p3 then 0.7 else 1
	local v = if flag then 268 else 210
	local v2 = if p <= 900 or p2 < 500 then 136 else 160
	local v3 = v2 * LobbyHUDLayout.rosterScale(p, p2) + 10
	local measured = LobbyHUDLayout.measure(p, p2, p3, true, true, p4)
	local v4 = (p - measured.railWidth * measured.railScale) / 2 - 26
	if p4 then
		v4 = math.min(v4, (p - measured.xpWidth) / 2 - 26)
	end
	local ratio = (p2 - v3 - (measured.barBottom or 14) - 8 - measured.railHeight * measured.railScale) / v

	local clamped = math.clamp(math.min((p2 - v3 - 14) / v, math.max(v4 / 300, ratio)), 0.35, max)
	local max2 = math.max(p2 / 2, v3 + v * clamped / 2)
	return clamped, max2
end

function LobbyHUDLayout.offerScale(p: number, p2: number, p3, p4): number
	local flag = p2 < 500 or p < 900
	local sum = 156 * p4 + 8 * (p4 - 1)
	return math.min(if p3 or flag then 0.5 else 0.84, math.max(0.2, (p2 - 36) / sum))
end

function LobbyHUDLayout.shop(p: number, p2: number): (number, number, number)
	local v = if p < 708 then 1 elseif p >= 1580 then 3 else 2

	local v2 = if p >= 760 and p2 < 460 then 58 else 108
	local v3 = p2 - v2 - 12
	local clamped = math.clamp(math.min((p - 28) / (v * 570 + 28), math.max(0.52, v3 / 346)), 0.4, 1.16)
	return v, clamped, v2
end

return LobbyHUDLayout