local LobbySquadPresentation = {}

function LobbySquadPresentation.capacity(p: number, flag): (string, boolean)
	return if flag then tostring(p) else string.format("%d / 6", p), not flag and p >= 6
end

function LobbySquadPresentation.candidates(items, text, flag, byUserId)
	local result = {}
	local pattern = string.lower(text):match("^%s*@?(.-)%s*$")
	for _, item in items do
		if
			(not flag or byUserId[item.userId])
			and (
				string.find(string.lower(item.name), pattern, 1, true)
				or string.find(string.lower(item.username), pattern, 1, true)
			)
		then
			table.insert(result, item)
		end
	end

	table.sort(result, function(a, b): boolean
		if a.name == b.name then
			return a.userId < b.userId
		end
		return string.lower(a.name) < string.lower(b.name)
	end)
	return result
end

function LobbySquadPresentation.preview(thumb, flag)
	local result = {}
	for i = 1, 6 do
		result[i] = {
			userId = -100000 - i,

			name = i == 2 and "LongDisplayNameExample" or "Ranger " .. i,
			username = "Preview" .. i,
			thumb = thumb,
			isLeader = i == 1,
			isSelf = i == (if flag then 2 else 1),
			device = i % 2 == 0 and "Phone" or "Desktop",
			preview = true,
		}
	end
	return result
end

return LobbySquadPresentation