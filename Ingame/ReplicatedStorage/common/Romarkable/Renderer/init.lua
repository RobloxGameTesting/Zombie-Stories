local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local parentModule = require(script.Parent)
local BlockType = parentModule.BlockType

local Fusion = require(ReplicatedStorage.common:FindFirstChild("Fusion", true))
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

local theme = require("@self/theme")
theme.init(Value("Nord"))

local getImageId = require("@self/getImageId")
local getRichTextSize = require("@self/getRichTextSize")
local highlight = require("@self/highlight")

local function setTrueImage(object, _, value: string?)
	task.wait(math.random(0, 70) / 100)
	local imageId = getImageId(value or "rbxassetid://6266306999")
	if imageId then
		object:set(imageId)
	end
end

local v = {}

v.BlockToGui = {
	[BlockType.Paragraph] = function(guiObject, className, zIndex)
		return New("Frame")({
			Name = className,
			LayoutOrder = className,
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			ZIndex = zIndex,
			[Children] = {
				New("TextLabel")({
					RichText = true,
					Font = Enum.Font.SourceSans,
					TextColor3 = theme.mainText,
					BackgroundTransparency = 1,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextYAlignment = Enum.TextYAlignment.Top,
					TextWrapped = true,
					AutomaticSize = Enum.AutomaticSize.Y,
					Size = Computed(function()
						return UDim2.new(1, -theme.textSize:get(), 0, 0)
					end),
					Position = Computed(function()
						return UDim2.new(0, theme.textSize:get(), 0, 0)
					end),
					ZIndex = zIndex,
					Text = guiObject.Text,
					TextSize = theme.textSize,
				}),
			},
		})
	end,

	[BlockType.Heading] = function(p, className, zIndex)
		return New("Frame")({
			Name = className,
			LayoutOrder = className,
			BackgroundTransparency = 1,
			AutomaticSize = Enum.AutomaticSize.Y,
			Size = UDim2.fromScale(1, 0),
			ZIndex = zIndex,
			[Children] = {
				New("TextLabel")({
					RichText = true,
					Font = Enum.Font.SourceSansBold,
					TextColor3 = theme["h" .. p.Level] or theme.mainText,
					BackgroundTransparency = 1,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextYAlignment = Enum.TextYAlignment.Top,
					TextWrapped = true,
					AutomaticSize = Enum.AutomaticSize.Y,
					Size = Computed(function()
						return UDim2.new(1, -theme.textSize:get(), 0, 0)
					end),
					Position = Computed(function()
						return UDim2.new(0, theme.textSize:get(), 0, 0)
					end),
					ZIndex = zIndex,
					Text = p.Text,
					TextSize = Computed(function()
						local v = 5 - math.clamp(p.Level, 1, 5)
						return theme.headerSize:get() * (v * 0.3 + 1)
					end),
				}),
			},
		})
	end,

	[BlockType.Image] = function(data, className, zIndex)
		local image = Value("")
		local scaleType = Value(Enum.ScaleType.Stretch)
		local value = Value(10)

		task.spawn(setTrueImage, image, scaleType, data.ID)

		return New("Frame")({
			Name = className,
			LayoutOrder = className,
			BackgroundTransparency = 1,
			Size = Computed(function()
				return UDim2.new(1, 0, 0, value:get() * data.Scale * 0.6)
			end),
			ZIndex = zIndex,
			[OnChange("AbsoluteSize")] = function(p)
				value:set(p.X / data.AspectRatio)
			end,

			[Children] = {
				New("ImageLabel")({
					BackgroundTransparency = 1,
					Size = UDim2.fromScale(0.6 * data.Scale, 1),
					Position = Computed(function()
						return UDim2.new(0.5, 0, 0, 0)
					end),
					AnchorPoint = Vector2.new(0.5, 0),
					Image = image,
					ScaleType = scaleType,
					ZIndex = zIndex,
					[Children] = {
						New("UICorner")({
							Name = "UICorner",
							CornerRadius = UDim.new(0.05, 0),
						}),
					},
				}),
			},
		})
	end,

	[BlockType.Code] = function(state, className, zIndex)
		state.Code = string.gsub(state.Code, "\t", "    ")

		local computed = Computed(function()
			return getRichTextSize(
				state.Code,
				theme.textSize:get(),
				Enum.Font.Code,
				Vector2.new(9999, 9999)
			)
		end)

		local textBox
		textBox = New("TextBox")({
			TextEditable = false,
			ShowNativeInput = false,
			MultiLine = true,
			ClearTextOnFocus = false,
			Font = Enum.Font.Code,
			TextColor3 = theme.scriptBackground,
			BackgroundTransparency = 1,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Top,
			TextWrapped = false,
			TextTransparency = 0.6,
			Size = Computed(function()
				return UDim2.new(1, -theme.textSize:get(), 0, computed:get().Y + 2)
			end),
			Position = Computed(function()
				return UDim2.new(0, theme.textSize:get(), 0, 1)
			end),
			ZIndex = zIndex - 1,

			[OnEvent("Focused")] = function()
				if not UserInputService.KeyboardEnabled then
					task.wait()
					textBox:ReleaseFocus(false)
					return
				end
				task.wait(0.15)
				if textBox.SelectionStart == -1 then
					textBox:ReleaseFocus(false)
				end
			end,
			[OnChange("SelectionStart")] = function(_, _)
				if textBox.SelectionStart == -1 then
					textBox:ReleaseFocus(false)
				end
			end,

			Text = state.Code,
			TextSize = theme.textSize,
		})

		task.defer(highlight.Highlight, textBox, state.Code, state.Syntax)

		return New("ScrollingFrame")({
			Name = className,
			LayoutOrder = className,
			BackgroundColor3 = theme.scriptBackground,
			Size = Computed(function()
				return UDim2.new(1, 0, 0, computed:get().Y + theme.headerSize:get())
			end),
			CanvasSize = Computed(function()
				return UDim2.fromOffset(computed:get().X + 40, 0)
			end),
			ScrollingDirection = Enum.ScrollingDirection.X,
			ZIndex = zIndex,
			[Children] = { textBox },
		})
	end,

	[BlockType.List] = function(p, className, zIndex)
		local value = Value(theme.textSize:get() * #p.Lines)

		return New("Frame")({
			Name = className,
			LayoutOrder = className,
			BackgroundTransparency = 1,
			AutomaticSize = Enum.AutomaticSize.Y,
			Size = Computed(function()
				return UDim2.new(1, 0, 0, 0)
			end),
			ZIndex = zIndex,
			[Children] = {
				New("UIListLayout")({
					FillDirection = Enum.FillDirection.Vertical,
					SortOrder = Enum.SortOrder.LayoutOrder,
					HorizontalAlignment = Enum.HorizontalAlignment.Right,
					VerticalAlignment = Enum.VerticalAlignment.Top,
					Padding = UDim.new(0, 3),
					[OnChange("AbsoluteContentSize")] = function(p)
						value:set(p.Y)
					end,
				}),
				ForPairs(p.Lines, function(className, data)
					return className, New("TextLabel")({
						LayoutOrder = className,
						Name = className,
						RichText = true,
						Font = Enum.Font.SourceSans,
						TextColor3 = theme.mainText,
						BackgroundTransparency = 1,
						TextXAlignment = Enum.TextXAlignment.Left,
						TextYAlignment = Enum.TextYAlignment.Top,
						TextWrapped = true,
						AutomaticSize = Enum.AutomaticSize.Y,
						Size = Computed(function()
							return UDim2.new(1, -theme.textSize:get(), 0, 0)
						end),
						ZIndex = zIndex,
						Text = string.rep("  ", data.Level) .. (data.Symbol:match("%w+[%.%)]") or "•") .. " "
							.. data.Text,
						TextSize = theme.textSize,
					})
				end, function(instance)
					instance:Destroy()
				end),
			},
		})
	end,

	[BlockType.Quote] = function(p, className, zIndex)
		local value = Value(0)
		local value2 = Value(10)

		local computed = Computed(function()
			return value2:get() - theme.textSize:get()
		end)

		return New("Frame")({
			Name = className,
			LayoutOrder = className,
			BackgroundTransparency = 1,
			Size = Computed(function()
				return UDim2.new(1, 0, 0, value:get() + 2)
			end),
			ZIndex = zIndex,
			[OnChange("AbsoluteSize")] = function(p)
				value2:set(p.X)
			end,

			[Children] = {
				New("Frame")({
					Name = "Line",
					BackgroundColor3 = theme.light,
					AnchorPoint = Vector2.new(1, 0.5),
					Size = Computed(function(): UDim2
						local textSizeValue = theme.textSize:get()
						return UDim2.new(0, textSizeValue * 0.3, 1, textSizeValue * -0.1)
					end),
					Position = Computed(function()
						return UDim2.new(0, theme.textSize:get(), 0.5, 0)
					end),
					ZIndex = zIndex,
				}),
				New("Frame")({
					Name = "Container",
					BackgroundColor3 = theme.darkBackground,
					Position = Computed(function()
						return UDim2.new(0, theme.textSize:get() * 1.2, 0, 0)
					end),
					Size = Computed(function()
						return UDim2.new(1, theme.textSize:get() * -1.2, 1, 0)
					end),
					ZIndex = zIndex,
					[Children] = {
						New("UIListLayout")({
							FillDirection = Enum.FillDirection.Vertical,
							SortOrder = Enum.SortOrder.LayoutOrder,
							HorizontalAlignment = Enum.HorizontalAlignment.Left,
							VerticalAlignment = Enum.VerticalAlignment.Top,
							Padding = UDim.new(0, 3),
							[OnChange("AbsoluteContentSize")] = function(p)
								value:set(p.Y)
							end,
						}),
						v.Render(p.RawText or "", computed),
					},
				}),
			},
		})
	end,

	[BlockType.Ruler] = function(_, className, zIndex)
		return New("Frame")({
			Name = className,
			LayoutOrder = className,
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 0, 5),
			ZIndex = zIndex,
			[Children] = {
				New("Frame")({
					Name = "ruler",
					BackgroundColor3 = theme.light,
					Size = Computed(function()
						return UDim2.new(1, -theme.textSize:get(), 0, theme.textSize:get() * 0.2)
					end),
					Position = UDim2.fromScale(0.5, 0.5),
					AnchorPoint = Vector2.new(0.5, 0.5),
					ZIndex = zIndex,
				}),
			},
		})
	end,
}

