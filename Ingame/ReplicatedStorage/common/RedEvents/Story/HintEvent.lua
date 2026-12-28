local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Red = require(ReplicatedStorage:WaitForChild("Packages"):WaitForChild("Red"))

local hintTypeSet = {
	Image = true,
	Paper = true,
}

local set = {
	Show = true,
	Hide = true,
}

local function coerceString(value) -- 5 equivalent calls inferred from this helper
	if typeof(value) == "string" then
		return value
	end
	if typeof(value) == "number" then
		return tostring(value)
	end
	return nil
end

local function sanitizeImageId(imageId) -- 1 equivalent call inferred from this helper
	if typeof(imageId) == "string" then
		if imageId == "" then
			return nil
		end
		local match = imageId:match("%d+")
		if match then
			return "rbxassetid://" .. match
		end
		return imageId
	end
	if typeof(imageId) == "number" then
		return ("rbxassetid://%d"):format(imageId)
	end
	return nil
end

local function sanitizeFont(font)
	if typeof(font) == "EnumItem" and font.EnumType == Enum.Font then
		return font
	end
	if typeof(font) == "string" then
		local success, result = pcall(function()
			return Enum.Font[font]
		end)
		if success then
			return result
		end
	end
	return nil
end

local function sanitizeFontFace(fontFace) -- 1 equivalent call inferred from this helper
	if typeof(fontFace) == "Font" then
		return fontFace
	end
	return nil
end

local function sanitizeVector2(value): Vector2?
	if typeof(value) == "Vector2" then
		return Vector2.new(value.X, value.Y)
	end
	if typeof(value) == "table" then
		local x = value.X or value.x
		local y = value.Y or value.y
		if typeof(x) == "number" and typeof(y) == "number" then
			return Vector2.new(x, y)
		end
	end
	return nil
end

local function sanitizeUDim2(sizeUDim) -- 1 equivalent call inferred from this helper
	if typeof(sizeUDim) == "UDim2" then
		return sizeUDim
	end
	return nil
end

local function sanitizeTextAlignmentX(textXAlignment)
	if typeof(textXAlignment) == "EnumItem" and textXAlignment.EnumType == Enum.TextXAlignment then
		return textXAlignment
	end
	if typeof(textXAlignment) == "string" then
		local success, result = pcall(function()
			return Enum.TextXAlignment[textXAlignment]
		end)
		if success then
			return result
		end
	end
	return nil
end

local function sanitizeTextAlignmentY(textYAlignment)
	if typeof(textYAlignment) == "EnumItem" and textYAlignment.EnumType == Enum.TextYAlignment then
		return textYAlignment
	end
	if typeof(textYAlignment) == "string" then
		local success, result = pcall(function()
			return Enum.TextYAlignment[textYAlignment]
		end)
		if success then
			return result
		end
	end
	return nil
end

local function sanitizeAction(action): string? -- 1 equivalent call inferred from this helper
	if typeof(action) ~= "string" then
		return nil
	end
	local text = string.upper(string.sub(action, 1, 1)) .. string.lower(string.sub(action, 2))
	if set[text] then
		return text
	end
	return nil
end

local function sanitizeHintType(hintType): string? -- 1 equivalent call inferred from this helper
	if typeof(hintType) ~= "string" then
		return nil
	end
	local lowerHintType = string.lower(hintType)
	if lowerHintType == "image" then
		return "Image"
	elseif lowerHintType == "paper" then
		return "Paper"
	end
	return nil
end

