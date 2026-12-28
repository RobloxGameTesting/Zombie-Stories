local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Red = require(ReplicatedStorage.Packages.Red)

local actionSet = {
	StartHallucination = true,
	ShowSequence = true,
	Clear = true,
}

local function sanitizeBoolean(resume) -- 1 equivalent call inferred from this helper
	if typeof(resume) == "boolean" then
		return resume
	end
	return nil
end

local function sanitizeString(text) -- 2 equivalent calls inferred from this helper
	if typeof(text) ~= "string" then
		return nil
	end
	if #text > 120 then
		text = string.sub(text, 1, 120)
	end
	return text
end

local function sanitizeMessages(messages)
	if typeof(messages) ~= "table" then
		return {}
	end

	local result = {}
	for i, message in ipairs(messages) do
		if i > 6 then
			break
		end

		local text
		local duration

		if typeof(message) == "table" then
			text = sanitizeString(message.text) -- inferred equivalent call
			if typeof(message.duration) == "number" then
				duration = math.max(0.5, math.min(message.duration, 10))
			end
		elseif typeof(message) == "string" then
			text = sanitizeString(message) -- inferred equivalent call
		end

		if text then
			table.insert(result, {
				text = text,
				duration = duration or 3,
			})
		end
	end

	return result
end

local function sanitizeProfile(profile): string? -- 1 equivalent call inferred from this helper
	if typeof(profile) ~= "string" then
		return nil
	end

	local text = string.sub(profile, 1, 32)
	if text == "" then
		return nil
	end

	local text2 = string.lower(text)
	if string.match(text2, "^[%w_%-%?%.]+$") then
		return text2
	end

	return nil
end

return Red.SharedEvent("BadEndingEvent", function(data)
	if typeof(data) ~= "table" then
		return nil
	end

	local action = data.action
	if not actionSet[action] then
		return nil
	end

	if action == "StartHallucination" then
		local intensity = 1
		if typeof(data.intensity) == "number" then
			intensity = math.clamp(data.intensity, 0, 5)
		end
		local profile = sanitizeProfile(data.profile) -- inferred equivalent call
		local resume = sanitizeBoolean(data.resume) -- inferred equivalent call
		local state = {
			action = action,
			intensity = intensity,
		}

		if profile then
			state.profile = profile
		end
		if resume ~= nil then
			state.resume = resume
		end

		return state
	elseif action == "ShowSequence" then
		local fadeTime = 1.5
		if typeof(data.fadeTime) == "number" then
			fadeTime = math.clamp(data.fadeTime, 0, 5)
		end

		return {
			action = action,
			fadeTime = fadeTime,
			messages = sanitizeMessages(data.messages),
		}
	end

	return { action = action }
end)