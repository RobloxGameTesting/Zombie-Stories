local LobbyDifficulty = {}
local list = { "Easy", "Medium", "Hard", "Nightmare" }

function LobbyDifficulty.CanPlay(dict, p, flag, key: number, key2, key3): boolean
	local function statTC(p2) -- 3 equivalent calls inferred from this helper
		local stories = p and p.Stories
		local v = stories and stories[key2] and stories[key2][tostring(key3)]
		local v2 = v and v[tostring(p2)]
		return v2 and v2[7] or 0
	end
	local chapter = dict[key2] and dict[key2].Chapters and dict[key2].Chapters[key3]
	local difficulties = chapter and chapter.Difficulties
	if flag then
		if key == 3 then
			return true
		elseif key == 4 then
			if difficulties and not difficulties[list[4]] then
				return false
			end
			return statTC(3) >= 1 -- inferred equivalent call
		end
		return false
	end
	local clamped = math.max(1, key - 1)
	local result = statTC(clamped) -- inferred equivalent call
	if key >= 1 and key <= 3 then
		result = 1
	end
	if result <= 0 then
		result = statTC(key) -- inferred equivalent call
	end
	if chapter then
		if difficulties and not difficulties[list[key]] then
			result = 0
		end
		if difficulties and not difficulties[list[clamped]] then
			result = 1
			if clamped == key then
				result = 0
			end
		end
	end
	return result >= 1
end

return LobbyDifficulty