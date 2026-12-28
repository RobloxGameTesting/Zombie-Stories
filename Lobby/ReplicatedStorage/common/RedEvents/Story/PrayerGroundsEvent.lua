local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Red = require(ReplicatedStorage.Packages.Red)

local function sanitizeSequence(sequence)
	if typeof(sequence) ~= "table" then
		return nil
	end

	local result = {}
	for _, item in ipairs(sequence) do
		if typeof(item) ~= "string" then
			return nil
		end
		table.insert(result, item)
	end

	if #result == 0 then
		return nil
	end

	return result
end

return Red.SharedEvent("PrayerGrounds", function(data)
	if typeof(data) ~= "table" then
		return nil
	end

	local action = data.action
	if typeof(action) ~= "string" then
		return nil
	end

	if action == "Configure" then
		local sequence = sanitizeSequence(data.sequence)
		if not sequence then
			return nil
		end

		local resetDelay = data.resetDelay
		if typeof(resetDelay) ~= "number" then
			resetDelay = nil
		end

		return {
			action = action,
			sequence = sequence,
			resetDelay = resetDelay,
		}
	elseif action == "Disable" or action == "PuzzleComplete" then
		return { action = action }
	elseif action == "CorrectTile" or action == "WrongTile" then
		local tileId = data.tileId
		if typeof(tileId) ~= "string" then
			return nil
		end

		return {
			action = action,
			tileId = tileId,
		}
	elseif action == "RequestState" then
		return { action = action }
	end

	return nil
end)