local LobbyRankingData = {}

function LobbyRankingData.format(kind: string, score)
	if score == nil then
		return "—"
	end
	if kind == "PlayTime" and type(score) == "string" then
		return score
	end
	local seconds = math.floor(tonumber(score) or 0)
	if kind == "PlayTime" then
		return string.format("%02d:%02d:%02d", math.floor(seconds / 3600), math.floor(seconds / 60) % 60, seconds % 60)
	elseif kind == "FastestTime" then
		return string.format("%02d:%02d", math.floor(seconds / 60), seconds % 60)
	end
	return tostring(score)
end

function LobbyRankingData.new(callback, callback2, callback3, callback4)
	local dict = {}
	local currentValue
	return function(p, p2, p3)
		local text = table.concat({ p, p2, p3 }, "/")
		local entry = dict[text]
		if entry and callback4() - entry.time < 10 then
			currentValue = nil
			callback3(entry.rows, entry.score, entry.status)
			return
		end
		if currentValue and currentValue.key == text then
			return
		end
		local v = { key = text }
		currentValue = v
		callback3({}, "—", "Loading rankings…")
		local function finish()
			if currentValue ~= v or not v.rowsDone or not v.scoreDone then
				return
			end
			currentValue = nil
			local rows = v.rows

			local status = not rows and "Rankings unavailable. Reopen to retry."
				or #rows == 0 and "No scores recorded yet."
				or ""

			local formatted = LobbyRankingData.format(p2, v.score)
			if rows and v.score ~= nil then
				dict[text] = { time = callback4(), rows = rows, score = formatted, status = status }
			end
			callback3(rows or {}, formatted, status)
		end
		local list = { p, p2, p3 }
		callback(list, function(flag, p)
			v.rowsDone = true
			v.rows = if flag and type(p) == "table" then p else nil
			finish()
		end)
		callback2(list, function(flag, p)
			v.scoreDone = true
			v.score = if flag then p else nil
			finish()
		end)
	end
end

return LobbyRankingData