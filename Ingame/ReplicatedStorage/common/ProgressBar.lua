local ProgressBar = {}

function ProgressBar.InitBar(data)
	local renderSteppedConnection
	renderSteppedConnection = game:GetService("RunService").RenderStepped:Connect(function()
		if data.Parent then
			if data.Percentage.Value > 100 then
				data.Percentage.Value = 0
			end

			local value = math.clamp(data.Percentage.Value * 3.6, 0, 360)
			local imageLabel = data.Frame1.ImageLabel
			local frame2ImageLabel = data.Frame2.ImageLabel
			imageLabel.UIGradient.Rotation = data.FlipProgress.Value == false and math.clamp(value, 180, 360)
				or 180 - math.clamp(value, 0, 180)
			frame2ImageLabel.UIGradient.Rotation = data.FlipProgress.Value == false and math.clamp(value, 0, 180)
				or 180 - math.clamp(value, 180, 360)
			imageLabel.ImageColor3 = data.ImageColor.Value
			frame2ImageLabel.ImageColor3 = data.ImageColor.Value
			imageLabel.ImageTransparency = data.ImageTrans.Value
			frame2ImageLabel.ImageTransparency = data.ImageTrans.Value
			imageLabel.Image = "rbxassetid://" .. data.ImageId.Value
			frame2ImageLabel.Image = "rbxassetid://" .. data.ImageId.Value
			if data.MissingPartType.Value == "Color" then
				imageLabel.UIGradient.Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, data.ColorOfPercentPart.Value),
					ColorSequenceKeypoint.new(0.5, data.ColorOfPercentPart.Value),
					ColorSequenceKeypoint.new(0.501, data.ColorOfMissingPart.Value),
					ColorSequenceKeypoint.new(1, data.ColorOfMissingPart.Value),
				})
				frame2ImageLabel.UIGradient.Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, data.ColorOfPercentPart.Value),
					ColorSequenceKeypoint.new(0.5, data.ColorOfPercentPart.Value),
					ColorSequenceKeypoint.new(0.501, data.ColorOfMissingPart.Value),
					ColorSequenceKeypoint.new(1, data.ColorOfMissingPart.Value),
				})
				imageLabel.UIGradient.Transparency = NumberSequence.new(0)
				frame2ImageLabel.UIGradient.Transparency = NumberSequence.new(0)
			elseif data.MissingPartType.Value == "Trans" then
				imageLabel.UIGradient.Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, data.TransOfPercentPart.Value),
					NumberSequenceKeypoint.new(0.5, data.TransOfPercentPart.Value),
					NumberSequenceKeypoint.new(0.501, data.TransOfMissingPart.Value),
					NumberSequenceKeypoint.new(1, data.TransOfMissingPart.Value),
				})
				frame2ImageLabel.UIGradient.Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, data.TransOfPercentPart.Value),
					NumberSequenceKeypoint.new(0.5, data.TransOfPercentPart.Value),
					NumberSequenceKeypoint.new(0.501, data.TransOfMissingPart.Value),
					NumberSequenceKeypoint.new(1, data.TransOfMissingPart.Value),
				})
				imageLabel.UIGradient.Color = ColorSequence.new(Color3.new(1, 1, 1))
				frame2ImageLabel.UIGradient.Color = ColorSequence.new(Color3.new(1, 1, 1))
			elseif data.MissingPartType.Value == "TransAndColor" then
				imageLabel.UIGradient.Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, data.TransOfPercentPart.Value),
					NumberSequenceKeypoint.new(0.5, data.TransOfPercentPart.Value),
					NumberSequenceKeypoint.new(0.501, data.TransOfMissingPart.Value),
					NumberSequenceKeypoint.new(1, data.TransOfMissingPart.Value),
				})
				frame2ImageLabel.UIGradient.Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, data.TransOfPercentPart.Value),
					NumberSequenceKeypoint.new(0.5, data.TransOfPercentPart.Value),
					NumberSequenceKeypoint.new(0.501, data.TransOfMissingPart.Value),
					NumberSequenceKeypoint.new(1, data.TransOfMissingPart.Value),
				})
				if value > 180 then
					imageLabel.UIGradient.Color = ColorSequence.new({
						ColorSequenceKeypoint.new(0, data.ColorOfPercentPart.Value),
						ColorSequenceKeypoint.new(0.5, data.ColorOfPercentPart.Value),
						ColorSequenceKeypoint.new(0.501, data.ColorOfMissingPart.Value),
						ColorSequenceKeypoint.new(1, data.ColorOfMissingPart.Value),
					})
				else
					imageLabel.UIGradient.Color = ColorSequence.new({
						ColorSequenceKeypoint.new(0, data.ColorOfMissingPart.Value),
						ColorSequenceKeypoint.new(0.5, data.ColorOfMissingPart.Value),
						ColorSequenceKeypoint.new(0.501, data.ColorOfMissingPart.Value),
						ColorSequenceKeypoint.new(1, data.ColorOfMissingPart.Value),
					})
				end
				frame2ImageLabel.UIGradient.Color = ColorSequence.new({
					ColorSequenceKeypoint.new(0, data.ColorOfPercentPart.Value),
					ColorSequenceKeypoint.new(0.5, data.ColorOfPercentPart.Value),
					ColorSequenceKeypoint.new(0.501, data.ColorOfMissingPart.Value),
					ColorSequenceKeypoint.new(1, data.ColorOfMissingPart.Value),
				})
			else
				data.MissingPartType.Value = "Trans"
				error("Unknown Type. Only 3 available: “Trans”, “Color” and “TransAndColor”, changing to “Trans”.")
			end
		else
			renderSteppedConnection:Disconnect()
		end
	end)
end

return ProgressBar