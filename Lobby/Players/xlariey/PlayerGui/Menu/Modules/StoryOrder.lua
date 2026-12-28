local StoryOrder = {}

StoryOrder.HALLOWEEN = "HALLOWEEN2026"
StoryOrder.CHRISTMAS = "CHRISTMAS2026"
StoryOrder.STORY_ID = "ZTWR"
StoryOrder.DEFAULT_CHAPTER = 4

function StoryOrder.Ordered(items, callback, flag: boolean?)
	local keys = {}
	for key, item in items do
		if key ~= "SCN" and not item.Disabled and callback(key) then
			table.insert(keys, key)
		end
	end
	table.sort(keys, function(a, b): boolean
		if flag and (a == StoryOrder.STORY_ID) ~= (b == StoryOrder.STORY_ID) then
			return a == StoryOrder.STORY_ID
		end
		local position = items[a].Position or 99
		local position2 = items[b].Position or 99
		if position ~= position2 then
			return position < position2
		end
		return a < b
	end)
	return keys
end

function StoryOrder.StoryPill(p: string?, flag: boolean?): boolean
	return flag == true and p == StoryOrder.STORY_ID
end

function StoryOrder.PillChapter(p)
	if p and p.Id == StoryOrder.CHRISTMAS then
		return 2
	end
	local storyContext = type(p) == "table" and type(p.NoMercy) == "table" and p.NoMercy.StoryContext
	local match, match2 = string.match(storyContext or "", "^(%w+):(%d+)$")
	if match == StoryOrder.STORY_ID and tonumber(match2) then
		return tonumber(match2)
	end
	return StoryOrder.DEFAULT_CHAPTER
end

function StoryOrder.ChapterPill(p: string?, p2: number?, flag: boolean?, p3)
	return StoryOrder.StoryPill(p, flag) and p2 == StoryOrder.PillChapter(p3)
end

function StoryOrder.SnowflakeLabel(p)
	local text = StoryOrder.STORY_ID .. ":" .. StoryOrder.PillChapter(p)
	local context = p.Drops.Contexts[text]
	return tostring(context.ChanceMultiplier) .. "X " .. p.Hud.Glyph
end

function StoryOrder.Promotion(p)
	local success, result = pcall(function()
		local activeEventIds = p.GetActiveEventIds()
		for _, activeEventId in { StoryOrder.CHRISTMAS, StoryOrder.HALLOWEEN } do
			if table.find(activeEventIds, activeEventId) then
				local event = p.GetEvent(activeEventId)
				if event then
					return event
				end
			end
		end
		return nil
	end)
	return if success then result else nil
end

return StoryOrder