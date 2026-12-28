local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local ItemData = require(ReplicatedStorage.common.ItemData)
local Theme = require(ReplicatedStorage.common.ZS_Framework.UI.Theme)
local Palette = require(script.Parent.Palette)

local Parts = {}

local function corner(scope, radius)
	return scope:New("UICorner")({ CornerRadius = UDim.new(0, radius or Theme.Menu.CornerRadius) })
end
Parts.Corner = corner

function Parts.Stroke(scope, color, thickness, transparency)
	return scope:New("UIStroke")({
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		Color = color,
		Thickness = thickness or 1,
		Transparency = transparency or 0,
	})
end

function Parts.List(scope, props)
	return scope:New("UIListLayout")({
		FillDirection = props.Direction or Enum.FillDirection.Horizontal,
		HorizontalAlignment = props.HorizontalAlignment or Enum.HorizontalAlignment.Left,
		VerticalAlignment = props.VerticalAlignment or Enum.VerticalAlignment.Center,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, props.Padding or 0),
	})
end

function Parts.Text(scope, props)
	return scope:New("TextLabel")({
		Name = props.Name or "Text",
		LayoutOrder = props.LayoutOrder or 0,
		AnchorPoint = props.AnchorPoint or Vector2.zero,
		Position = props.Position or UDim2.fromScale(0, 0),
		Size = props.Size or UDim2.fromOffset(0, props.TextSize or 14),
		AutomaticSize = props.AutomaticSize or (if props.Size then Enum.AutomaticSize.None else Enum.AutomaticSize.X),
		Visible = props.Visible == nil or props.Visible,
		BackgroundTransparency = 1,
		Text = props.Text,
		RichText = props.RichText == true,
		Font = props.Font or Theme.Menu.Fonts.Button,
		TextColor3 = props.TextColor3 or Palette.HeaderText,
		TextSize = props.TextSize or 14,
		TextXAlignment = props.TextXAlignment or Enum.TextXAlignment.Left,
		TextYAlignment = props.TextYAlignment or Enum.TextYAlignment.Center,
		TextWrapped = props.TextWrapped == true,
		TextTruncate = if props.TextWrapped then Enum.TextTruncate.None else Enum.TextTruncate.AtEnd,

		TextScaled = props.MaxTextSize ~= nil,
		ZIndex = props.ZIndex or Theme.ZIndex.Content + 2,
		[scope.Children] = {
			if props.Outline
				then scope:New("UIStroke")({
					Color = props.OutlineColor or Theme.Menu.HeaderStroke,
					Thickness = props.Outline,
				})
				else nil,

			if props.MaxTextSize
				then scope:New("UITextSizeConstraint")({
					MaxTextSize = props.MaxTextSize,
					MinTextSize = props.MinTextSize or 6,
				})
				else nil,

			props.Children,
		},
	})
end

function Parts.Chip(scope, props)
	local height = props.Height or 26
	return scope:New("TextLabel")({
		Name = props.Name or "Chip",
		LayoutOrder = props.LayoutOrder or 0,
		AnchorPoint = props.AnchorPoint or Vector2.zero,
		Position = props.Position or UDim2.fromScale(0, 0),
		Size = UDim2.fromOffset(0, height),
		AutomaticSize = Enum.AutomaticSize.X,
		Visible = props.Visible == nil or props.Visible,
		BackgroundColor3 = props.BackgroundColor3 or Palette.PanelInset,
		Text = props.Text,
		Font = props.Font or Theme.Menu.Fonts.Button,
		TextColor3 = props.TextColor3 or Palette.HeaderText,
		TextSize = props.TextSize or 13,
		ZIndex = props.ZIndex or Theme.ZIndex.Content + 3,
		[scope.Children] = {
			corner(scope, if props.Pill then height else 6),
			scope:New("UIPadding")({
				PaddingLeft = UDim.new(0, props.PadX or 10),
				PaddingRight = UDim.new(0, props.PadX or 10),
			}),
			if props.StrokeColor3
				then Parts.Stroke(scope, props.StrokeColor3, props.StrokeThickness or 1, props.StrokeTransparency)
				else nil,

			props.Children,
		},
	})
end

function Parts.ItemPreview(p, p2, instance)
	if not p or not p.setupItemPreview or not p2 then
		return
	end
	local function paint()
		if instance.Parent then
			pcall(p.setupItemPreview, tostring(p2), instance)
		end
	end
	if instance.Parent then
		task.defer(paint)
		return
	end
	local parentChangedConnection
	parentChangedConnection = instance:GetPropertyChangedSignal("Parent"):Connect(function()
		if instance.Parent then
			parentChangedConnection:Disconnect()
			task.defer(paint)
		end
	end)
end

