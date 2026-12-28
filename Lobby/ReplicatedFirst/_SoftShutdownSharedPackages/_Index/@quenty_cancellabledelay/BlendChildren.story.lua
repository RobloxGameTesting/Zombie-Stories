local loaded = require(game:GetService("ServerScriptService"):FindFirstChild("LoaderUtils", true).Parent).load(script)

local RunService = game:GetService("RunService")

local Blend = loaded("Blend")
local Maid = loaded("Maid")
local ValueObject = loaded("ValueObject")
local Rx = loaded("Rx")

return function(parent)
	local maid = Maid.new()

	local state = Blend.State(0)
	local text = Blend.State("a")
	maid:GiveTask(text)

	local valueObject = ValueObject.new()
	valueObject.Value = Blend.New("UICorner")({ CornerRadius = UDim.new(0, 5) })
	maid:GiveTask(valueObject)

	task.delay(1, function()
		if valueObject.Destroy then
			valueObject.Value = Blend.New("UICorner")({ CornerRadius = UDim.new(0, 25) })
		end
	end)

	maid:GiveTask(Blend.New("TextLabel")({
		Parent = parent,
		Size = Blend.Computed(state, function(use)
			return UDim2.new(0, use * 100, 0, 50)
		end),
		BackgroundTransparency = Blend.Computed(state, function(use)
			return 1 - use
		end),
		Position = UDim2.new(0.5, 0, 0.5, 0),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Text = text,
		TextScaled = true,

		[Blend.Children] = {
			valueObject,
			Rx.NEVER,
			Rx.EMPTY,

			{
				Blend.Single(Blend.Computed(state, function(use)
					if use <= 0.5 then
						return nil
					end
					return Blend.New("Frame")({
						Size = UDim2.new(0, 100, 0, 100),
						BackgroundTransparency = 0.5,
					})
				end)),
			},

			{
				Blend.Single(Blend.Computed(state, function(use)
					local frames = {}

					for i = 0, use * 100, 10 do
						table.insert(frames, Blend.New("Frame")({
							Size = UDim2.new(0, 8, 0, 8),
							Position = UDim2.new(0, i, 0.9, 0),
							AnchorPoint = Vector2.new(0.5, 0.5),
							BorderSizePixel = 0,
							BackgroundColor3 = Color3.new(i / 100, 0.5, 0.5),

							[Blend.Children] = {
								Blend.New("UICorner")({ CornerRadius = UDim.new(0.5, 5) }),
							},
						}))
					end

					return frames
				end)),
			},
		},
	}):Subscribe())

	maid:GiveTask(RunService.RenderStepped:Connect(function()
		text.Value = tostring(os.clock())
		state.Value = (math.sin(os.clock() * math.pi * 2 / 5) + 1) / 2
	end))

	return function()
		maid:DoCleaning()
	end
end