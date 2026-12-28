local Art = {}

Art.PUMPKIN_IMAGE = "rbxassetid://123364238082796"

Art.HALLOWEEN_CANDY_ICON = "rbxassetid://128463603579793"
Art.CANDY_ICON = Art.HALLOWEEN_CANDY_ICON
Art.ITEM_ICONS = {
	["3119"] = "rbxassetid://113708181789975",
	["1347"] = "rbxassetid://81863164464832",
	["1348"] = "rbxassetid://75151243698689",
	["1349"] = "rbxassetid://108169802202368",
	["2161"] = "rbxassetid://70878772387958",
	["4040"] = "rbxassetid://117084827906657",
	["4041"] = "rbxassetid://95408941502322",
	["1350"] = "rbxassetid://139216018807081",
	["3122"] = nil,
	["3121"] = nil,
}

function Art.ItemIcon(key)
	return Art.ITEM_ICONS[key]
end

function Art.CharmImage(id)
	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	local Charm = require(ReplicatedStorage.common.SharedResources.Attachments.AttachmentProperties.Charm)
	for _, v in pairs(Charm) do
		if v.ID == id then
			return v.Image
		end
	end
	return nil
end

function Art.CharmName(id): string?
	local ReplicatedStorage = game:GetService("ReplicatedStorage")
	local Charm = require(ReplicatedStorage.common.SharedResources.Attachments.AttachmentProperties.Charm)
	for k, v in pairs(Charm) do
		if v.ID == id then
			return string.upper(v.Alias or k)
		end
	end
	return nil
end

local color = Color3.fromRGB(255, 138, 30)
local color2 = Color3.fromRGB(196, 86, 12)
local color3 = Color3.fromRGB(86, 140, 52)
Art.PUMPKIN = color

local function round(scope) -- 5 equivalent calls inferred from this helper
	return scope:New("UICorner")({ CornerRadius = UDim.new(1, 0) })
end

function Art.Pumpkin(scope, guiObject)
	local zIndex = guiObject.ZIndex or 3
	if Art.PUMPKIN_IMAGE then
		return scope:New("ImageLabel")({
			Name = guiObject.Name or "Pumpkin",
			AnchorPoint = guiObject.AnchorPoint or Vector2.new(0.5, 0.5),
			Position = guiObject.Position or UDim2.fromScale(0.5, 0.5),
			Size = guiObject.Size,
			BackgroundTransparency = 1,
			Image = Art.PUMPKIN_IMAGE,
			ScaleType = Enum.ScaleType.Fit,
			ZIndex = zIndex,
		})
	end
	return scope:New("Frame")({
		Name = guiObject.Name or "Pumpkin",
		AnchorPoint = guiObject.AnchorPoint or Vector2.new(0.5, 0.5),
		Position = guiObject.Position or UDim2.fromScale(0.5, 0.5),
		Size = guiObject.Size,
		BackgroundTransparency = 1,
		ZIndex = zIndex,
		[scope.Children] = {
			scope:New("UIAspectRatioConstraint")({ AspectRatio = 1.25 }),
			scope:New("Frame")({
				Name = "Stem",
				AnchorPoint = Vector2.new(0.5, 0),
				Position = UDim2.fromScale(0.52, 0),
				Size = UDim2.fromScale(0.12, 0.22),
				BackgroundColor3 = color3,
				BorderSizePixel = 0,
				Rotation = 12,
				ZIndex = zIndex,
				[scope.Children] = { scope:New("UICorner")({ CornerRadius = UDim.new(0.3, 0) }) },
			}),
			scope:New("Frame")({
				Name = "Body",
				AnchorPoint = Vector2.new(0.5, 1),
				Position = UDim2.fromScale(0.5, 1),
				Size = UDim2.fromScale(1, 0.84),
				BackgroundColor3 = color,
				BorderSizePixel = 0,
				ZIndex = zIndex + 1,
				[scope.Children] = {
					round(scope), -- inferred equivalent call
					scope:New("UIGradient")({
						Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(170, 170, 170)),
						Rotation = 90,
					}),
					scope:New("UIStroke")({ Color = color2, Thickness = 2 }),
					scope:New("Frame")({
						Name = "Rib",
						AnchorPoint = Vector2.new(0.5, 0.5),
						Position = UDim2.fromScale(0.5, 0.5),
						Size = UDim2.fromScale(0.42, 1),
						BackgroundTransparency = 1,
						ZIndex = zIndex + 2,
						[scope.Children] = {
							round(scope), -- inferred equivalent call
							scope:New("UIStroke")({ Color = color2, Thickness = 2, Transparency = 0.25 }),
						},
					}),
					if guiObject.Text then scope:New("TextLabel")({
						Name = "Label",
						Size = UDim2.fromScale(1, 1),
						BackgroundTransparency = 1,
						Text = guiObject.Text,
						Font = Enum.Font.GothamBlack,
						TextScaled = true,
						TextColor3 = Color3.new(1, 1, 1),
						ZIndex = zIndex + 3,
						[scope.Children] = {
							scope:New("UIStroke")({ Color = Color3.new(0, 0, 0), Thickness = 2 }),
							scope:New("UIPadding")({
								PaddingTop = UDim.new(0.22, 0),
								PaddingBottom = UDim.new(0.18, 0),
							}),
						},
					}) else nil,
				},
			}),
		},
	})
