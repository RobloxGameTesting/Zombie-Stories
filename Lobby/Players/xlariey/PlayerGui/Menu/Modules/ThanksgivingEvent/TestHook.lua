local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local TestHook = require(script.Parent.Parent.HalloweenEvent.TestHook)

local TestHook2 = {}

TestHook2.NAME = "TG26TestHook"
TestHook2.STAGED_ATTRIBUTE = "TG26StudioStaged"
TestHook2.STAGE_TIMEOUT = 45

function TestHook2.Create(p)
	local testHook = TestHook.Create(p)
	if not testHook then
		return nil
	end
	function testHook.Expose(parent, dict)
		local child = parent:FindFirstChild(TestHook2.NAME)
		if child then
			child:Destroy()
		end
		local bindableFunction = Instance.new("BindableFunction")
		bindableFunction.Name = TestHook2.NAME
		function bindableFunction.OnInvoke(key, ...)
			local fn = dict[key]
			assert(fn, "TG26TestHook: unknown action " .. tostring(key))
			return fn(...)
		end
		bindableFunction.Parent = parent
		return bindableFunction
	end
	return testHook
end

local function fadeFromBlack(parent)
	local tg26StageFade = Instance.new("ScreenGui")
	tg26StageFade.Name = "TG26StageFade"
	tg26StageFade.IgnoreGuiInset = true
	tg26StageFade.ResetOnSpawn = false
	tg26StageFade.DisplayOrder = 100
	local frame = Instance.new("Frame")
	frame.Size = UDim2.fromScale(1, 1)
	frame.BackgroundColor3 = Color3.new(0, 0, 0)
	frame.BorderSizePixel = 0
	frame.Active = false
	frame.Parent = tg26StageFade
	tg26StageFade.Parent = parent
	return function()
		local tweenInfo = TweenInfo.new(0.8, Enum.EasingStyle.Quad)
		local tween = TweenService:Create(frame, tweenInfo, { BackgroundTransparency = 1 })
		tween.Completed:Connect(function()
			tg26StageFade:Destroy()
		end)
		tween:Play()
	end
end

function TestHook2.AutoStage(p, callback, callback2, callback3)
	local devOverrides = p.DevOverrides
	if not RunService:IsStudio() or not devOverrides or devOverrides.StudioAutoStage ~= true then
		return
	end
	local localPlayer = Players.LocalPlayer
	task.spawn(function()
		local fn = fadeFromBlack(localPlayer:WaitForChild("PlayerGui"))
		local endTime = os.clock() + TestHook2.STAGE_TIMEOUT
		while os.clock() < endTime and localPlayer:GetAttribute(TestHook2.STAGED_ATTRIBUTE) ~= true do
			task.wait(0.25)
		end
		while os.clock() < endTime and not callback2() do
			task.wait(0.25)
		end

		while os.clock() < endTime and not callback3() do
			if _G.MenuDebounce ~= true then
				callback()
			end
			if not callback3() then
				task.wait(0.25)
			end
		end
		if not callback3() then
			warn("[TG26TestHook] Studio auto-stage could not open the Thanksgiving window")
		end
		fn()
	end)
end

return TestHook2