function v.Render(text, p)
	local result = {}

	local i = 0
	for k, v2 in parentModule.parse(text) do
		i += 1

		local success, result2 = pcall(
			v.BlockToGui[k] or v.BlockToGui[BlockType.Paragraph],
			v2,
			i,
			p
		)

		if success then
			result[i] = result2
		else
			warn(result2)
		end
	end

	return result
end

return function(guiObject)
	local size = Value(UDim2.fromScale(1, 0))

	return New("Frame")({
		Name = guiObject.Name or "MarkdownContainer",
		Size = size,
		Position = guiObject.Position,
		BackgroundTransparency = 1,
		LayoutOrder = guiObject.LayoutOrder,
		ZIndex = guiObject.ZIndex,

		[Children] = {
			New("UIListLayout")({
				FillDirection = Enum.FillDirection.Vertical,
				SortOrder = Enum.SortOrder.LayoutOrder,
				HorizontalAlignment = Enum.HorizontalAlignment.Left,
				VerticalAlignment = Enum.VerticalAlignment.Top,
				Padding = Computed(function()
					return UDim.new(0, theme.textSize:get())
				end),
				[OnChange("AbsoluteContentSize")] = function(p)
					size:set(UDim2.new(1, 0, 0, p.Y + theme.textSize:get() * 2))
				end,
			}),

			Computed(function()
				return v.Render(guiObject.Text:get(), guiObject.ZIndex)
			end),
		},
	})
end