function Parts.HoverTooltip(list, data, key)
	if not ItemData.List[key] then
		return nil
	end
	local itemInfo
	local function closeTooltip()
		if itemInfo and data.UI.closeItemInfo then
			data.UI.closeItemInfo(itemInfo)
		end
		if itemInfo and data.Debug then
			data.Debug.TooltipItemId = nil
			data.Debug.Log("Tooltip", { ItemId = key, Shown = false })
		end
		itemInfo = nil
	end
	table.insert(list, closeTooltip)

	if data.TooltipClosers then
		data.TooltipClosers[closeTooltip] = true
		table.insert(list, function()
			data.TooltipClosers[closeTooltip] = nil
		end)
	end
	return function(a, b)
		closeTooltip()

		if not b and UserInputService:GetLastInputType() == Enum.UserInputType.Touch then
			return
		end
		if a and data.UI.setupItemInfo and data.UI.openItemInfo then
			data.UI.setupItemInfo(key)
			itemInfo = data.UI.openItemInfo()
			if data.Debug then
				data.Debug.TooltipItemId = key
				data.Debug.Log("Tooltip", { ItemId = key, Shown = true })
			end
		end
	end
end

function Parts.HoverArea(scope, callback, zIndex)
	if not callback then
		return nil
	end
	return scope:New("Frame")({
		Name = "TooltipHover",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Active = false,
		ZIndex = zIndex,
		[scope.OnEvent("MouseEnter")] = function()
			callback(true)
		end,
		[scope.OnEvent("MouseLeave")] = function()
			callback(false)
		end,
	})
end

Parts.Centred = {
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromScale(1, 1),
}

function Parts.HoverCell(scope, props)
	return scope:New("Frame")({
		Name = props.Name,
		LayoutOrder = props.LayoutOrder or 0,
		Size = props.Size or UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		[scope.Children] = { props.Card },
	})
end

function Parts.Inset(scope, props)
	return scope:New("Frame")({
		Name = props.Name or "Inset",
		LayoutOrder = props.LayoutOrder or 0,
		AnchorPoint = props.AnchorPoint or Vector2.zero,
		Position = props.Position or UDim2.fromScale(0, 0),
		Size = props.Size,
		AutomaticSize = props.AutomaticSize or Enum.AutomaticSize.None,
		Visible = props.Visible == nil or props.Visible,
		BackgroundColor3 = props.BackgroundColor3 or Palette.PanelInset,
		BackgroundTransparency = props.BackgroundTransparency or 0,
		ZIndex = props.ZIndex or Theme.ZIndex.Content + 2,
		[scope.Children] = {
			corner(scope, props.Corner),
			if props.StrokeColor3 then Parts.Stroke(scope, props.StrokeColor3, props.StrokeThickness or 2) else nil,
			if props.Gradient
				then scope:New("UIGradient")({ Color = props.Gradient, Rotation = props.GradientRotation or 90 })
				else nil,

			props.Children,
		},
	})
end

function Parts.Bar(scope, props)
	local zIndex = props.ZIndex or Theme.ZIndex.Content + 2
	return scope:New("Frame")({
		Name = props.Name or "Bar",
		LayoutOrder = props.LayoutOrder or 0,
		AnchorPoint = props.AnchorPoint or Vector2.zero,
		Position = props.Position or UDim2.fromScale(0, 0),
		Size = props.Size,

		BackgroundColor3 = props.TrackColor3 or Palette.PanelInset,
		ClipsDescendants = true,
		ZIndex = zIndex,
		[scope.Children] = {
			corner(scope, props.Corner or 4),
			Parts.Stroke(scope, props.BorderColor3 or Palette.Border, 1),
			scope:New("Frame")({
				Name = "Fill",
				Size = scope:Computed(function(use)
					return UDim2.fromScale(math.clamp(use(props.Fraction), 0, 1), 1)
				end),
				Visible = scope:Computed(function(use)
					return use(props.Fraction) > 0
				end),
				BackgroundColor3 = props.FillColor3,
				BorderSizePixel = 0,
				ZIndex = zIndex + 1,
				[scope.Children] = { corner(scope, props.Corner or 4) },
			}),
			scope:New("Frame")({
				Name = "Label",
				Size = UDim2.fromScale(1, 1),
				BackgroundTransparency = 1,
				ZIndex = zIndex + 2,
				[scope.Children] = {
					Parts.List(scope, { HorizontalAlignment = Enum.HorizontalAlignment.Center, Padding = 6 }),
					props.Icon,
					Parts.Text(scope, {
						Name = "Text",
						LayoutOrder = 2,
						Text = props.Text,
						TextSize = props.TextSize or 13,
						TextColor3 = Color3.new(1, 1, 1),
						Outline = 1,
						ZIndex = zIndex + 3,
					}),
				},
			}),
		},
	})
end

return Parts