end

function Art.Charm(scope, guiObject)
	local zIndex = guiObject.ZIndex or 3
	if guiObject.Image then
		return scope:New("ImageLabel")({
			Name = guiObject.Name or "Charm",
			LayoutOrder = guiObject.LayoutOrder or 0,
			AnchorPoint = guiObject.AnchorPoint or Vector2.zero,
			Position = guiObject.Position or UDim2.fromScale(0, 0),
			Size = guiObject.Size,
			BackgroundTransparency = 1,
			Image = guiObject.Image,
			ScaleType = Enum.ScaleType.Fit,
			ZIndex = zIndex,
			[scope.Children] = { scope:New("UIAspectRatioConstraint")({ AspectRatio = 1 }) },
		})
	end
	return scope:New("Frame")({
		Name = guiObject.Name or "Charm",
		LayoutOrder = guiObject.LayoutOrder or 0,
		AnchorPoint = guiObject.AnchorPoint or Vector2.zero,
		Position = guiObject.Position or UDim2.fromScale(0, 0),
		Size = guiObject.Size,
		BackgroundTransparency = 1,
		ZIndex = zIndex,
		[scope.Children] = {
			scope:New("UIAspectRatioConstraint")({ AspectRatio = 1 }),
			scope:New("Frame")({
				Name = "Ring",
				AnchorPoint = Vector2.new(0.5, 0),
				Position = UDim2.fromScale(0.5, 0.02),
				Size = UDim2.fromScale(0.36, 0.36),
				BackgroundTransparency = 1,
				ZIndex = zIndex,
				[scope.Children] = {
					round(scope), -- inferred equivalent call
					scope:New("UIStroke")({ Color = Color3.fromRGB(227, 194, 255), Thickness = 2 }),
				},
			}),
			Art.Pumpkin(scope, {
				Name = "Pumpkin",
				AnchorPoint = Vector2.new(0.5, 1),
				Position = UDim2.fromScale(0.5, 1),
				Size = UDim2.fromScale(0.86, 0.69),
				ZIndex = zIndex + 1,
			}),
		},
	})
end

function Art.ZGlyph(scope, guiObject)
	return scope:New("TextLabel")({
		Name = guiObject.Name or "ZGlyph",
		LayoutOrder = guiObject.LayoutOrder or 0,
		AnchorPoint = guiObject.AnchorPoint or Vector2.zero,
		Position = guiObject.Position or UDim2.fromScale(0, 0),
		Size = guiObject.Size or UDim2.fromOffset(0, guiObject.TextSize or 14),
		AutomaticSize = if guiObject.Size then Enum.AutomaticSize.None else Enum.AutomaticSize.X,
		BackgroundTransparency = 1,
		Text = "Z$",
		Font = Enum.Font.GothamBlack,
		TextColor3 = Color3.fromRGB(150, 255, 134),
		TextSize = guiObject.TextSize or 14,
		ZIndex = guiObject.ZIndex or 3,
		[scope.Children] = { scope:New("UIStroke")({ Color = Color3.fromRGB(113, 194, 118), Thickness = 1 }) },
	})
end

