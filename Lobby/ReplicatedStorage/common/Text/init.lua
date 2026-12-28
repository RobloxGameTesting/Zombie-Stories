--!native
local CollectionService = game:GetService("CollectionService")
local TextService = game:GetService("TextService")

local Plugin = script:FindFirstAncestorOfClass("Plugin")

local moduleScript
if Plugin then
	for _, descendant in Plugin:GetDescendants() do
		if descendant:HasTag("Signal") then
			moduleScript = require(descendant)
			if type(moduleScript) ~= "table" or not moduleScript.new then
				break
			end
			moduleScript = moduleScript.new
			break
		end
	end
else
	moduleScript = CollectionService:GetTagged("Signal")[1]
	if moduleScript then
		moduleScript = require(moduleScript)
		if type(moduleScript) == "table" and moduleScript.new then
			moduleScript = moduleScript.new
		end
	end
end

local CurrentCamera = workspace.CurrentCamera

local Options = require(script.Options)

local Defaults = require(script.Defaults)

local CorrectOptions = require(script.CorrectOptions)

local count = 0
local dict = {}
local count2 = 0
local dict2 = {}
local count3 = 0
local uiStrokes = {}
local count4 = 0
local list = {}
local function getTextLabel() -- 3 equivalent calls inferred from this helper
	local entry = dict[count]
	if not entry then
		count += 1
		return Instance.new("TextLabel")
	end
	dict[count] = nil
	count -= 1
	return entry
end
local function getImageLabel() -- 5 equivalent calls inferred from this helper
	local entry = dict2[count2]
	if not entry then
		count2 += 1
		return Instance.new("ImageLabel")
	end
	dict2[count2] = nil
	count2 -= 1
	return entry
end
local function getUIStroke() -- 3 equivalent calls inferred from this helper
	local uiStroke = uiStrokes[count3]
	if not uiStroke then
		count3 += 1
		return Instance.new("UIStroke")
	end
	uiStrokes[count3] = nil
	count3 -= 1
	return uiStroke
end
local function getFolder() -- 2 equivalent calls inferred from this helper
	local item = list[count4]
	if not item then
		count4 += 1
		return Instance.new("Folder")
	end
	list[count4] = nil
	count4 -= 1
	return item
end

local textsByGuiObject = {}
local statesByGuiObject = {}
local bounds = {}
local connections = {}
local updateSignals = if moduleScript then {} else nil

local getTextBoundsParams = Instance.new("GetTextBoundsParams")
getTextBoundsParams.Size = 100

local dict3 = {}

local Fonts = require(script.Fonts)

local Text = {}

function Text.GetText(key)
	local text: string = textsByGuiObject[key]
	if not text then error("Invalid frame.", 2) end
	return text
end

function Text.GetOptions(key)
	local state = statesByGuiObject[key]
	if not state then error("Invalid frame.", 2) end
	return statesByGuiObject[key]
end

function Text.GetBounds(key)
	local bound: Vector2 = bounds[key]
	if not bound then error("Invalid frame.", 2) end
	return bound
end

function Text.GetUpdateSignal(key)
	local updateSignal = updateSignals[key]
	if not updateSignal then error("Invalid frame.", 2) end
	return updateSignal
end

function Text.GetCharacters(instance)
	local state = statesByGuiObject[instance]
	if not state then error("Invalid frame.", 2) end

	return coroutine.wrap(function()
		local lineSorting = state.LineSorting
		local wordSorting = state.WordSorting

		if lineSorting and wordSorting then
			local count = 0

			for _, folder in instance:GetChildren() do
				if folder:IsA("Folder") then
					for _, child in folder:GetChildren() do
						for _, child2 in child:GetChildren() do
							count += 1

							coroutine.yield(count, child2)
						end
					end
				end
			end
		elseif lineSorting or wordSorting then
			local count = 0

			for _, folder in instance:GetChildren() do
				if folder:IsA("Folder") then
					for _, child in folder:GetChildren() do
						count += 1

						coroutine.yield(count, child)
					end
				end
			end
		else
			local className = type(state.Font) == "table" and "TextLabel" or "ImageLabel"

			for i, child in instance:GetChildren() do
				if child:IsA(className) then
					coroutine.yield(i, child)
				end
			end
		end
	end)
