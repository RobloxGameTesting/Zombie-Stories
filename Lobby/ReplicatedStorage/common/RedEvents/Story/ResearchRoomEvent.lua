local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Red = require(ReplicatedStorage.Packages.Red)

local function sanitizeString(text, p: string?) -- 13 equivalent calls inferred from this helper
	if typeof(text) ~= "string" then
		return p
	end

	if #text > 120 then
		text = string.sub(text, 1, 120)
	end

	return text
end

local function sanitizePath(path)
	if path == nil then
		return nil
	end

	if typeof(path) ~= "table" then
		return nil
	end

	local result = {}
	for _, text in ipairs(path) do
		local result2 = sanitizeString(text) -- inferred equivalent call
		if not result2 or result2 == "" then
			return nil
		end
		table.insert(result, result2)
	end

	if #result == 0 then
		return nil
	end

	return result
end

local function sanitizeBodyParts(bodyParts)
	if typeof(bodyParts) ~= "table" then
		return {}
	end

	local result = {}
	for i, bodyPart in ipairs(bodyParts) do
		if i > 12 then
			break
		end

		if typeof(bodyPart) == "table" then
			local id = sanitizeString(bodyPart.id or bodyPart.bodyPartId) -- inferred equivalent call
			local name = sanitizeString(bodyPart.name or bodyPart.displayName) -- inferred equivalent call
			local partPaths = {}

			if typeof(bodyPart.partPaths) == "table" then
				for j, partPath in ipairs(bodyPart.partPaths) do
					if j > 12 then
						break
					end

					local partPath2 = sanitizePath(partPath)
					if partPath2 then
						table.insert(partPaths, partPath2)
					end
				end
			end

			if id and name and #partPaths > 0 then
				table.insert(result, {
					id = id,
					name = name,
					partPaths = partPaths,
				})
			end
		end
	end

	return result
end

local function sanitizeCapsules(capsules)
	if typeof(capsules) ~= "table" then
		return {}
	end

	local result = {}
	for i, capsule in ipairs(capsules) do
		if i > 50 then
			break
		end

		if typeof(capsule) == "table" then
			local id = capsule.id
			if typeof(id) == "number" then
				id = math.floor(id)
			elseif typeof(id) == "string" then
				id = tonumber(id)
				if id then
					id = math.floor(id)
				end
			end

			if typeof(id) == "number" and id >= 1 then
				local label = sanitizeString(capsule.label, string.format("Capsule #%02d", id)) -- inferred equivalent call
				local shortLabel = sanitizeString(capsule.shortLabel) -- inferred equivalent call
				local modelPath = sanitizePath(capsule.modelPath or capsule.path)
				local bodyParts = sanitizeBodyParts(capsule.bodyParts or capsule.zones)
				local zombieModelRef
				if typeof(capsule.zombieModelRef) == "Instance" then
					zombieModelRef = capsule.zombieModelRef
				end

				table.insert(result, {
					id = id,
					label = label,
					shortLabel = shortLabel,
					modelPath = modelPath,
					bodyParts = bodyParts,
					zombieModelRef = zombieModelRef,
				})
			end
		end
	end

	return result
end

local function sanitizeScanState(scanState)
	if typeof(scanState) ~= "table" then
		return nil
	end
	local mode = sanitizeString(scanState.mode, "idle") -- inferred equivalent call
	local capsuleId
	if typeof(scanState.capsuleId) == "number" then
		capsuleId = math.floor(scanState.capsuleId)
	end

	local duration
	if typeof(scanState.duration) == "number" then
		duration = math.max(0, scanState.duration)
	end

	local remaining
	if typeof(scanState.remaining) == "number" then
		remaining = math.max(0, scanState.remaining)
	end
	local startedBy = sanitizeString(scanState.startedBy) -- inferred equivalent call
	local cooldown
	if typeof(scanState.cooldown) == "number" then
		cooldown = math.max(0, scanState.cooldown)
	end

	return {
		mode = mode,
		capsuleId = capsuleId,
		duration = duration,
		remaining = remaining,
		startedBy = startedBy,
		cooldown = cooldown,
	}
end

return Red.SharedEvent("ResearchRoom", function(data)
	if typeof(data) ~= "table" then
		return nil
	end
	local action = sanitizeString(data.action) -- inferred equivalent call
	if not action then
		return nil
	end

	if action == "OpenXRay" then
		local sessionId = sanitizeString(data.sessionId) -- inferred equivalent call
		local capsules = sanitizeCapsules(data.capsules or {})
		local focusId
		if typeof(data.focusId) == "number" then
			focusId = math.floor(data.focusId)
		end

		return {
			action = action,
			sessionId = sessionId,
			capsules = capsules,
			focusId = focusId,
		}
	elseif action == "CloseXRay" then
		return { action = action }
	elseif action == "OpenScan" then
		local sessionId = sanitizeString(data.sessionId) -- inferred equivalent call
		local capsules = sanitizeCapsules(data.capsules or {})
		return {
			action = action,
			sessionId = sessionId,
			capsules = capsules,
			scanState = sanitizeScanState(data.scanState),
		}
	elseif action == "ScanState" then
		local scanState = sanitizeScanState(data.scanState)
		if not scanState then
			return nil
		end

		return {
			action = action,
			scanState = scanState,
		}
	elseif action == "ScanResult" then
		local result = sanitizeString(data.result) -- inferred equivalent call
		if result ~= "success" and result ~= "failure" then
			return nil
		end

		local capsuleId
		if typeof(data.capsuleId) == "number" then
			capsuleId = math.floor(data.capsuleId)
		end
		local message = sanitizeString(data.message) -- inferred equivalent call
		local cooldown
		if typeof(data.cooldown) == "number" then
			cooldown = math.max(0, data.cooldown)
		end

		return {
			action = action,
			result = result,
			capsuleId = capsuleId,
			message = message,
			cooldown = cooldown,
		}
	elseif action == "ConsoleInUse" then
		return {
			action = action,
			by = sanitizeString(data.by), -- inferred equivalent call
		}
	elseif action == "RequestScanStatus" then
		return { action = action }
	elseif action == "StartScan" then
		local capsuleId = data.capsuleId
		if typeof(capsuleId) == "number" then
			capsuleId = math.floor(capsuleId)
		elseif typeof(capsuleId) == "string" then
			capsuleId = tonumber(capsuleId)
			if capsuleId then
				capsuleId = math.floor(capsuleId)
			end
		end

		if typeof(capsuleId) ~= "number" or capsuleId < 1 then
			return nil
		end

		return {
			action = action,
			capsuleId = capsuleId,
		}
	elseif action == "CloseScan" or action == "CloseXRayClient" then
		return { action = action }
	elseif action == "RequestXRayData" then
		return { action = action }
	end
	return nil
end)