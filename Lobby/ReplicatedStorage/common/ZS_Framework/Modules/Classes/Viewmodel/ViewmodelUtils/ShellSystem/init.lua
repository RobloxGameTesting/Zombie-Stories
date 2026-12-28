local ShellSystem = {}

local list = {}

local sum = 0

local children = script.SFX:GetChildren()
local sfxShellChildren = script.SFX_Shell:GetChildren()

local TweenService = game:GetService("TweenService")

local PartCache = require("@game/ReplicatedStorage/common/PartCache")
local Settings = require("@game/ReplicatedStorage/common/Settings")
local peek = require("@game/ReplicatedStorage/Packages/Fusion").peek
local currentEjectionAttachment, worldPosition, v

local partCaches = {}

function ShellSystem:Eject(p)
	if not p.EjectionAttachment then return end
	if not peek(Settings.Graphics.BulletShells) then return end
	local ejectionAttachment = p.EjectionAttachment
	currentEjectionAttachment = ejectionAttachment

	local bulletCasing = p.Weapon.Config.BulletCasing or "rifle"

	if not partCaches[bulletCasing] then
		partCaches[bulletCasing] = PartCache.new(
			game.ReplicatedStorage.common.SharedResources.Shells[bulletCasing],
			30,
			workspace.Ignore
		)
	end

	local part = partCaches[bulletCasing]:GetPart()
	part.Name = bulletCasing
	part.Anchored = true
	part.CFrame = ejectionAttachment.WorldCFrame
	part.Size = game.ReplicatedStorage.common.SharedResources.Shells[bulletCasing].Size
		* (p.Weapon.Config.WorldScaleValue or 1)
	part.Transparency = 0
	part.Parent = workspace.Ignore

	local cframe = part.CFrame
	local initialVelocity = ejectionAttachment.WorldCFrame.RightVector.Unit * math.random(11, 17) * (1 + (v or 1))

	local v2 = {
		Shell = part,
		Attachment = ejectionAttachment,
		Lifetime = 0,
		InitialCFrame = cframe,
		InitialVelocity = initialVelocity,
		YPos = 6 - math.random(-5, 5),
		InitRotation = math.random(-360, 360),
	}

	task.delay(0.4 + math.random(100, 500) * 0.001, function()
		local attachment = Instance.new("Attachment")
		attachment.Parent = workspace.Terrain
		attachment.WorldCFrame = part.CFrame
		local clone
		if bulletCasing == "shotgun" then
			clone = sfxShellChildren[math.random(1, #sfxShellChildren)]:Clone()
		else
			clone = children[math.random(1, #children)]:Clone()
		end
		clone.PlaybackSpeed = 0.95
		clone.Parent = attachment
		clone:Play()
		if bulletCasing ~= "shotgun" then
			TweenService:Create(clone, TweenInfo.new(0.5, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 0, false), {
				Volume = 0,
			}):Play()
		end
		game.Debris:AddItem(attachment, 7)
	end)

	TweenService:Create(part, TweenInfo.new(0.5, Enum.EasingStyle.Sine, Enum.EasingDirection.Out, 0, false, 0.75), {
		Transparency = 1,
	}):Play()

	table.insert(list, v2)
end

function ShellSystem:Update(p: number)
	sum += p

	if sum < 1 / 60 then
		return
	end

	local previousSum = sum
	sum = 0

	if currentEjectionAttachment then
		if worldPosition then
			local offset = currentEjectionAttachment.WorldPosition - worldPosition
			local rightVector = currentEjectionAttachment.WorldCFrame.RightVector
			v = offset:Dot(rightVector) / previousSum * 0.05
		end
		worldPosition = currentEjectionAttachment.WorldPosition
	end

	local shells = {}
	local values = {}

	for i = #list, 1, -1 do
		local item = list[i]
		local shell = item.Shell

		if item.Lifetime >= 1.5 or not shell.Parent then
			partCaches[shell.Name]:ReturnPart(shell)
			table.remove(list, i)
		else
			item.Lifetime += previousSum

			local alpha = math.clamp(item.Lifetime / 0.15, 0, 1)
			item.YPos = math.clamp(item.YPos - previousSum * 25, -100, 15)

			local cframe = CFrame.Angles(0, 0, math.rad(item.InitRotation) + item.Lifetime * 12)

			local product = (item.InitialVelocity + Vector3.new(0, item.YPos, 0)) * item.Lifetime

			local sum2 = item.InitialCFrame * cframe + product

			local sum3 = item.Attachment.WorldCFrame * cframe + product

			local lerped = sum3:Lerp(sum2, alpha)

			table.insert(shells, shell)
			table.insert(values, lerped)
		end
	end

	if #shells > 0 then
		workspace:BulkMoveTo(shells, values, Enum.BulkMoveMode.FireCFrameChanged)
	end
end

return ShellSystem