end

local function clear(guiObject)
	local state = statesByGuiObject[guiObject]
	local list2, className

	if type(state.Font) == "table" then
		list2 = dict2
		className = "ImageLabel"
	else
		list2 = dict
		className = "TextLabel"
	end

	local function stashCharacter(child)
		child.Parent = nil
		table.insert(list2, child)

		local uiStroke = child:FindFirstChildOfClass("UIStroke")
		if uiStroke then
			uiStroke.Parent = nil
			uiStrokes[count3 + 1] = uiStroke
		end

		local firstChildOfClass = child:FindFirstChildOfClass(className)
		if firstChildOfClass then
			firstChildOfClass.Parent = nil
			table.insert(list2, firstChildOfClass)

			local uiStroke2 = firstChildOfClass:FindFirstChildOfClass("UIStroke")
			if uiStroke2 then
				uiStroke2.Parent = nil
				uiStrokes[count3 + 1] = uiStroke2
			end
		end
	end

	local lineSorting: boolean?, wordSorting: boolean? = state.LineSorting, state.WordSorting

	if lineSorting and wordSorting then
		for _, folder in guiObject:GetChildren() do
			if not folder:IsA("Folder") then
				continue
			end
			folder.Parent = nil
			list[count4 + 1] = folder

			for _, child in folder:GetChildren() do
				child.Parent = nil
				list[count4 + 1] = child

				for _, child2 in child:GetChildren() do
					stashCharacter(child2)
				end
			end
		end
	elseif lineSorting or wordSorting then
		for _, folder in guiObject:GetChildren() do
			if not folder:IsA("Folder") then
				continue
			end
			folder.Parent = nil
			list[count4 + 1] = folder

			for _, child in folder:GetChildren() do
				stashCharacter(child)
			end
		end
	else
		for _, child in guiObject:GetChildren() do
			if child:IsA(className) then
				stashCharacter(child)
			end
		end
	end
