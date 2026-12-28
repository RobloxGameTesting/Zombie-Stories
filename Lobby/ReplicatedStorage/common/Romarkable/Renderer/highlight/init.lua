local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Fusion = require(ReplicatedStorage.common:FindFirstChild("Fusion", true))
local New = Fusion.New
local Children = Fusion.Children
local OnEvent = Fusion.OnEvent
local OnChange = Fusion.OnChange
local Out = Fusion.Out
local Ref = Fusion.Ref
local Value = Fusion.Value
local Observer = Fusion.Observer
local Computed = Fusion.Computed
local ForPairs = Fusion.ForPairs
local Spring = Fusion.Spring

local modulesByName = {}
for _, moduleScript in pairs(script.Syntaxes:GetChildren()) do
	modulesByName[moduleScript.Name:lower()] = require(moduleScript)
end

local theme = require("./theme")

local keys = {
	background = "scriptBackground",
	iden = "scriptText",
	keyword = "scriptKeyword",
	builtin = "scriptBuiltin",
	string = "scriptString",
	number = "scriptNumber",
	comment = "scriptComment",
	operator = "scriptOperator",
	custom = "scriptCustom",

	raw = "scriptText",

	text = "scriptText",
	header = "scriptBuiltin",
	quote = "scriptString",
	list = "scriptNumber",
	ruler = "scriptComment",
	code = "scriptKeyword",
}
local texts = table.create(7)
local instancesByParent = table.create(3)

local function SanitizeRichText(text: string)
	return string.gsub(
		string.gsub(
			string.gsub(
				string.gsub(
					string.gsub(text, "&", "&amp;"),
					"<",
					"&lt;"
				),
				">",
				"&gt;"
			),
			'"',
			"&quot;"
		),
		"'",
		"&apos;"
	)
end

local function SanitizeTabs(text: string) -- 1 equivalent call inferred from this helper
	return string.gsub(text, "\t", "    ")
end

local function SanitizeControl(text: string) -- 1 equivalent call inferred from this helper
	return string.gsub(text, "[\0\1\2\3\4\5\6\7\8\11\f\r\14\15\16\17\18\19\20\21\22\23\24\25\26\27\28\29\30\31]+", "")
end

local function highlight(parent, text: string?, syntax: string?)
	text = SanitizeTabs(SanitizeControl(text or parent.Text)) -- inferred equivalent call
	syntax = string.lower(syntax or parent:GetAttribute("syntax") or "lua")
	parent:SetAttribute("syntax", syntax)

	parent.RichText = false
	parent.Text = text
	parent.TextXAlignment = Enum.TextXAlignment.Left
	parent.TextYAlignment = Enum.TextYAlignment.Top

	local textSize = parent.TextSize

	local _, count = string.gsub(text, "\n", "")
	count += 1

	local ratio = parent.TextBounds.Y / count

	local instances = instancesByParent[parent]
	if not instances then
		instances = table.create(count)
		for i = 1, count do
			instances[i] = New("TextLabel")({
				Name = "Line_" .. i,
				RichText = true,
				BackgroundTransparency = 1,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextYAlignment = Enum.TextYAlignment.Top,
				TextColor3 = theme.scriptText,
				Font = parent.Font,
				TextSize = textSize,
				Size = UDim2.new(1, 0, 0, math.ceil(ratio)),
				Position = UDim2.fromScale(0, ratio * (i - 1) / parent.AbsoluteSize.Y),
				Text = "",
				Parent = parent,
			})
		end
	else
		for i = 1, math.max(count, #instances) do
			local guiObject = instances[i]
			if not guiObject then
				guiObject = New("TextLabel")({
					Name = "Line_" .. i,
					RichText = true,
					BackgroundTransparency = 1,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextYAlignment = Enum.TextYAlignment.Top,
					TextColor3 = theme.scriptText,
					Font = parent.Font,
					Parent = parent,
				})
				instances[i] = guiObject
			end

			guiObject.Text = ""
			guiObject.TextSize = textSize
			guiObject.Size = UDim2.new(1, 0, 0, math.ceil(ratio))
			guiObject.Position = UDim2.fromScale(0, ratio * (i - 1) / parent.AbsoluteSize.Y)
		end
	end

	local texts2 = {}
	local i = 0
	local i2 = 1
	for k, text2 in (modulesByName[syntax] or modulesByName.lua).scan(text) do
		local parts = string.split(SanitizeRichText(text2), "\n")
		for j, text3 in ipairs(parts) do
			if j > 1 then
				instances[i2].Text = table.concat(texts2)

				i2 += 1
				i = 0
				table.clear(texts2)
			end

			i += 1
			if keys[k] ~= "scriptText" and string.find(text3, "[%S%C]") then
				texts2[i] = string.format(texts[k], text3)
			else
				texts2[i] = text3
			end
		end
	end

	instances[i2].Text = table.concat(texts2)

	instancesByParent[parent] = instances

	local connections = {}

	local function clean()
		for _, instance in ipairs(instances) do
			instance:Destroy()
		end
		table.clear(instances)

		instancesByParent[parent] = nil
		for _, connection in ipairs(connections) do
			connection:Disconnect()
		end
		connections = nil
	end

	table.insert(connections, parent.AncestryChanged:Connect(function()
		if parent:IsDescendantOf(game) then
			return
		end
		clean()
	end))
	table.insert(connections, parent:GetPropertyChangedSignal("TextBounds"):Connect(function()
		highlight(parent, text, syntax)
	end))
	table.insert(connections, parent:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		highlight(parent, text, syntax)
	end))

	return clean
end

local function updateColors()
	for k, key in pairs(keys) do
		local color = theme[key]:get(false)

		texts[k] = '<font color="#' .. string.format("%.2x%.2x%.2x", color.R * 255, color.G * 255, color.B * 255)
			.. '">%s</font>'
	end

	for guiObject in pairs(instancesByParent) do
		highlight(guiObject, guiObject.Text, guiObject:GetAttribute("syntax"))
	end
end

pcall(updateColors)
for text, value in pairs(theme) do
	if string.match(text, "^script") then
		Observer(value):onChange(function()
			task.defer(pcall, updateColors)
		end)
	end
end

return {
	UpdateColors = updateColors,
	Highlight = highlight,
}