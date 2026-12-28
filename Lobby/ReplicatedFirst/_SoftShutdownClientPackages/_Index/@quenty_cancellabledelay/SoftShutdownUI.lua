local loaded = require(script.Parent.loader).load(script)

local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local BasicPane = loaded("BasicPane")
local Blend = loaded("Blend")
local SpringObject = loaded("SpringObject")
local Rx = loaded("Rx")
local Math = loaded("Math")

local SoftShutdownUI = setmetatable({}, BasicPane)
SoftShutdownUI.ClassName = "SoftShutdownUI"
SoftShutdownUI.__index = SoftShutdownUI

function SoftShutdownUI.new()
	local self = setmetatable(BasicPane.new(), SoftShutdownUI)

	self._title = Instance.new("StringValue")
	self._title.Value = ""
	self._maid:GiveTask(self._title)

	self._subtitle = Instance.new("StringValue")
	self._subtitle.Value = ""
	self._maid:GiveTask(self._subtitle)

	self._percentVisible = SpringObject.new(0, 40)
	self._maid:GiveTask(self._percentVisible)

	self._maid:GiveTask(self.VisibleChanged:Connect(function(a, b)
		self._percentVisible.t = if a then 1 else 0
		if b then
			self._percentVisible.p = self._percentVisible.t
			self._percentVisible.v = 0
		end
	end))

	self._blur = Instance.new("BlurEffect")
	self._blur.Name = "SoftShutdownBlur"
	self._blur.Enabled = false
	self._blur.Size = 0
	self._blur.Parent = Workspace.CurrentCamera
	self._maid:GiveTask(self._blur)

	self._maid:GiveTask(self:_render():Subscribe(function(gui)
		self.Gui = gui
	end))

	return self
end

function SoftShutdownUI:SetTitle(value)
	self._title.Value = value
end

function SoftShutdownUI:SetSubtitle(value)
	self._subtitle.Value = value
end

function SoftShutdownUI:_render()
	local result = self._percentVisible:ObserveRenderStepped()
	local computed = Blend.Computed(result, function(use)
		return 1 - use
	end)
	local black = Color3.new(0, 0, 0)
	local color = Color3.new(0.9, 0.9, 0.9)

	self._maid:GiveTask(result:Subscribe(function(x)
		self._blur.Size = x * 30
		self._blur.Enabled = x > 0
	end))

	return Blend.New("Frame")({
		Name = "SoftShutdownUI",
		Size = UDim2.new(1, 0, 1, 0),
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Active = Blend.Computed(result, function(use)
			return use > 0
		end),
		Visible = Blend.Computed(result, function(use)
			return use > 0
		end),
		BackgroundColor3 = black,
		BackgroundTransparency = Blend.Computed(result, function(use)
			return Math.map(use, 0, 1, 1, 0.4)
		end),

		[Blend.Children] = {
			Blend.New("UIPadding")({
				PaddingLeft = UDim.new(0, 20),
				PaddingRight = UDim.new(0, 20),
				PaddingTop = UDim.new(0, 20),
				PaddingBottom = UDim.new(0, 20),
			}),

			Blend.New("Frame")({
				Name = "ContentContainer",
				Size = UDim2.new(1, 0, 1, 0),
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
				BackgroundTransparency = 1,

				[Blend.Children] = {
					Blend.New("UIScale")({
						Scale = Blend.Computed(result, function(use)
							return 0.7 + 0.3 * use
						end),
					}),

					Blend.New("Frame")({
						Name = "ImageLabelContainer",
						Size = UDim2.new(0, 80, 0, 80),
						BackgroundTransparency = 1,
						LayoutOrder = 1,

						[Blend.Children] = {
							Blend.New("ImageLabel")({
								Size = UDim2.new(1, 0, 1, 0),
								ImageTransparency = computed,
								BackgroundTransparency = 1,
								Image = "rbxassetid://6031302916",
							}),
						},
					}),

					Blend.New("Frame")({
						Name = "LabelContainer",
						Size = UDim2.new(1, 0, 0, 80),
						Position = UDim2.new(0.5, 0, 0.5, 0),
						AnchorPoint = Vector2.new(0.5, 0.5),
						BackgroundTransparency = 1,
						LayoutOrder = 2,

						[Blend.Children] = {
							Blend.New("TextLabel")({
								Name = "TitleLabel",
								BackgroundTransparency = 1,
								Position = UDim2.fromScale(0.5, 0),
								Size = UDim2.new(1, 0, 0.6, 0),
								AnchorPoint = Vector2.new(0.5, 0),
								Text = self._title,
								Font = Enum.Font.SourceSansBold,
								TextTransparency = computed,
								TextColor3 = color,
								LayoutOrder = 1,
								TextScaled = true,
							}),

							Blend.New("TextLabel")({
								Name = "SubtitleLabel",
								BackgroundTransparency = 1,
								Position = UDim2.fromScale(0.5, 1),
								Size = UDim2.new(1, 0, 0.3, 0),
								AnchorPoint = Vector2.new(0.5, 1),
								Text = self._subtitle,
								Font = Enum.Font.SourceSansLight,
								TextTransparency = computed,
								TextColor3 = color,
								LayoutOrder = 2,
								TextScaled = true,
							}),

							Blend.New("UIAspectRatioConstraint")({ AspectRatio = 5 }),
						},
					}),

					Blend.New("Frame")({
						Name = "Spacer",
						BackgroundTransparency = 1,
						Size = UDim2.new(0, 0, 0, 50),
						LayoutOrder = 3,
					}),

					Blend.New("Frame")({
						Name = "LoadingLabel",
						Position = UDim2.fromScale(0.5, 0.5),
						AnchorPoint = Vector2.new(0.5, 0.5),
						LayoutOrder = 4,
						Size = UDim2.fromScale(0.25, 0.25),
						BackgroundTransparency = 1,

						[Blend.Children] = {
							Blend.New("Frame")({
								Name = "RobloxLogo",
								Size = UDim2.new(1, 0, 1, 0),
								BackgroundColor3 = color,
								AnchorPoint = Vector2.new(0.5, 0.5),
								Position = UDim2.fromScale(0.5, 0.5),

								BackgroundTransparency = computed,
								Rotation = Rx.fromSignal(RunService.RenderStepped):Pipe({
									Rx.map(function(): number
										local angle = tick() * math.pi * 1.5
										local sin = math.sin(angle)
										local midpoint = (math.sin(angle - math.pi / 2) + 1) / 2

										if sin > 0 then
											return midpoint * 360 + 15
										end
										return 15
									end),
								}),

								[Blend.Children] = {
									Blend.New("Frame")({
										BackgroundColor3 = black,
										Size = UDim2.fromScale(0.2, 0.2),
										AnchorPoint = Vector2.new(0.5, 0.5),
										Position = UDim2.fromScale(0.5, 0.5),
										BackgroundTransparency = computed,
									}),
								},
							}),

							Blend.New("UIAspectRatioConstraint")({ AspectRatio = 1 }),

							Blend.New("UISizeConstraint")({ MaxSize = Vector2.new(math.huge, 50) }),
						},
					}),

					Blend.New("UIListLayout")({
						FillDirection = Enum.FillDirection.Vertical,
						SortOrder = Enum.SortOrder.LayoutOrder,
						HorizontalAlignment = Enum.HorizontalAlignment.Center,
						VerticalAlignment = Enum.VerticalAlignment.Center,
						Padding = UDim.new(0, 10),
					}),
				},
			}),
		},
	})
end

return SoftShutdownUI