end
local function render(parent, text, state)
	local absoluteSize = parent.AbsoluteSize

	local x = absoluteSize.X
	local y = absoluteSize.Y

	local font = state.Font

	local textSize = state.Size

	local color = state.Color
	local transparency = state.Transparency

	local offset = state.Offset
	local v, v2
	local rotation = state.Rotation

	local thickness = state.StrokeSize

	local shadowOffset = state.ShadowOffset
	local v3, v4

	local lineHeight = state.LineHeight
	local characterSpacing = state.CharacterSpacing

	local truncate = state.Truncate

	local xAlignment = state.XAlignment
	local yAlignment = state.YAlignment

	local wordSorting = state.WordSorting
	local lineSorting = state.LineSorting

	local scaleSize = state.ScaleSize
	if scaleSize then
		if scaleSize:sub(1, 1) == "R" then
			local guiBase = parent:FindFirstAncestorOfClass("GuiBase")

			local vector
			if guiBase then
				vector = if guiBase:IsA("ScreenGui") then CurrentCamera.ViewportSize else guiBase.AbsoluteSize
			else
				vector = Vector2.zero
			end

			if scaleSize == "RootX" then
				textSize = textSize * 0.01 * vector.X
			elseif scaleSize == "RootY" then
				textSize = textSize * 0.01 * vector.Y
			else
				textSize = textSize * 0.01 * (vector.X + vector.Y) / 2
			end
		elseif scaleSize == "FrameX" then
			textSize = textSize * 0.01 * x
		elseif scaleSize == "FrameY" then
			textSize = textSize * 0.01 * y
		else
			textSize = textSize * 0.01 * (x + y) / 2
		end

		if textSize < 1 then
			textSize = 1
		else
			local minimumSize = state.MinimumSize
			if minimumSize and minimumSize > state.Size then
				state.Size = minimumSize
			end
			local maximumSize = state.MaximumSize
			if maximumSize and maximumSize < state.Size then
				state.Size = maximumSize
			end

			if type(font) ~= "table" and textSize > 100 then
				textSize = 100
			end
		end

		textSize = math.round(textSize)

		v = math.round(offset.X * 0.01 * textSize)
		v2 = math.round(offset.Y * 0.01 * textSize)
		if thickness then thickness = math.round(thickness * 0.01 * textSize) end
		if shadowOffset then
			v3 = math.round(shadowOffset.X * 0.01 * textSize)
			v4 = math.round(shadowOffset.Y * 0.01 * textSize)
		end
	else
		textSize = math.round(textSize)

		v = offset.X
		v2 = offset.Y
		if shadowOffset then
			v3 = shadowOffset.X
			v4 = shadowOffset.Y
		end
	end

	local product = lineHeight * textSize
	local fn, fn2

	if type(font) == "table" then
		local image = "rbxassetid://" .. tostring(font.Image)
		local ratio = textSize / font.Size
		local characters = font.Characters
		local resampleMode = if state.Pixelated then Enum.ResamplerMode.Pixelated else Enum.ResamplerMode.Default

		fn = function(key)
			local character = characters[key]
			if character then
				return character[6] * textSize * characterSpacing
			end
			return textSize * characterSpacing
		end
		if shadowOffset then
			local shadowColor = state.ShadowColor
			local shadowTransparency = state.ShadowTransparency

			fn2 = function(key, p, p2)
				local character = characters[key]
				if character then
					local x = character[1]
					local y = character[2]
					local vector2 = Vector2.new(x, y)
					local imageRectOffset = character[3]

					local sum = p + character[4] * textSize
					local sum2 = p2 + character[5] * textSize
					local udim = UDim2.fromOffset(
						math.round(sum + x * ratio) - math.round(sum),
						math.round(sum2 + y * ratio) - math.round(sum2)
					)
					local imageLabel = getImageLabel() -- inferred equivalent call
					imageLabel.BackgroundTransparency = 1
					imageLabel.Image = image
					imageLabel.ImageColor3 = shadowColor
					imageLabel.ImageTransparency = shadowTransparency
					imageLabel.ResampleMode = resampleMode

					imageLabel.ImageRectSize = vector2
					imageLabel.ImageRectOffset = imageRectOffset

					imageLabel.Size = udim
					imageLabel.Position = UDim2.fromOffset(
						math.round(sum) + v + v3,
						math.round(sum2) + v2 + v4
					)
					imageLabel.Rotation = rotation
					local main = getImageLabel() -- inferred equivalent call
					main.BackgroundTransparency = 1
					main.Image = image
					main.ImageColor3 = color
					main.ImageTransparency = transparency
					main.ResampleMode = resampleMode

					main.ImageRectSize = vector2
					main.ImageRectOffset = imageRectOffset

					main.Size = udim
					main.Position = UDim2.fromOffset(-v3, -v4)

					main.Name = "Main"
					main.Parent = imageLabel

					return imageLabel
				end
				local imageLabel = getImageLabel() -- inferred equivalent call
				imageLabel.BackgroundTransparency = 1
				imageLabel.Image = "rbxassetid://75989824347198"
				imageLabel.ImageColor3 = color
				imageLabel.ImageTransparency = transparency
				imageLabel.ResampleMode = resampleMode

				imageLabel.Size = UDim2.fromOffset(textSize, textSize)
				imageLabel.Position = UDim2.fromOffset(
					math.round(p + textSize) + v,
					math.round(p2 + textSize) + v2
				)
				imageLabel.Rotation = rotation

				return imageLabel
			end
		else
			fn2 = function(key, p, p2)
				local character = characters[key]
				if character then
					local imageLabel = getImageLabel() -- inferred equivalent call
					imageLabel.BackgroundTransparency = 1
					imageLabel.Image = image
					imageLabel.ImageColor3 = color
					imageLabel.ImageTransparency = transparency
					imageLabel.ResampleMode = resampleMode

					local x = character[1]
					local y = character[2]
					imageLabel.ImageRectSize = Vector2.new(x, y)
					imageLabel.ImageRectOffset = character[3]

					local sum = p + character[4] * textSize
					local sum2 = p2 + character[5] * textSize
					imageLabel.Size = UDim2.fromOffset(
						math.round(sum + x * ratio) - math.round(sum),
						math.round(sum2 + y * ratio) - math.round(sum2)
					)
					imageLabel.Position = UDim2.fromOffset(
						math.round(sum) + v,
						math.round(sum2) + v2
					)
					imageLabel.Rotation = rotation

					return imageLabel
				end
				local imageLabel = getImageLabel() -- inferred equivalent call
				imageLabel.BackgroundTransparency = 1
				imageLabel.Image = "rbxassetid://75989824347198"
				imageLabel.ImageColor3 = color
				imageLabel.ImageTransparency = transparency

				imageLabel.Size = UDim2.fromOffset(textSize, textSize)
				imageLabel.Position = UDim2.fromOffset(
					math.round(p + textSize) + v,
					math.round(p2 + textSize) + v2
				)
				imageLabel.Rotation = rotation

				return imageLabel
			end
		end
	else
		local strokeColor, strokeTransparency
		if thickness then
			if thickness < 1 then thickness = 1 end
			strokeColor = state.StrokeColor
			strokeTransparency = state.StrokeTransparency
		end

		local v5 = 1 / characterSpacing
		local text2 = font.Family .. tostring(font.Weight.Value) .. tostring(font.Style.Value)

		fn = function(text)
			local text3 = text .. text2
			local v = dict3[text3]
			if not v then
				getTextBoundsParams.Text = text
				getTextBoundsParams.Font = font
				v = TextService:GetTextBoundsAsync(getTextBoundsParams).X * 0.01
				dict3[text3] = v
			end
			return v * textSize * characterSpacing
		end
		if shadowOffset then
			local shadowColor = state.ShadowColor
			local shadowTransparency = state.ShadowTransparency

			fn2 = function(text, p, p2, p3)
				local udim = UDim2.fromOffset(math.round(p3 * v5), textSize)
				local textLabel = getTextLabel() -- inferred equivalent call
				textLabel.BackgroundTransparency = 1
				textLabel.Text = text
				textLabel.TextSize = textSize
				textLabel.TextColor3 = shadowColor
				textLabel.TextTransparency = shadowTransparency
				textLabel.FontFace = font
				textLabel.TextXAlignment = Enum.TextXAlignment.Left
				textLabel.TextYAlignment = Enum.TextYAlignment.Top

				textLabel.Size = udim
				textLabel.Rotation = rotation
				textLabel.Position = UDim2.fromOffset(
					p + v + v3,
					p2 + v2 + v4
				)
				local main = getTextLabel() -- inferred equivalent call
				main.BackgroundTransparency = 1
				main.Text = text
				main.TextSize = textSize
				main.TextColor3 = color
				main.TextTransparency = transparency
				main.FontFace = font
				main.TextXAlignment = Enum.TextXAlignment.Left
				main.TextYAlignment = Enum.TextYAlignment.Top

				main.Size = udim
				main.Position = UDim2.fromOffset(-v3, -v4)

				main.Name = "Main"
				main.Parent = textLabel

				if thickness then
					local uiStroke = getUIStroke() -- inferred equivalent call
					uiStroke.Thickness = thickness
					uiStroke.Color = strokeColor
					uiStroke.Transparency = strokeTransparency
					uiStroke.Parent = main
					local uiStroke2 = getUIStroke() -- inferred equivalent call
					uiStroke2.Thickness = thickness
					uiStroke2.Color = strokeColor
					uiStroke2.Transparency = strokeTransparency
					uiStroke2.Parent = textLabel
				end

				return textLabel
			end
		else
			fn2 = function(text, p, p2, p3)
				local textLabel = getTextLabel() -- inferred equivalent call
				textLabel.BackgroundTransparency = 1
				textLabel.Text = text
				textLabel.TextSize = textSize
				textLabel.TextColor3 = color
				textLabel.TextTransparency = transparency
				textLabel.FontFace = font
				textLabel.TextXAlignment = Enum.TextXAlignment.Left
				textLabel.TextYAlignment = Enum.TextYAlignment.Top

				textLabel.Size = UDim2.fromOffset(math.round(p3 * v5), textSize)
				textLabel.Rotation = rotation
				textLabel.Position = UDim2.fromOffset(
					p + v,
					p2 + v2
				)

				if thickness then
					local uiStroke = getUIStroke() -- inferred equivalent call
					uiStroke.Thickness = thickness
					uiStroke.Color = strokeColor
					uiStroke.Transparency = strokeTransparency
					uiStroke.Parent = textLabel
				end

				return textLabel
			end
		end
	end

	local x2 = if xAlignment == "Justified" then x else 0

	local result = fn(" ")

	local result2 = fn(".")
	local v5 = result2 * 3

	local entries = {}

	local found, fn3
	if truncate then
		fn3 = function()
			local len = #entries

			local entry = entries[len]
			local list = entry[1]

			if #list == 0 then
				entry[2] = v5

				local list2 = { ".", result2 }
				list[1] = { list2, list2, list2 }
				return
			end

			local v = v5
			for _, item in list do
				if item then
					for _, v6 in item do
						v += v6[2]
					end
				end
				v += result
			end

			for i = #list, 1, -1 do
				local item = list[i]

				if not item then
					list[i] = nil
					v -= result
				else
					if v < x then
						entry[2] = v

						local list2 = { ".", result2 }
						local len2 = #item
						item[len2 + 1] = list2
						item[len2 + 2] = list2
						item[len2 + 3] = list2
						return
					end

					for j = #item, 2, -1 do
						v -= item[j][2]
						item[j] = nil

						if v < x then
							entry[2] = v

							local list2 = { ".", result2 }
							local len2 = #item
							item[len2 + 1] = list2
							item[len2 + 2] = list2
							item[len2 + 3] = list2
							return
						end
					end

					v -= result + item[1][2]
					list[i] = nil
				end
			end

			if len == 1 then
				entry[2] = v5

				local list2 = { ".", result2 }
				table.insert(list, { list2, list2, list2 })
			else
				entries[len] = nil
				fn3()
			end
		end
	end

	local v6 = {}
	local v7 = -result

	local i = 1

	for _, v8 in text:split("\n") do
		if v8 == "" then
			if #v6 > 0 then
				if v7 > x2 then
					x2 = v7
				end

				entries[i] = { v6, v7 }
				i += 1
			end

			entries[i] = { {}, 0 }
			i += 1

			v7 = -result
			v6 = {}
		else
			local i2 = 1
			for _, v9 in v8:split(" ") do
				if v9 == "" then
					v6[i2] = false
					i2 += 1
					v7 += result
				else
					local v10 = result
					local dict = {}

					local i3 = 1
					for match in v9:gmatch(utf8.charpattern) do
						local result3 = fn(match)
						v10 += result3
						dict[i3] = { match, result3 }
						i3 += 1
					end

					if x < v7 + v10 and i2 > 1 then
						if v7 < x and v7 > x2 then
							x2 = v7
						end

						if truncate and y < i * product + textSize then
							v6[i2] = dict

							entries[i] = { v6, v7 }
							i += 1

							fn3()
							found = true
							break
						end

						entries[i] = { v6, v7 }
						i += 1

						v6 = { dict }
						i2 = 2
						v7 = v10
					else
						v6[i2] = dict
						i2 += 1
						v7 += v10
					end
				end
			end

			if v7 > x2 then
				x2 = v7
			end

			if found then
				break
			end
			entries[i] = { v6, v7 }
			i += 1

			v6 = {}
			v7 = -result
		end
	end

	local y2, v8, v9

	if yAlignment == "Top" then
		y2 = (i - 2) * product + textSize
		v8 = 0
		v9 = 0
	elseif yAlignment == "Center" then
		y2 = (i - 2) * product + textSize
		v8 = 0
		v9 = math.round((y - y2) / 2)
	elseif yAlignment == "Bottom" then
		y2 = (i - 2) * product + textSize
		v8 = 0
		v9 = y - y2
	elseif #entries == 1 then
		y2 = textSize
		v8 = 0
		v9 = 0
	else
		y2 = y
		local v10 = i - 2
		v8 = (y - (v10 * product + textSize)) / v10
		v9 = 0
	end

	local name = 0
	local name2 = 0

	for name3, entry in entries do
		local entry2 = entry[1]
		local v10, v11

		if xAlignment == "Left" then
			v10 = 0
			v11 = 0
		elseif xAlignment == "Center" then
			v10 = 0
			v11 = math.round((x - entry[2]) / 2)
		elseif xAlignment == "Right" then
			v10 = 0
			v11 = x - entry[2]
		else
			local len = #entry2
			v10 = if len > 1 then (x - entry[2]) / (len - 1) else 0

			v11 = 0
		end

		local currentParent = parent
		if lineSorting then
			currentParent = getFolder() -- inferred equivalent call
			currentParent.Name = tostring(name3)
			currentParent.Parent = parent
		end

		for name4, v12 in entry2 do
			if v12 then
				local parent2

				if wordSorting then
					parent2 = getFolder() -- inferred equivalent call

					if lineSorting then
						parent2.Name = tostring(name4)
					else
						name += 1
						parent2.Name = tostring(name)
					end

					parent2.Parent = currentParent
				else
					parent2 = currentParent
				end

				for name5, v13 in v12 do
					local entry3 = v13[2]

					local result3 = fn2(v13[1], v11, v9, entry3)

					if lineSorting or wordSorting then
						result3.Name = tostring(name5)
					else
						name2 += 1
						result3.Name = tostring(name2)
					end

					result3.Parent = parent2

					v11 += entry3
				end
			end

			v11 += result + v10
		end

		v9 += product + v8
	end

	bounds[parent] = Vector2.new(x2, y2)

	if moduleScript then updateSignals[parent]:Fire() end