return Red.SharedEvent("Hint", function(data)
	if typeof(data) ~= "table" then
		return nil
	end
	local action = sanitizeAction(data.action) -- inferred equivalent call
	if not action then
		return nil
	end

	if action == "Hide" then
		local v = { action = action }
		local hintId = coerceString(data.hintId) -- inferred equivalent call
		if hintId then
			v.hintId = hintId
		end
		return v
	end
	local hintType = sanitizeHintType(data.hintType) -- inferred equivalent call
	local state

	if not hintType then
		state = nil
	else
		if not hintTypeSet[hintType] then
			return nil
		end

		state = {
			action = action,
			hintType = hintType,
		}
		local hintId = coerceString(data.hintId) -- inferred equivalent call
		if hintId then
			state.hintId = hintId
		end
		local title = coerceString(data.title) -- inferred equivalent call
		if title then
			state.title = title
		end
		local subtitle = coerceString(data.subtitle) -- inferred equivalent call
		if subtitle then
			state.subtitle = subtitle
		end

		local overlayTransparency = data.overlayTransparency
		if typeof(overlayTransparency) == "number" then
			state.overlayTransparency = math.clamp(overlayTransparency, 0, 1)
		end
		local promptText = coerceString(data.promptText) -- inferred equivalent call
		if promptText then
			state.promptText = promptText
		end

		if hintType == "Image" then
			local imageId = sanitizeImageId(data.imageId or data.assetId) -- inferred equivalent call
			if not imageId then
				return nil
			end
			state.imageId = imageId

			local aspectRatio = data.aspectRatio
			if typeof(aspectRatio) == "number" then
				state.aspectRatio = math.clamp(aspectRatio, 0.1, 10)
			end

			local imageColor3 = data.imageColor3 or data.imageColor
			if typeof(imageColor3) == "Color3" then
				state.imageColor3 = imageColor3
			end

			local backgroundColor3 = data.backgroundColor3 or data.backgroundColor
			if typeof(backgroundColor3) == "Color3" then
				state.backgroundColor3 = backgroundColor3
			end

			local backgroundTransparency = data.backgroundTransparency
			if typeof(backgroundTransparency) == "number" then
				state.backgroundTransparency = math.clamp(backgroundTransparency, 0, 1)
			end

			local padding = sanitizeVector2(data.padding)
			if padding then
				state.padding = padding
			end

			return state
		end

		local text = data.text
		if typeof(text) ~= "string" then
			return nil
		end
		state.text = text
		local fontFace = sanitizeFontFace(data.fontFace) -- inferred equivalent call
		if fontFace then
			state.fontFace = fontFace
		end

		local font = sanitizeFont(data.font)
		if font then
			state.font = font
		end

		if not state.font and not state.fontFace then
			state.font = Enum.Font.Gotham
		end

		local textSize = data.textSize
		if typeof(textSize) == "number" then
			state.textSize = math.clamp(math.floor(textSize + 0.5), 6, 200)
		end

		local textWrapped = data.textWrapped
		if typeof(textWrapped) == "boolean" then
			state.textWrapped = textWrapped
		end

		local textScaled = data.textScaled
		if typeof(textScaled) == "boolean" then
			state.textScaled = textScaled
		end

		local richText = data.richText
		if typeof(richText) == "boolean" then
			state.richText = richText
		end

		local textColor3 = data.textColor3 or data.textColor
		if typeof(textColor3) == "Color3" then
			state.textColor3 = textColor3
		end

		local textTransparency = data.textTransparency
		if typeof(textTransparency) == "number" then
			state.textTransparency = math.clamp(textTransparency, 0, 1)
		end

		local textStrokeColor3 = data.textStrokeColor3 or data.textStrokeColor
		if typeof(textStrokeColor3) == "Color3" then
			state.textStrokeColor3 = textStrokeColor3
		end

		local textStrokeTransparency = data.textStrokeTransparency
		if typeof(textStrokeTransparency) == "number" then
			state.textStrokeTransparency = math.clamp(textStrokeTransparency, 0, 1)
		end

		local textXAlignment = sanitizeTextAlignmentX(data.textXAlignment)
		if textXAlignment then
			state.textXAlignment = textXAlignment
		end

		local textYAlignment = sanitizeTextAlignmentY(data.textYAlignment)
		if textYAlignment then
			state.textYAlignment = textYAlignment
		end

		local vector = sanitizeVector2(data.frameSize or data.textSizePixels)
		if vector then
			local x = math.max(vector.X, 1)
			local y = math.max(vector.Y, 1)
			state.frameSize = Vector2.new(x, y)
		end

		local vector_2 = sanitizeVector2(data.canvasSize)
		if vector_2 then
			local x = math.max(vector_2.X, 1)
			local y = math.max(vector_2.Y, 1)
			state.canvasSize = Vector2.new(x, y)
		end

		local backgroundColor3 = data.backgroundColor3 or data.backgroundColor
		if typeof(backgroundColor3) == "Color3" then
			state.backgroundColor3 = backgroundColor3
		end

		local backgroundTransparency = data.backgroundTransparency
		if typeof(backgroundTransparency) == "number" then
			state.backgroundTransparency = math.clamp(backgroundTransparency, 0, 1)
		end

		local padding = sanitizeVector2(data.padding)
		if padding then
			state.padding = padding
		end
		local sizeUDim = sanitizeUDim2(data.sizeUDim or data.textSizeUDim) -- inferred equivalent call
		if sizeUDim then
			state.sizeUDim = sizeUDim
		end

		local lineHeight = data.lineHeight or data.textLineHeight
		if typeof(lineHeight) == "number" then
			state.lineHeight = math.clamp(lineHeight, 0, 10)
		end
	end
	return state
end)