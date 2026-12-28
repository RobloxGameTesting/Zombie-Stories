local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Fusion = require(ReplicatedStorage.Packages.Fusion)
local Theme = require(ReplicatedStorage.common.ZS_Framework.UI.Theme)

return function(instance)
	local scope = instance.scope
	local value = scope:Value({ position = Vector2.zero, size = Vector2.zero })
	local value2 = scope:Value(instance.Parent.AbsoluteSize)
	local value3 = scope:Value(0)
	local function measure()
		value:set({
			position = instance.Target.AbsolutePosition - instance.Parent.AbsolutePosition - Vector2.new(5, 5),
			size = instance.Target.AbsoluteSize + Vector2.new(10, 10),
		})
		value2:set(instance.Parent.AbsoluteSize)
	end
	for _, instance2 in ipairs({ instance.Parent, instance.Target }) do
		for _, propertyName in ipairs({ "AbsolutePosition", "AbsoluteSize" }) do
			table.insert(scope, instance2:GetPropertyChangedSignal(propertyName):Connect(measure))
		end
	end
	measure()
	local frame = scope:New("Frame")({
		Name = "EmptyGuide",
		Parent = instance.Parent,
		Size = UDim2.fromOffset(0, 0),
		ClipsDescendants = false,
		BackgroundTransparency = 1,
		Active = false,
		Selectable = false,
		Visible = instance.Visible,
		ZIndex = Theme.ZIndex.Modal,
	})

	for _, kind in ipairs({ "Top", "Left", "Right", "Bottom" }) do
		scope:New("Frame")({
			Name = "Dim" .. kind,
			Parent = frame,
			BorderSizePixel = 0,
			BackgroundColor3 = Theme.Menu.PanelInset,
			BackgroundTransparency = if instance.Fullscreen then 1 else 0.32,
			Active = false,
			Selectable = false,
			Position = scope:Computed(function(use): UDim2
				local result = use(value)
				if kind == "Bottom" then
					return UDim2.fromOffset(0, result.position.Y + result.size.Y)
				elseif kind == "Right" then
					return UDim2.fromOffset(result.position.X + result.size.X, result.position.Y)
				elseif kind == "Left" then
					return UDim2.fromOffset(0, result.position.Y)
				end
				return UDim2.fromOffset(0, 0)
			end),
			Size = scope:Computed(function(use): UDim2
				local result = use(value)
				local vector = use(value2)
				if kind == "Top" then
					return UDim2.fromOffset(vector.X, result.position.Y)
				elseif kind == "Left" then
					return UDim2.fromOffset(result.position.X, result.size.Y)
				elseif kind == "Right" then
					return UDim2.fromOffset(vector.X - result.position.X - result.size.X, result.size.Y)
				end
				return UDim2.fromOffset(vector.X, vector.Y - result.position.Y - result.size.Y)
			end),
		})
	end
	scope:New("Frame")({
		Name = "CreateSpotlight",
		ZIndex = Theme.ZIndex.Content,

		Parent = instance.Target,
		BackgroundTransparency = 1,
		Active = false,
		Visible = instance.Visible,
		Position = UDim2.fromOffset(-5, -5),
		Size = UDim2.new(1, 10, 1, 10),
		[scope.Children] = {
			scope:New("UICorner")({ CornerRadius = UDim.new(0, Theme.Menu.CornerRadius) }),
			scope:New("UIStroke")({
				Color = Theme.Menu.Positive,
				Thickness = 2,
				Transparency = scope:Computed(function(use)
					return 0.1 + use(value3) * 0.2
				end),
			}),
		},
	})
	local computed = scope:Computed(function(use)
		local result = use(value)
		return result.position + Vector2.new(result.size.X / 2, result.size.Y + 8 - use(value3) * 4)
	end)
	local frame2 = scope:New("Frame")({
		Name = "Guidance",
		ZIndex = Theme.ZIndex.Content,
		Parent = frame,
		AnchorPoint = Vector2.new(0.5, 0),
		Position = scope:Computed(function(use): UDim2
			local vector = use(computed)
			return UDim2.fromOffset(vector.X, vector.Y + 26)
		end),
		Size = scope:Computed(function(use): UDim2
			local x = use(computed).X
			local clamped = math.max(0, math.min(x - 12, use(value2).X - x - 12))
			return UDim2.fromOffset(math.min(300, clamped * 2), 72)
		end),
		BackgroundTransparency = 1,
		Active = false,
	})
	for i, text in ipairs({ "START HERE", "Switch to CREATE to choose your story." }) do
		scope:New("TextLabel")({
			Name = i == 1 and "StartHere" or "CreateHint",
			Parent = frame2,
			Size = UDim2.new(1, 0, 0, if i == 1 then 28 else 38),
			Position = UDim2.fromOffset(0, if i == 1 then 0 else 30),
			Text = text,
			TextColor3 = if i == 1 then Theme.Menu.Positive else Theme.Menu.Text,
			Font = if i == 1 then Theme.Menu.Fonts.Title else Theme.Menu.Fonts.Button,
			TextSize = if i == 1 then 21 else 14,
			TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Center,
			TextYAlignment = Enum.TextYAlignment.Center,
			BackgroundTransparency = 1,
			Active = false,
		})
	end
	scope:New("TextLabel")({
		Name = "EmptyMessage",
		Parent = frame,
		Position = scope:Computed(function(use): UDim2
			local vector = use(value2)
			return UDim2.fromOffset(vector.X * 0.05, math.max(158, vector.Y * 0.58))
		end),
		Size = scope:Computed(function(use): UDim2
			local vector = use(value2)
			return UDim2.fromOffset(vector.X * 0.9, math.clamp(vector.Y - 165, 0, vector.Y * 0.25))
		end),
		BackgroundTransparency = 1,
		Text = "NO OPEN LOBBIES RIGHT NOW\nBE THE HOST",
		Visible = scope:Computed(function(use)
			return use(value2).Y >= 205
		end),
		TextScaled = true,
		[scope.Children] = { scope:New("UITextSizeConstraint")({ MaxTextSize = 21 }) },
		Font = Theme.Menu.Fonts.Title,
		TextColor3 = Theme.Menu.TextMuted,
		TextSize = 21,
		TextWrapped = true,
		Active = false,
		ZIndex = Theme.ZIndex.Content,
	})
	local scopeComputed = scope:Computed(function(use)
		local vector = use(computed)
		return { vector + Vector2.new(0, 18), vector, vector + Vector2.new(-5, 8), vector + Vector2.new(5, 8) }
	end)
	for i, v in ipairs({ { 1, 2 }, { 2, 3 }, { 2, 4 } }) do
		scope:New("Frame")({
			Name = "Arrow" .. i,
			ZIndex = Theme.ZIndex.Content,
			Parent = frame,
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Theme.Menu.Positive,
			BorderSizePixel = 0,
			Active = false,
			Position = scope:Computed(function(use): UDim2
				local result = use(scopeComputed)
				local midpoint = (result[v[1]] + result[v[2]]) / 2
				return UDim2.fromOffset(midpoint.X, midpoint.Y)
			end),
			Size = scope:Computed(function(use): UDim2
				local result = use(scopeComputed)
				return UDim2.fromOffset((result[v[2]] - result[v[1]]).Magnitude, 3)
			end),
			Rotation = scope:Computed(function(use): number
				local result = use(scopeComputed)
				local vector = result[v[2]] - result[v[1]]
				return math.deg(math.atan2(vector.Y, vector.X))
			end),
		})
	end

	local numberValue = scope:New("NumberValue")({
		Name = "Motion",
		Parent = frame,
		Value = 0,
		[scope.Out("Value")] = value3,
	})
	local tween = TweenService:Create(
		numberValue,
		TweenInfo.new(
			if instance.Fullscreen then 0.34 else 1.1,
			Enum.EasingStyle.Sine,
			Enum.EasingDirection.InOut,
			if instance.Fullscreen then 0 else -1,
			true
		),
		{ Value = 1 }
	)
	local function animate() -- 1 equivalent call inferred from this helper
		tween:Cancel()
		numberValue.Value = 0
		if Fusion.peek(instance.Visible) then
			tween:Play()
		end
	end
	scope:Observer(instance.Visible):onChange(animate)
	table.insert(scope, function()
		tween:Cancel()
	end)
	animate() -- inferred equivalent call
	return frame
end