local TweenService = game:GetService("TweenService")
local common = game.ReplicatedStorage.common
local modules = game.ReplicatedStorage.place.Modules
local MouseModule = require(modules.MouseModule)
local Fusion = require(common:WaitForChild("Fusion"))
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
local UISounds = require(
	common:WaitForChild("ZS_Framework"):WaitForChild("UI"):WaitForChild("UIKit"):WaitForChild("UISounds")
)

local value = Value()
local value2 = Value()
local currentVersion

local function pressEffectAndClickEvent(version, p, _) -- 1 equivalent call inferred from this helper
	local _ = p or version.ZIndex
	local mouseEnterLeaveEvent, v, v2, _, _, v3 = MouseModule.MouseEnterLeaveEvent(version)
	v2:Connect(UISounds.Click)
	version.ClipsDescendants = true

	return v2, nil, mouseEnterLeaveEvent, v, v3
end

local colors = {
	Major = Color3.fromRGB(172, 255, 172),
	Minor = Color3.fromRGB(100, 198, 255),
	Patch = Color3.fromRGB(252, 232, 113),
}

local function addVersion(version: string, kind: string, order: number)
	local frame = New("Frame")({
		Name = "ListItem_" .. version,
		ZIndex = 15,
		BackgroundTransparency = 1,
		BackgroundColor3 = Color3.new(0, 0, 0),
		LayoutOrder = -order,
		Size = UDim2.fromScale(1, 0.23),
		SizeConstraint = Enum.SizeConstraint.RelativeXX,

		[Children] = {
			New("TextLabel")({
				Name = "TextLabel",
				FontFace = Font.new(
					"rbxasset://fonts/families/SourceSansPro.json",
					Enum.FontWeight.Bold,
					Enum.FontStyle.Normal
				),
				ZIndex = 15,
				Text = "v" .. version,
				TextColor3 = colors[kind],
				TextScaled = true,
				TextSize = 14,
				TextWrapped = true,
				TextXAlignment = Enum.TextXAlignment.Left,
				BackgroundTransparency = 1,
				Size = UDim2.fromScale(0.92, 1),
				SizeConstraint = Enum.SizeConstraint.RelativeXY,
				Position = UDim2.fromScale(0.08, 0),
			}),
			New("ImageLabel")({
				Name = "Unread",
				ZIndex = 15,
				Image = "rbxassetid://4175209485",
				ImageColor3 = Color3.fromRGB(242, 63, 66),
				Visible = false,
				BackgroundTransparency = 1,
				Size = UDim2.fromScale(0.3, 0.3),
				SizeConstraint = Enum.SizeConstraint.RelativeYY,
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0, 0.5),
			}),
		},
	})

	frame.Parent = value:get()

	return frame
end

local function buttonPressed(version) -- 2 equivalent calls inferred from this helper
	if currentVersion then
		currentVersion.BackgroundTransparency = 1
	end
	currentVersion = version
	version.BackgroundTransparency = 0.75
end

local function setupVersions(moduleScripts, callback)
	local foundModule, foundVersion

	for _, moduleScript in moduleScripts do
		local module = require(moduleScript)

		local version = addVersion(module.Version, module.Type, module.Order)

		pressEffectAndClickEvent(version, 15):Connect(function() -- inferred equivalent call
			buttonPressed(version) -- inferred equivalent call
			callback(module.Version)
		end)

		local function isMajorOrMinor(kind: string): boolean -- 4 equivalent calls inferred from this helper
			return kind == "Major" or kind == "Minor"
		end

		if
			not foundModule
			or not isMajorOrMinor(foundModule.Type) -- inferred equivalent call
				and (isMajorOrMinor(module.Type) or module.Order > foundModule.Order) -- inferred equivalent call
			or isMajorOrMinor(foundModule.Type) and isMajorOrMinor(module.Type) and module.Order > foundModule.Order -- inferred equivalent call
		then
			foundModule = module
			foundVersion = version
		end
	end

	local version
	if foundModule then
		buttonPressed(foundVersion) -- inferred equivalent call
		callback(foundModule.Version)
		version = foundModule.Version

		local now = DateTime.now()

		if now.UnixTimestamp - foundModule.DateTime.UnixTimestamp <= 604800 then
			value2:get().Visible = true
		end
	end

	return version
end

local frame = New("Frame")({
	Name = "VersionList",
	AnchorPoint = Vector2.new(1, 0.5),
	BackgroundColor3 = Color3.fromRGB(29, 40, 54),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromScale(0.7, 1),
	SizeConstraint = Enum.SizeConstraint.RelativeYY,
	ZIndex = 14,

	[Children] = {
		New("UICorner")({
			Name = "UICorner",
			CornerRadius = UDim.new(0.02, 0),
		}),

		New("UIGradient")({
			Name = "UIGradient",
			Rotation = 110,
			Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.new(1, 1, 1)),
				ColorSequenceKeypoint.new(1, Color3.new(0.3, 0.3, 0.3)),
			}),
		}),

		New("TextLabel")({
			Name = "NewLabel",
			Visible = false,
			FontFace = Font.new(
				"rbxasset://fonts/families/SourceSansPro.json",
				Enum.FontWeight.Bold,
				Enum.FontStyle.Normal
			),
			Text = "NEW!",
			TextColor3 = Color3.fromRGB(222, 255, 103),
			TextScaled = true,
			TextSize = 14,
			TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Right,
			AnchorPoint = Vector2.new(1, 0),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			Position = UDim2.fromScale(-0.01, 0.011),
			Size = UDim2.fromScale(0.18, 0.06),
			ZIndex = 15,
			[Ref] = value2,
		}),

		New("ScrollingFrame")({
			Name = "ScrollingFrame",
			AutomaticCanvasSize = Enum.AutomaticSize.Y,
			ScrollingDirection = Enum.ScrollingDirection.Y,
			CanvasSize = UDim2.new(),
			ScrollBarImageColor3 = Color3.fromRGB(0, 0, 0),
			Active = true,
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(0, 15),
			Size = UDim2.new(0.285, 0, 1, -30),
			[Ref] = value,
			[Children] = {
				New("UIListLayout")({
					Name = "UIListLayout",
					SortOrder = Enum.SortOrder.LayoutOrder,
				}),
			},
		}),
	},
})

-- Functions the bytecode holds but nothing creates:
do
	local guiObject, zIndex, TweenService2 -- captured from code that is gone
	local function unused(a, b)
		local circle = Instance.new("ImageLabel")
		circle.Name = "circle"
		circle.Image = "rbxassetid://4175209485"
		circle.BackgroundTransparency = 1
		circle.AnchorPoint = Vector2.new(0.5, 0.5)
		circle.Position = UDim2.new(0, a - guiObject.AbsolutePosition.X, 0, b - guiObject.AbsolutePosition.Y)
		circle.Size = UDim2.new(0, 0, 0, 0)
		circle.ZIndex = zIndex
		circle.ImageTransparency = 0.75
		circle.Parent = guiObject

		local v = math.max(guiObject.AbsoluteSize.X, guiObject.AbsoluteSize.Y) * 2.2
		local tween = TweenService2:Create(
			circle,
			TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
			{ Size = UDim2.new(0, v, 0, v), ImageTransparency = 1 }
		)
		tween.Completed:Connect(function()
			circle:Destroy()
		end)
		tween:Play()
	end
end

return function(items, callback)
	local version = setupVersions(items, callback)
	return frame, version
end