local ReplicatedStorage = game:GetService("ReplicatedStorage")

local DragYaw = require(ReplicatedStorage.common.ZS_Framework.UI.DragYaw)

local LoadoutRigSpin = {}

local model
local pivot
local instance
local ry = 0

local function applyRotation() -- 4 equivalent calls inferred from this helper
	if model and model.Parent and pivot then
		model:PivotTo(pivot * CFrame.Angles(0, ry, 0))
	end
end

function LoadoutRigSpin.Enable(p, options)
	options = options or {}
	LoadoutRigSpin.Disable()

	if model ~= p then
		model = p
		pivot = if model and model:IsA("Model") then model:GetPivot() else nil
	end

	if options.Reset then
		ry = 0
	end

	if not pivot then
		return
	end

	instance = DragYaw.bind({
		InitialYaw = ry,
		OnChanged = function(p)
			ry = p
			applyRotation() -- inferred equivalent call
		end,
	})
	applyRotation() -- inferred equivalent call
end

function LoadoutRigSpin.Disable()
	if instance then
		instance:Destroy()
		instance = nil
	end
end

function LoadoutRigSpin.Reset()
	ry = 0
	if instance then
		instance:SetYaw(ry)
	else
		applyRotation() -- inferred equivalent call
	end
end

function LoadoutRigSpin.Refresh()
	applyRotation() -- inferred equivalent call
end

return LoadoutRigSpin