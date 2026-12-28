local function log(...)
	warn("[SafeKeypadEvent]", ...)
end

return function(data)
	if typeof(data) ~= "table" then
		log("Rejected non-table packet", data)
		return nil
	end

	local action = data.action
	if typeof(action) ~= "string" then
		log("Rejected missing action", data)
		return nil
	end

	if action == "Enable" then
		local hints = data.hints
		if typeof(hints) ~= "table" then
			log("Enable missing hints")
			return nil
		end

		local hints2 = {}
		for _, hint in ipairs(hints) do
			if typeof(hint) ~= "table" then
				log("Enable invalid hint entry", hint)
				return nil
			end

			local colorName = hint.colorName
			local digit = hint.digit
			local color = hint.color

			if typeof(colorName) ~= "string" or typeof(digit) ~= "number" or typeof(color) ~= "Color3" then
				return nil
			end

			table.insert(hints2, {
				colorName = colorName,
				digit = digit,
				color = color,
			})
		end

		local keypadPath = data.keypadPath
		local keypadPath2
		if keypadPath ~= nil then
			if typeof(keypadPath) ~= "table" then
				log("Enable invalid keypadPath")
				return nil
			end

			keypadPath2 = {}
			for _, value in ipairs(keypadPath) do
				if typeof(value) ~= "string" then
					log("Enable keypadPath segment invalid", value)
					return nil
				end
				table.insert(keypadPath2, value)
			end
		end

		local statusText = data.statusText
		if typeof(statusText) ~= "string" then
			statusText = "Enter Code"
		end

		local color = data.statusColor
		if typeof(color) ~= "Color3" then
			color = Color3.new(1, 1, 1)
		end

		local displayText = data.displayText
		if displayText ~= nil and typeof(displayText) ~= "string" then
			displayText = nil
		end

		local locked = data.locked == true
		local showHints = data.showHints
		if showHints ~= nil then
			showHints = showHints == true
		end

		local logoAssetId = data.logoAssetId
		if logoAssetId ~= nil and typeof(logoAssetId) ~= "string" then
			logoAssetId = nil
		end

		local codeLength = data.codeLength
		if codeLength ~= nil then
			if typeof(codeLength) ~= "number" then
				codeLength = nil
			else
				codeLength = math.clamp(math.floor(codeLength), 1, 32)
			end
		end

		local face = data.face
		local faceSet = { Right = true, Left = true, Front = true, Back = true, Top = true, Bottom = true }
		if face ~= nil and (typeof(face) ~= "string" or not faceSet[face]) then
			return nil
		end
		if data.masked ~= nil and typeof(data.masked) ~= "boolean" then
			return nil
		end
		if data.presentation ~= nil and data.presentation ~= "Computer" then
			return nil
		end
		local successFlash = data.successFlash
		if successFlash ~= nil then
			if typeof(successFlash) ~= "number" or successFlash ~= successFlash then
				return nil
			end
			successFlash = math.clamp(successFlash, 0.3, 0.5)
		end
		return {
			action = action,
			masked = data.masked,
			presentation = data.presentation,
			face = face,
			successFlash = successFlash,
			hints = hints2,
			statusText = statusText,
			statusColor = color,
			displayText = displayText,
			locked = locked,
			keypadPath = keypadPath2,
			keypadFace = data.keypadFace == "Top" and "Top" or "Right",
			showHints = showHints,
			logoAssetId = logoAssetId,
			codeLength = codeLength,
		}
	elseif action == "Status" then
		local statusText = data.statusText
		if typeof(statusText) ~= "string" then
			log("Status missing text")
			return nil
		end

		local color = data.statusColor
		if typeof(color) ~= "Color3" then
			color = Color3.new(1, 1, 1)
		end

		local displayText = data.displayText
		if displayText ~= nil and typeof(displayText) ~= "string" then
			displayText = nil
		end

		local lockInput = data.lockInput == true
		local resetAfter = data.resetAfter
		if resetAfter ~= nil and typeof(resetAfter) ~= "number" then
			resetAfter = nil
		end

		local retryAt = data.retryAt
		if typeof(retryAt) ~= "number" or not (retryAt > 0) or not (retryAt < math.huge) then
			retryAt = nil
		end

		local soundId = data.soundId
		if typeof(soundId) ~= "string" and typeof(soundId) ~= "number" then
			soundId = nil
		end

		return {
			action = action,
			statusText = statusText,
			statusColor = color,
			displayText = displayText,
			lockInput = lockInput,
			resetAfter = resetAfter,
			retryAt = retryAt,
			soundId = soundId,
		}
	elseif action == "Reset" then
		local displayText = data.displayText
		if displayText ~= nil and typeof(displayText) ~= "string" then
			log("Reset invalid display text")
			displayText = nil
		end

		local statusText = data.statusText
		if statusText ~= nil and typeof(statusText) ~= "string" then
			statusText = nil
		end

		local statusColor = data.statusColor
		if statusColor ~= nil and typeof(statusColor) ~= "Color3" then
			statusColor = nil
		end

		return {
			action = action,
			displayText = displayText,
			statusText = statusText,
			statusColor = statusColor,
		}
	elseif action == "Disable" then
		return { action = action }
	elseif action == "RequestState" then
		return { action = action }
	elseif action == "Preview" then
		local code = data.code
		if typeof(code) ~= "string" or #code > 32 or code:find("[^0-9A-Z]") then
			return nil
		end
		return { action = action, code = code }
	elseif action == "Submit" then
		local code = data.code
		if typeof(code) ~= "string" or #code > 32 then
			log("Submit invalid code", data.code)
			return nil
		end

		return {
			action = action,
			code = code,
		}
	end
	log("Unknown action", action)
	return nil
end