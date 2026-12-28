local loaded = require(game:GetService("ServerScriptService"):FindFirstChild("LoaderUtils", true).Parent).load(script)

local RunService = game:GetService("RunService")

local Blend = loaded("Blend")
local Maid = loaded("Maid")

return function(parent)
	local maid = Maid.new()

	local boolValue = Instance.new("BoolValue")
	boolValue.Value = false

	local spring = Blend.Spring(Blend.Computed(boolValue, function(use)
		return if use then 1 else 0
	end), 35)

	local backgroundTransparency = Blend.Computed(spring, function(use)
		return 1 - use
	end)

	maid:GiveTask(Blend.New("Frame")({
		Size = UDim2.new(0.5, 0, 0.5, 0),
		BackgroundColor3 = Color3.new(0.9, 0.9, 0.9),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, 0),
		BackgroundTransparency = backgroundTransparency,
		Parent = parent,
		[Blend.Children] = {
			Blend.New("UIScale")({
				Scale = Blend.Computed(spring, function(use)
					return 0.8 + 0.2 * use
				end),
			}),
			Blend.New("UICorner")({ CornerRadius = UDim.new(0.05, 0) }),
		},
	}):Subscribe())

	maid:GiveTask(RunService.RenderStepped:Connect(function()
		boolValue.Value = os.clock() / 5 % 1 < 0.5
	end))

	return function()
		maid:DoCleaning()
	end
end