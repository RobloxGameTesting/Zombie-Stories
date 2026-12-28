local SkillModule = {}
SkillModule.ActivateType = "Use"

local RunService = game:GetService("RunService")
local net = game:GetService("ReplicatedStorage").common:WaitForChild("Remotes"):WaitForChild("Net")

local Resources = script.Parent:WaitForChild("Resources")

if RunService:IsClient() then
	function SkillModule.Init(instance, callback, callback2)
		local dashGuiClone = script.Parent:WaitForChild("DashGui"):Clone()
		dashGuiClone.Parent = game.Players.LocalPlayer:WaitForChild("PlayerGui")

		local SoundService = game:GetService("SoundService")

		local colorCorrection = Resources.ColorCorrection
		local ambientReverb = SoundService.AmbientReverb
		colorCorrection.Parent = game.Lighting

		local tweenInfo = TweenInfo.new(
			0.5,
			Enum.EasingStyle.Quad,
			Enum.EasingDirection.Out
		)

		local frame = instance:WaitForChild("Frame")
		local useBar = frame:WaitForChild("UseBar")
		local guiObject = frame:waitForChild("Tactical")

		local _frameworkEvent = game.Players.LocalPlayer:WaitForChild("PlayerScripts"):WaitForChild("FrameworkEvent")

		local focus = game.ReplicatedStorage.common:WaitForChild("Remotes"):WaitForChild("Focus")

		local initialFocus = workspace:WaitForChild("InitialFocus").Value
		local flag = false
		local flag2 = false

		local function FocusUpdate()
			if flag == false then
				useBar:TweenSize(UDim2.new(initialFocus / 1, 0, 0.75, 0), "Out", "Linear", 0.1, false)
				if initialFocus >= 1 then
					callback2("white")
					if guiObject.Text ~= "FOCUS: READY [<FInstruction>]" and flag2 == false then
						SoundService:PlayLocalSound(Resources.Recharge)
						flag2 = true
					end

					callback("FOCUS: READY [<FInstruction>]")
				else
					callback2("red")
					callback("FOCUS: NOT READY")
					flag2 = false
				end
			end
		end

		net.OnClientEvent:connect(function(kind, p)
			if kind == "f" then
				initialFocus = p
				FocusUpdate()
			elseif kind == "FocusEnded" then
				flag = false
				dashGuiClone.On.Value = false
				useBar:TweenSize(UDim2.new(0, 0, 0.75, 0), "Out", "Linear", 0, true)
				FocusUpdate()
				Resources.Focus:Stop()
				SoundService:PlayLocalSound(Resources.FocusEnd)
				local TweenService = game:GetService("TweenService")
				local tween = TweenService:Create(colorCorrection, tweenInfo, { TintColor = Color3.new(1, 1, 1) })
				tween:Play()
				SoundService.AmbientReverb = ambientReverb
			end
		end)

		return function(_)
			FocusUpdate()
		end, function()
			if initialFocus >= 1 then
				local success, result = focus:InvokeServer()
				if success then
					flag = true
					initialFocus = 0
					dashGuiClone.On.Value = true

					useBar:TweenSize(UDim2.new(0, 0, 0.75, 0), "Out", "Linear", result, true)
					callback("FOCUS: ACTIVE")
					Resources.Focus:Play()
					SoundService:PlayLocalSound(Resources.FocusActive)
					task.delay(0.7, function()
						SoundService:PlayLocalSound(Resources.FocusActive2)
					end)
					local TweenService = game:GetService("TweenService")
					local tween = TweenService:Create(colorCorrection, tweenInfo, {
						TintColor = Color3.fromRGB(202, 197, 255),
					})
					tween:Play()
					ambientReverb = SoundService.AmbientReverb
					SoundService.AmbientReverb = "Hangar"
				end
			end
		end
	end
else
	RunService:IsServer()
end

return SkillModule