local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Fusion = require(game:GetService("ReplicatedStorage").Packages.Fusion)
local UIKit = require(game:GetService("ReplicatedStorage").common.ZS_Framework.UI.UIKit)
local Parts = require(script.Parent.Parent.HalloweenEvent.Parts)
local PathView = require(script.Parent.PathView)
local Colors = require(script.Parent.Theme).Colors

return function(scope, data, p, list)
	local dims, path = data.Dims, data.Path
	local x, pageH = dims.PathW - 56, dims.PageH
	local scale = pageH / p.Height
	local v = 1
	local v2 = 1
	local vector2 = Vector2.zero
	local v3 = Vector2.new(x, pageH) / 2
	local v4 = v3
	local uiScale = scope:New("UIScale")({ Scale = scale })
	table.insert(list, uiScale)
	local frame = scope:New("Frame")({
		Name = "Map",
		Size = UDim2.fromOffset(p.Width, p.Height),
		BackgroundTransparency = 1,
		[scope.Children] = list,
	})
	local frame2 = scope:New("Frame")({
		Name = "Branches",
		Size = UDim2.fromOffset(x, pageH),
		ClipsDescendants = true,
		Active = true,
		BackgroundTransparency = 1,
		ZIndex = 2,
		[scope.Children] = { frame },
	})
	local text = scope:Value("100%")
	local function draw(p2, p3, p4)
		local transformed, y = PathView.Transform(p, x, pageH, v, p2, vector2, p3, p4)
		v = p2
		vector2 = Vector2.new(transformed, y)
		uiScale.Scale = scale * v
		frame.Position = UDim2.fromOffset(-transformed, -y)
		text:set(math.round(v * 100) .. "%")
	end
	local function step(dt, p) -- 2 equivalent calls inferred from this helper
		v2 = math.clamp(v2 * 1.4 ^ dt, 1, 3)
		v4 = p
	end
	function path.Scroll()
		if not frame2.Parent then
			return
		end
		local scrollTarget = PathView.ScrollTarget(data.Config.RewardPath, Fusion.peek(path.Focus), function(p)
			return path.Status(Fusion.peek, p)
		end)
		local product = scale * v
		local x2, y = PathView.Scroll(p, scrollTarget, dims, x / product, pageH / product)
		vector2 = Vector2.new(x2, y) * product
		v2 = v
		draw(v, v3, v3)
	end
	task.defer(path.Scroll)
	scope:Observer(data.Loaded):onChange(path.Scroll)
	table.insert(
		scope,
		RunService.PreRender:Connect(function(dt)
			if v2 == v then
				return
			end
			local sum = v2 + (v - v2) * math.exp(-20 * dt)
			draw(if math.abs(sum - v2) < 0.001 then v2 else sum, v4, v4)
		end)
	)

	local function overMap(input): boolean
		if not frame2.Parent or Fusion.peek(data.Tab) ~= "Path" then
			return false
		end
		local playerGui = frame2:FindFirstAncestorOfClass("PlayerGui")
		if playerGui then
			local position = input.Position
			for _, instance in playerGui:GetGuiObjectsAtPosition(position.X, position.Y) do
				if instance.Active then
					return instance == frame2 or instance:IsDescendantOf(frame2)
				end
			end
		end
		return false
	end
	local function point(p) -- 10 equivalent calls inferred from this helper
		local position = p.Position
		return (Vector2.new(position.X, position.Y) - frame2.AbsolutePosition)
			* pageH
			/ math.max(1, frame2.AbsoluteSize.Y)
	end
	local v5, currentInput, point2, v6, distance
	local flag = false

	function path.SuppressTap()
		return flag
	end
	table.insert(
		scope,
		UserInputService.InputBegan:Connect(function(input)
			local userInputType = input.UserInputType
			if userInputType ~= Enum.UserInputType.MouseButton1 and userInputType ~= Enum.UserInputType.Touch then
				return
			end
			if not overMap(input) then
				return
			end
			if not v5 then
				v5 = input
				point2 = point(input) -- inferred equivalent call
				v6 = point2
				flag = false
			elseif
				not currentInput
				and userInputType == Enum.UserInputType.Touch
				and v5.UserInputType == userInputType
				and v5 ~= input
			then
				currentInput = input
				flag = true
				v6 = (point(v5) + point(currentInput)) / 2 -- inferred equivalent call
				distance = (point(v5) - point(currentInput)).Magnitude -- inferred equivalent call
			end
		end)
	)

	table.insert(
		scope,
		UserInputService.InputChanged:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseWheel and overMap(input) then
				step(input.Position.Z, point(input)) -- inferred equivalent call
				return
			end
			if not v5 then
				return
			end
			if v5.UserInputType == Enum.UserInputType.MouseButton1 then
				if input.UserInputType ~= Enum.UserInputType.MouseMovement then
					return
				end
			elseif input ~= v5 and input ~= currentInput then
				return
			end
			local v7 = point(input) -- inferred equivalent call
			local v8 = v
			if currentInput then
				local point3 = point(v5) -- inferred equivalent call
				local point4 = point(currentInput) -- inferred equivalent call
				v7 = (point3 + point4) / 2
				local distance2 = (point3 - point4).Magnitude
				if distance > 1 then
					v8 = math.clamp(v * distance2 / distance, 1, 3)
				end
				distance = distance2
			elseif not flag and (v7 - point2).Magnitude < 5 then
				return
			end
			flag = true
			v2 = v8
			draw(v8, v6, v7)
			v6 = v7
		end)
	)

	local function release(input)
		if input == v5 then
			v5 = currentInput
		elseif input ~= currentInput then
			return
		end
		currentInput = nil
		if v5 then
			v6 = point(v5) -- inferred equivalent call
		end
	end
	table.insert(scope, UserInputService.InputEnded:Connect(release))
	table.insert(
		scope,
		UserInputService.WindowFocusReleased:Connect(function()
			v5, currentInput = nil, nil
		end)
	)

	local function button(name, text, yOffset, p)
		return UIKit.Card({
			scope = scope,
			Name = name,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(0.5, 0, 0.5, yOffset),
			Size = UDim2.fromOffset(44, 44),
			StrokeColor3 = Colors.Ice,
			StrokeThickness = 1,
			HoverScale = 1.05,
			OnClick = function()
				step(p, v3) -- inferred equivalent call
			end,
			Children = {
				Parts.Text(scope, {
					Text = text,
					Size = UDim2.fromScale(1, 1),
					MaxTextSize = 30,
					TextXAlignment = Enum.TextXAlignment.Center,
					TextColor3 = Colors.Snow,
				}),
			},
		})
	end
	local frame3 = scope:New("Frame")({
		Name = "ZoomControls",
		Position = UDim2.fromOffset(x, 0),
		Size = UDim2.fromOffset(56, pageH),
		BackgroundColor3 = Colors.Night,
		BorderSizePixel = 0,
		ZIndex = 5,
		[scope.Children] = {
			button("ZoomIn", "+", -41, 1),
			button("ZoomOut", "−", 41, -1),
			Parts.Text(scope, {
				Name = "Percent",
				Text = text,
				Position = UDim2.new(0, 0, 0.5, -14),
				Size = UDim2.fromOffset(56, 28),
				MaxTextSize = 13,
				TextXAlignment = Enum.TextXAlignment.Center,
				TextColor3 = Colors.Ice,
			}),
		},
	})
	return frame2, frame3
end