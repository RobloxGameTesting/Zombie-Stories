local loaded = require(game:GetService("ServerScriptService"):FindFirstChild("LoaderUtils", true).Parent).load(script)

local RunService = game:GetService("RunService")

local Blend = loaded("Blend")
local Maid = loaded("Maid")
local PlayerThumbnailUtils = loaded("PlayerThumbnailUtils")

return function(parent)
	local maid = Maid.new()

	local intValue = Instance.new("IntValue")
	intValue.Value = 4397833
	maid:GiveTask(intValue)

	local boolValue = Instance.new("BoolValue")
	boolValue.Value = false
	maid:GiveTask(boolValue)

	local image = Blend.Dynamic(intValue, function(p)
		return PlayerThumbnailUtils.promiseUserThumbnail(p)
	end)
	local text = Blend.Dynamic(intValue, function(p)
		return PlayerThumbnailUtils.promiseUserName(p)
	end)
	local spring = Blend.Spring(Blend.Computed(boolValue, function(use)
		return if use then 1 else 0
	end), 35)
	local computed = Blend.Computed(spring, function(use)
		return 1 - use
	end)

	maid:GiveTask(Blend.New("Frame")({
		Parent = parent,
		Name = "ProfileImage",
		LayoutOrder = 15,
		BackgroundTransparency = 1,
		Size = UDim2.new(0, 100, 0, 130),
		Position = UDim2.fromScale(0.5, 0.5),
		AnchorPoint = Vector2.new(0.5, 0.5),
		[Blend.Children] = {
			Blend.New("UIScale")({
				Scale = Blend.Computed(spring, function(use)
					return 0.8 + 0.2 * use
				end),
			}),

			Blend.New("TextLabel")({
				Size = UDim2.new(1, 0, 0, 30),
				Position = UDim2.new(0.5, 0, 1, 0),
				AnchorPoint = Vector2.new(0.5, 1),
				BackgroundTransparency = 1,
				TextTransparency = computed,
				TextColor3 = Color3.new(1, 1, 1),
				TextSize = 20,
				Font = Enum.Font.Gotham,
				Text = text,
			}),

			Blend.New("Frame")({
				Position = UDim2.new(0.5, 0, 0, 0),
				AnchorPoint = Vector2.new(0.5, 0),
				Size = UDim2.new(1, 0, 1, 0),
				BackgroundColor3 = Color3.new(0.2, 0.25, 0.2),
				BackgroundTransparency = computed,
				[Blend.Children] = {
					Blend.New("UIAspectRatioConstraint")({ AspectRatio = 1 }),
					Blend.New("UICorner")({ CornerRadius = UDim.new(1, 0) }),
					Blend.New("UIPadding")({
						PaddingLeft = UDim.new(0, 2),
						PaddingRight = UDim.new(0, 2),
						PaddingTop = UDim.new(0, 2),
						PaddingBottom = UDim.new(0, 2),
					}),

					Blend.New("ImageLabel")({
						Size = UDim2.new(1, 0, 1, 0),
						Image = image,
						BackgroundTransparency = computed,
						ImageTransparency = computed,
						BackgroundColor3 = Color3.new(0.1, 0.1, 0.1),

						[Blend.Children] = {
							Blend.New("UICorner")({ CornerRadius = UDim.new(1, 0) }),
						},
					}),
				},
			}),
		},
	}):Subscribe())

	maid:GiveTask(RunService.RenderStepped:Connect(function()
		boolValue.Value = os.clock() / 2 % 1 < 0.5
	end))

	local flag = true
	maid:GiveTask(function()
		flag = false
	end)
	maid:GiveTask(boolValue.Changed:Connect(function()
		if not boolValue.Value then
			task.delay(1, function()
				if flag then
					intValue.Value = Random.new():NextInteger(1, 1_000_000_000)
				end
			end)
		end
	end))

	return function()
		maid:DoCleaning()
	end
end