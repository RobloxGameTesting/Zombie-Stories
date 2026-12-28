local ZSLib = {}

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Fusion = require(ReplicatedStorage.Packages.Fusion)
local Children = Fusion.Children

local Toggle = require(script.Components.Toggle)
local NumberSlider = require(script.Components.NumberSlider)
local Header = require(script.Components.Header)
local Dropdown = require(script.Components.Dropdown)
local Button = require(script.Components.Button)
local Bind = require(script.Components.Bind)
local BindsHeader = require(script.Components.BindsHeader)

local font = Font.new(
	"rbxasset://fonts/families/SourceSansPro.json",
	Enum.FontWeight.Bold,
	Enum.FontStyle.Normal
)

function ZSLib:Init(parent, _)
	local scope = Fusion.scoped(Fusion)

	local sound = scope:New("Sound")({
		Name = "button",
		SoundId = "rbxassetid://129190194679291",
		Parent = parent,
	})

	local frame = parent:WaitForChild("Tabs"):WaitForChild("Frame")
	local container = parent:WaitForChild("Container")

	local guiObject
	local textButtons = {}
	local class = {}
	local scrollingFrames = {}

	function class:SetContainer(container)
		for _, scrollingFrame in pairs(scrollingFrames) do
			scrollingFrame.Visible = false
		end
		container.ContainerUI.Visible = true
		if guiObject then
			guiObject.Visible = false
		end
		for _, textButton in textButtons do
			textButton.Frame.BackgroundColor3 = Color3.new()
			textButton.Frame.UIStroke.Color = Color3.fromRGB(144, 144, 144)
		end
		container.TabButton.Frame.BackgroundColor3 = Color3.fromRGB(86, 62, 28)
		container.TabButton.Frame.UIStroke.Color = Color3.fromRGB(255, 184, 84)
		if guiObject then
			guiObject.Visible = false
		end
	end

	function class:Tab(className)
		local textButton = scope:New("TextButton")({
			Name = "Button",
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 0.3),
			SizeConstraint = Enum.SizeConstraint.RelativeXX,

			[Children] = {
				scope:New("Frame")({
					Name = "Frame",
					AnchorPoint = Vector2.new(0.5, 0.5),
					BackgroundColor3 = Color3.new(),
					BackgroundTransparency = 0.8,
					Position = UDim2.fromScale(0.5, 0.5),
					Size = UDim2.new(0.95, -8, 0.85, -8),

					[Children] = {
						scope:New("UICorner")({ CornerRadius = UDim.new(0.2, 0) }),
						scope:New("UIStroke")({
							Color = Color3.fromRGB(144, 144, 144),
							Thickness = 4,
						}),
						scope:New("TextLabel")({
							Name = "Label",
							AnchorPoint = Vector2.new(0.5, 0.5),
							BackgroundTransparency = 1,
							FontFace = font,
							Position = UDim2.fromScale(0.5, 0.5),
							Size = UDim2.fromScale(0.9, 0.85),
							Text = className,
							TextColor3 = Color3.new(1, 1, 1),
							TextScaled = true,
						}),
					},
				}),
			},
		})

		table.insert(textButtons, textButton)

		local container2 = {}
		container2.UIElements = {}

		local scrollingFrame = scope:New("ScrollingFrame")({
			Name = className,
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			BottomImage = "",
			CanvasSize = UDim2.fromOffset(0, 346),
			Position = UDim2.fromScale(0.5, 0.5),
			ScrollBarImageColor3 = Color3.fromRGB(16, 16, 16),
			ScrollBarThickness = 3,
			ScrollingDirection = Enum.ScrollingDirection.Y,
			Selectable = false,
			Size = UDim2.new(1, -5, 1, -5),
			TopImage = "",
			Visible = false,

			[Children] = {
				scope:New("UIListLayout")({
					Name = "UIListLayout",
					SortOrder = Enum.SortOrder.LayoutOrder,
				}),
			},
		})

		local uiListLayout = scrollingFrame:FindFirstChild("UIListLayout")
		uiListLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
			scrollingFrame.CanvasSize = UDim2.fromOffset(0, uiListLayout.AbsoluteContentSize.Y)
		end)

		scrollingFrame.Parent = container
		table.insert(scrollingFrames, scrollingFrame)

		textButton.MouseButton1Click:Connect(function()
			sound:Play()
			class:SetContainer(container2)
		end)

		container2.ContainerUI = scrollingFrame
		container2.TabButton = textButton
		textButton.Parent = frame

		local layoutOrder = 0
		local visible

		function container2:Header(text: string)
			layoutOrder += 1
			local header, v = Header({
				scope = scope,
				Text = text,
				LayoutOrder = layoutOrder,
				ButtonSound = sound,
			})
			header.Parent = scrollingFrame
			visible = v
			container2.UIElements[text] = header
			return header, v
		end

		function container2:Toggle(text: string, default: boolean, onChanged, description: string)
			layoutOrder += 1
			local uiElement, v = Toggle({
				scope = scope,
				Text = text,
				Default = default,
				OnChanged = onChanged,
				Description = description,
				LayoutOrder = layoutOrder,
				ButtonSound = sound,
				Visible = visible,
			})
			uiElement.Parent = scrollingFrame
			container2.UIElements[text] = uiElement

			return v
		end

		function container2:Number(
			text: string,
			default: number,
			onChanged,
			min: number,
			max: number,
			snapFactor: number
		)
			layoutOrder += 1
			local numberSlider, v = NumberSlider({
				scope = scope,
				Text = text,
				Default = default,
				OnChanged = onChanged,
				Min = min,
				Max = max,
				SnapFactor = snapFactor,
				LayoutOrder = layoutOrder,
				Visible = visible,
			})
			numberSlider.Parent = scrollingFrame
			container2.UIElements[text] = numberSlider

			return v
		end

		function container2:Button(
			text: string,
			buttonText: string,
			onClick,
			outlineColor: Color3,
			fillColor: Color3,
			textColor: Color3,
			description: string
		)
			layoutOrder += 1
			local button = Button({
				scope = scope,
				Text = text,
				ButtonText = buttonText,
				OnClick = onClick,
				OutlineColor = outlineColor,
				FillColor = fillColor,
				TextColor = textColor,
				Description = description,
				LayoutOrder = layoutOrder,
				ButtonSound = sound,
				Visible = visible,
			})
			button.Parent = scrollingFrame
			container2.UIElements[text] = button

			return button
		end

		function container2:Dropdown(text: string, options, default: string, onChanged, description: string)
			layoutOrder += 1
			local dropdown, v, v2 = Dropdown({
				scope = scope,
				Text = text,
				Options = options,
				Default = default,
				OnChanged = onChanged,
				Description = description,
				LayoutOrder = layoutOrder,
				ButtonSound = sound,
				Visible = visible,
				OnDropdownOpened = function(p)
					guiObject = p
				end,
			})

			v.Parent = container
			dropdown.Parent = scrollingFrame
			container2.UIElements[text] = dropdown

			return v2
		end

		function container2:Bind(text: string, description: string?)
			layoutOrder += 1
			local uiElement = Bind({
				scope = scope,
				Text = text,
				Description = description,
				LayoutOrder = layoutOrder,
				Visible = visible,
			})
			uiElement.Parent = scrollingFrame
			container2.UIElements[text] = uiElement

			return uiElement
		end

		function container2:BindsHeader()
			layoutOrder += 1
			local bindsHeader = BindsHeader({
				scope = scope,
				LayoutOrder = layoutOrder,
			})
			bindsHeader.Parent = scrollingFrame
			container2.UIElements.BindsHeader = bindsHeader
		end

		return container2
	end

	return class
end

return ZSLib