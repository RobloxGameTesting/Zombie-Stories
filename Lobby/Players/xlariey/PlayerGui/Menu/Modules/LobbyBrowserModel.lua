local LobbyBrowserModel = {}

function LobbyBrowserModel.Title(kind: string, p, text)
	return if kind ~= "SCN" then "CHAPTER " .. p else nil, string.upper(text)
end

function LobbyBrowserModel.Action(data, p: number, flag, flag2, uid): (string, boolean)
	if uid == data.uid then
		return "JOINING…", false
	end
	if not data.accepting then
		return "DEPLOYING", false
	end
	if #data.members >= data.capacity then
		return "FULL", false
	end
	if p > data.capacity - #data.members then
		return "NO ROOM", false
	end
	if not flag then
		return "DIFFICULTY", false
	end
	if data.friendsOnly and not flag2 then
		return "FRIENDS ONLY", false
	end
	return p > 1 and "JOIN SQUAD" or "JOIN", uid == nil
end

function LobbyBrowserModel.Filter(items, kind: string, dict, p, callback, uid)
	local clones = {}
	for _, item in pairs(items) do
		local hasFriend = false
		for _, member in ipairs(item.members) do
			if dict[member.userId] == true then
				hasFriend = true
				break
			end
		end
		if kind == "Public" or hasFriend then
			local clone = table.clone(item)
			clone.hasFriend = hasFriend

			local _, available = LobbyBrowserModel.Action(item, p, callback(item), dict[item.hostUserId] == true, nil)
			clone.available = available

			clone.action, clone.joinable = LobbyBrowserModel.Action(
				item,
				p,
				callback(item),
				dict[item.hostUserId] == true,
				uid
			)
			table.insert(clones, clone)
		end
	end
	table.sort(clones, function(a, b)
		if a.available ~= b.available then
			return a.available
		end
		if a.order ~= b.order then
			return a.order < b.order
		end
		return a.uid < b.uid
	end)
	return clones
end

return LobbyBrowserModel