end

local function enableDynamic(guiObject, _) -- 2 equivalent calls inferred from this helper
	connections[guiObject] = guiObject:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		clear(guiObject)

		local text: string = textsByGuiObject[guiObject]
		if text == "" then
			bounds[guiObject] = Vector2.zero
			if moduleScript then updateSignals[guiObject]:Fire() end
		else
			render(guiObject, text, statesByGuiObject[guiObject])
		end
	end)
end
local function create(guiObject, text, state) -- 4 equivalent calls inferred from this helper
	textsByGuiObject[guiObject] = text
	statesByGuiObject[guiObject] = state

	if text == "" then
		bounds[guiObject] = Vector2.zero
		if moduleScript then updateSignals[guiObject]:Fire() end
	else
		render(guiObject, text, state)
	end
end

function Text.Create(guiObject, value: string, p)
	local state = statesByGuiObject[guiObject]

	if not (state or typeof(guiObject) == "Instance" and guiObject:IsA("GuiObject")) then
		error("Invalid frame.", 2)
	end
	if type(value) ~= "string" then error("Invalid text.", 2) end

	if state then
		clear(guiObject)

		if type(p) == "table" then
			local v = p
			p = state
			for k, v2 in v do
				if Options[k] then
					if v2 then
						p[k] = v2
					else
						p[k] = nil
					end
				else
					warn("Invalid option '" .. k .. "'.")
				end
			end

			CorrectOptions(p)
		else
			p = state
		end

		if type(p.Dynamic) ~= "boolean" then
			p.Dynamic = Defaults.Dynamic
		end
		if p.Dynamic == true then
			create(guiObject, value, p) -- inferred equivalent call
			enableDynamic(guiObject) -- inferred equivalent call
		else
			if not p.Dynamic then
				local connection = connections[guiObject]
				if connection then connection:Disconnect() end
			end

			p.Dynamic = nil
			create(guiObject, value, p) -- inferred equivalent call
		end

		return
	elseif moduleScript then
		updateSignals[guiObject] = moduleScript()
	end

	if type(p) == "table" then
		for k in p do
			if not Options[k] then
				p[k] = nil
				warn("Invalid option '" .. k .. "'.")
			end
		end
	else
		p = {}
	end
	CorrectOptions(p)

	if type(p.Dynamic) ~= "boolean" then
		p.Dynamic = Defaults.Dynamic
	end
	if p.Dynamic == true then
		create(guiObject, value, p) -- inferred equivalent call
		enableDynamic(guiObject) -- inferred equivalent call
	else
		if not p.Dynamic then
			local connection = connections[guiObject]
			if connection then connection:Disconnect() end
		end

		p.Dynamic = nil
		create(guiObject, value, p) -- inferred equivalent call
	end

	guiObject.Destroying:Once(function()
		clear(guiObject)

		if moduleScript then
			updateSignals[guiObject]:Destroy()
			updateSignals[guiObject] = nil
		end

		connections[guiObject] = nil

		textsByGuiObject[guiObject] = nil
		statesByGuiObject[guiObject] = nil
		bounds[guiObject] = nil
	end)
end

return table.freeze(Text)