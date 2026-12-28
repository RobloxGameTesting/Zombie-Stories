local CollectionService = game:GetService("CollectionService")

local Plugin = script:FindFirstAncestorOfClass("Plugin")

local Options = require(script.Parent.Options)

local Defaults = {
	Font = Font.new("rbxasset://fonts/families/SourceSansPro.json"),
	Size = 14,
	ScaleSize = nil,
	MinimumSize = nil,
	MaximumSize = nil,

	Color = Color3.fromRGB(0, 0, 0),
	Transparency = 0,
	Pixelated = false,

	Offset = Vector2.zero,
	Rotation = 0,
	StrokeSize = 5,

	StrokeColor = Color3.fromRGB(0, 0, 0),

	ShadowOffset = Vector2.new(0, 20),
	ShadowColor = Color3.fromRGB(50, 50, 50),
	LineHeight = 1,
	CharacterSpacing = 1,
	Truncate = false,
	XAlignment = "Left",
	YAlignment = "Top",
	WordSorting = false,
	LineSorting = false,
	Dynamic = false,
}

local moduleScript
if Plugin then
	for _, descendant in Plugin:GetDescendants() do
		if descendant:HasTag("TextDefaults") then
			moduleScript = require(descendant)
			break
		end
	end
else
	moduleScript = CollectionService:GetTagged("TextDefaults")[1]
	if moduleScript then moduleScript = require(moduleScript) end
end
if moduleScript and type(moduleScript) == "table" then
	for k in moduleScript do
		if Options[k] then Defaults[k] = moduleScript[k] end
	end
end

for k, default in Defaults do
	if default == false then Defaults[k] = nil end
end

return Defaults