function Art.Check(scope, props)
	local zIndex = props.ZIndex or 3
	local v = if props.Plain then 0.9 else 0.64
	return scope:New("Frame")({
		Name = props.Name or "Check",
		LayoutOrder = props.LayoutOrder or 0,
		AnchorPoint = props.AnchorPoint or Vector2.zero,
		Position = props.Position or UDim2.fromScale(0, 0),
		Size = props.Size,
		Visible = props.Visible == nil or props.Visible,
		BackgroundColor3 = if props.Plain then Color3.new(1, 1, 1) else Color3.fromRGB(102, 216, 111),
		BackgroundTransparency = if props.Plain then 1 else 0,
		ZIndex = zIndex,
		[scope.Children] = {
			round(scope), -- inferred equivalent call
			scope:New("ImageLabel")({
				Name = "Glyph",
				Image = "rbxassetid://12690727184",
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromScale(v, v),
				ScaleType = Enum.ScaleType.Fit,
				BackgroundTransparency = 1,
				ImageColor3 = if props.Plain then Color3.fromRGB(152, 255, 161) else Color3.fromRGB(11, 42, 18),
				ZIndex = zIndex,
			}),
			props.Ring,
		},
	})
end

function Art.Lock(scope, guiObject)
	local zIndex = guiObject.ZIndex or 3
	local color = guiObject.Color or Color3.fromRGB(201, 195, 216)
	return scope:New("Frame")({
		Name = guiObject.Name or "Lock",
		LayoutOrder = guiObject.LayoutOrder or 0,
		Size = guiObject.Size,
		Visible = guiObject.Visible == nil or guiObject.Visible,
		BackgroundTransparency = 1,
		ZIndex = zIndex,
		[scope.Children] = {
			scope:New("UIAspectRatioConstraint")({ AspectRatio = 1 }),
			scope:New("Frame")({
				Name = "Shackle",
				AnchorPoint = Vector2.new(0.5, 0),
				Position = UDim2.fromScale(0.5, 0.06),
				Size = UDim2.fromScale(0.5, 0.56),
				BackgroundTransparency = 1,
				ZIndex = zIndex,
				[scope.Children] = {
					scope:New("UICorner")({ CornerRadius = UDim.new(0.5, 0) }),
					scope:New("UIStroke")({ Color = color, Thickness = 3 }),
				},
			}),
			scope:New("Frame")({
				Name = "Body",
				AnchorPoint = Vector2.new(0.5, 1),
				Position = UDim2.fromScale(0.5, 0.96),
				Size = UDim2.fromScale(0.74, 0.5),
				BackgroundColor3 = color,
				BorderSizePixel = 0,
				ZIndex = zIndex + 1,
				[scope.Children] = { scope:New("UICorner")({ CornerRadius = UDim.new(0.18, 0) }) },
			}),
		},
	})
end

function Art.Candy(scope, guiObject)
	local zIndex = guiObject.ZIndex or 3
	if Art.CANDY_ICON then
		return scope:New("ImageLabel")({
			Name = "CandyIcon",
			LayoutOrder = guiObject.LayoutOrder or 0,
			AnchorPoint = guiObject.AnchorPoint or Vector2.zero,
			Position = guiObject.Position or UDim2.fromScale(0, 0),
			Size = guiObject.Size or UDim2.fromOffset(20, 20),
			BackgroundTransparency = 1,
			Image = Art.CANDY_ICON,
			ScaleType = Enum.ScaleType.Fit,
			ZIndex = zIndex,
		})
	end
	return scope:New("Frame")({
		Name = "CandyIcon",
		LayoutOrder = guiObject.LayoutOrder or 0,
		AnchorPoint = guiObject.AnchorPoint or Vector2.zero,
		Position = guiObject.Position or UDim2.fromScale(0, 0),
		Size = guiObject.Size or UDim2.fromOffset(20, 20),
		BackgroundTransparency = 1,
		ZIndex = zIndex,
		[scope.Children] = {
			scope:New("Frame")({
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromScale(0.62, 0.62),
				BackgroundColor3 = color,
				BorderSizePixel = 0,
				ZIndex = zIndex + 1,
				[scope.Children] = {
					round(scope), -- inferred equivalent call
					scope:New("UIStroke")({ Color = Color3.new(1, 1, 1), Thickness = 1.5 }),
				},
			}),
			scope:New("Frame")({
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromScale(1, 0.3),
				BackgroundColor3 = Color3.fromRGB(183, 95, 255),
				BorderSizePixel = 0,
				ZIndex = zIndex,
				[scope.Children] = { scope:New("UICorner")({ CornerRadius = UDim.new(0.5, 0) }) },
			}),
		},
	})
end

return Art