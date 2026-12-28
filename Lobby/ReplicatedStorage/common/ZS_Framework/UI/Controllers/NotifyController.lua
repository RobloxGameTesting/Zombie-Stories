local GuiService = game:GetService("GuiService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Fusion = require(ReplicatedStorage.Packages.Fusion)
local UIKit = require(ReplicatedStorage.common.ZS_Framework.UI.UIKit)
local Theme = require(ReplicatedStorage.common.ZS_Framework.UI.Theme)
local PopupQueue = require(ReplicatedStorage.common.ZS_Framework.UI.PopupQueue)

local NotifyController = {}

local done = false
local list = {}
local bindableEvent = Instance.new("BindableEvent")
local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
local currentScreenGui
local screenGuiSet = {}
local key

local function refreshForeignNotify() -- 2 equivalent calls inferred from this helper
	if key and screenGuiSet[key] then
		return
	end
	key = next(screenGuiSet)
end

local function trackForeignNotify(screenGui) -- 1 equivalent call inferred from this helper
	if screenGui == currentScreenGui or screenGui.Name ~= "Notify" or not screenGui:IsA("ScreenGui") then
		return
	end
	if screenGuiSet[screenGui] then
		return
	end
	screenGuiSet[screenGui] = true
	refreshForeignNotify() -- inferred equivalent call
	screenGui.IgnoreGuiInset = true
	screenGui.DisplayOrder = 500
	screenGui.Enabled = true
	bindableEvent:Fire()
end

PlayerGui.ChildAdded:Connect(trackForeignNotify)
PlayerGui.ChildRemoved:Connect(function(child)
	if not screenGuiSet[child] then
		return
	end
	screenGuiSet[child] = nil
	refreshForeignNotify() -- inferred equivalent call
	bindableEvent:Fire()
end)

local Notify = PlayerGui:FindFirstChild("Notify")
if Notify then
	trackForeignNotify(Notify) -- inferred equivalent call
end

local function show(data)
	local scope = Fusion.scoped(Fusion)
	local open = scope:Value(true)
	local text = scope:Value("CONTINUE")
	local disabled = scope:Value((data.Waittime or 0) > 0)
	local done = false
	local gamepadEnabled = UserInputService.GamepadEnabled
	local selectedObject = if gamepadEnabled then GuiService.SelectedObject else nil

	local screenGui = scope:New("ScreenGui")({
		Name = "Notify",
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		DisplayOrder = 500,
		ZIndexBehavior = Enum.ZIndexBehavior.Global,
		Parent = PlayerGui,
	})
	currentScreenGui = screenGui
	screenGuiSet[screenGui] = nil
	if key == screenGui then
		key = nil
	end

	UIKit.Modal({
		scope = scope,
		Parent = screenGui,
		Name = "NotifyModal",
		Open = open,
		DefaultOpen = true,
		Title = data.Header,
		Text = data.Body,
		Dismissable = false,
		ButtonSound = UIKit.UISounds.ClickSound,
		Buttons = {
			{
				Text = text,
				Disabled = disabled,
				Color = Theme.Menu.Positive,
				TextColor = Theme.Menu.Text,
				StrokeColor = Theme.Menu.NavigationColors.Play.Accent,
				BackgroundColor = Theme.Menu.NavigationColors.Play.Fill,
				GradientColor = Theme.Menu.NavigationColors.Play.Gradient,
				OnClick = function()
					done = true
				end,
			},
		},
	})

	local button1 = screenGui:FindFirstChild("Button1", true)
	if gamepadEnabled and button1 and button1:IsA("GuiButton") then
		GuiService.SelectedObject = button1
	end

	local waittime = math.max(0, math.floor(tonumber(data.Waittime) or 0))
	if waittime > 0 then
		for i = waittime, 1, -1 do
			text:set(tostring(i))
			task.wait(1)
		end
		disabled:set(false)
		text:set("CONTINUE")
	end

	while not done do
		task.wait()
	end
	open:set(false)
	task.wait(0.2)
	if gamepadEnabled and GuiService.SelectedObject == button1 then
		GuiService.SelectedObject = if selectedObject and selectedObject.Parent then selectedObject else nil
	end
	scope:doCleanup()
	currentScreenGui = nil
	bindableEvent:Fire()
end

local function worker()
	while true do
		if key or #list == 0 then
			bindableEvent.Event:Wait()
		else
			PopupQueue.Enter(PopupQueue.Priority.Notify)

			local v = table.remove(list, 1)
			if v and not key then
				local success, result = pcall(show, v)
				if not success then
					warn("[NotifyController] " .. tostring(result))
				end
			elseif v then
				table.insert(list, 1, v)
			end
			PopupQueue.Leave()
		end
	end
end

function NotifyController.Push(options)
	if type(options) ~= "table" then
		return
	end
	table.insert(list, {
		Header = options.Header or "",
		Body = options.Body or "",
		Waittime = options.Waittime,
	})
	bindableEvent:Fire()
end

function NotifyController.WaitUntilIdle()
	while currentScreenGui or next(screenGuiSet) or #list > 0 do
		bindableEvent.Event:Wait()
	end
end

function NotifyController.Start()
	if done then
		return
	end
	done = true
	ReplicatedStorage.common.Remotes:WaitForChild("NotifyRemote").OnClientEvent:Connect(function(body, header, waittime)
		NotifyController.Push({ Body = body, Header = header, Waittime = waittime })
	end)
	task.spawn(worker)
end

return NotifyController