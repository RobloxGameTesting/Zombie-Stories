local vector2 = Vector2.new(0.5, 0.5)

local HolographicEffect = {}

function HolographicEffect.UpdateReticle(instance, gui, cframe: CFrame)
	local cframe2 = instance.CFrame
	local position = cframe.Position
	local position2 = (cframe2 + cframe2.LookVector * 10000).Position
	local lookVector = cframe2.LookVector
	local ratio = lookVector:Dot(instance.Position - position) / lookVector:Dot(position2 - position)
	local localCFrame = cframe2:toObjectSpace(CFrame.new(position + ratio * (position2 - position)))
	local vector2_2 = Vector2.new(localCFrame.X / instance.Size.X + 0.5, 0.5 - localCFrame.Y / instance.Size.Y)
	if gui.LenseIsCircular then
		gui.Reticle.Visible = (vector2_2 - vector2).Magnitude < 0.5
	end
	gui.Reticle.Position = UDim2.new(vector2_2.X, 0, vector2_2.Y, 0)
end

function HolographicEffect.UpdateShadow(instance, gui, cframe: CFrame)
	local cframe2 = instance.CFrame * CFrame.new(-instance.Size.X * 0.5, 0, 0)
	local cframe3 = instance.CFrame * CFrame.new(instance.Size.X * 0.5, 0, 0)

	local position, cframePosition = cframe.Position, cframe3.Position
	local rightVector = instance.CFrame.RightVector
	local ratio = rightVector:Dot(cframe2.Position - position) / rightVector:Dot(cframePosition - position)
	local localCFrame = cframe2:toObjectSpace(CFrame.new(position + ratio * (cframePosition - position)))
	local vector = Vector2.new(-localCFrame.Z / instance.Size.Z + 0.5, 0.5 + localCFrame.Y / instance.Size.Y) * 1000
	local halfX = gui.ShadowRing.ImageRectSize.X * 0.5
	gui.ShadowRing.ImageRectOffset = Vector2.new(
		math.clamp(vector.X - halfX, -999, 999),
		math.clamp(vector.Y - halfX, -999, 999)
	)
end

return HolographicEffect