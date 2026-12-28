local common = game:GetService("ReplicatedStorage").common
local CharmPreview = {}

function CharmPreview.Model(childName)
	local attachmentFolder = require(common.WepConfig):GetAttachmentFolder(childName)
	return attachmentFolder and attachmentFolder:FindFirstChild(childName)
end

function CharmPreview.Paint(parent, childName)
	task.defer(function()
		local instance = CharmPreview.Model(childName)
		if not parent.Parent or not instance then
			return
		end
		local clone = instance:Clone()
		clone.Parent = parent
		local camera = Instance.new("Camera")
		camera.FieldOfView = 35
		camera.Parent = parent
		parent.CurrentCamera = camera

		local extentsSize = clone:GetExtentsSize()
		local degrees = if extentsSize.Z > extentsSize.X * 1.5 then 108 else 18
		local viewportModel = require(script.Parent.ViewportModel).new(parent, camera)
		viewportModel:SetModel(clone)
		local function fit() -- 1 equivalent call inferred from this helper
			viewportModel:Calibrate()
			camera.CFrame = viewportModel:GetMinimumFitCFrame(CFrame.Angles(0, math.rad(degrees), 0), 0.88)
		end
		fit() -- inferred equivalent call
		parent:GetPropertyChangedSignal("AbsoluteSize"):Connect(fit)
	end)
end

return CharmPreview