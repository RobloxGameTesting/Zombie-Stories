local parent = script.Parent.Parent
local common = game.ReplicatedStorage.common
local modules = game.ReplicatedStorage.place.Modules
local ReleaseLogs = script:WaitForChild("ReleaseLogs")
local uiElements = parent:WaitForChild("UIElements")
local modules2 = parent:WaitForChild("Modules")
local resources = parent:WaitForChild("Resources")
local close = resources:FindFirstChild("close") or resources:WaitForChild("button")

local MouseModule = require(modules.MouseModule)
require(common:WaitForChild("Romarkable"):WaitForChild("Renderer"))
local Fusion = require(common:WaitForChild("Fusion"))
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

local v = false
local value = Value()
local frame
local currentChangelogButtonUI
local flag = false
local currentCloseCallback

local modulesByVersion = {}
for _, moduleScript in ReleaseLogs:GetChildren() do
	local module = require(moduleScript)
	modulesByVersion[module.Version] = module
end

local children = ReleaseLogs:GetChildren()
table.sort(children, function(a, b)
	return require(a).DateTime.UnixTimestamp < require(b).DateTime.UnixTimestamp
end)
for order, moduleScript in children do
	local module = require(moduleScript)
	module.Order = order
end

local Changelog = {}

local function changelogButtonPressed()
	resources.button:Play()
	Changelog:SetOpened(not v)
end

local function closePressed()
	close:Play()
	Changelog:SetOpened(false)
	if currentCloseCallback then
		currentCloseCallback()
	end
end

function init()
	local mainFrameUI, fn = require(script:WaitForChild("MainFrameUI"))(closePressed)

	local function versionSelected(key: string)
		resources.button:Play()
		fn(key, modulesByVersion[key].Content)
	end

	local versionListUI, v = require(script:WaitForChild("VersionListUI"))(ReleaseLogs:GetChildren(), versionSelected)
	local changelogButtonUI = require(script:WaitForChild("ChangelogButtonUI"))(changelogButtonPressed)
	currentChangelogButtonUI = changelogButtonUI
	currentChangelogButtonUI.Visible = not flag

	frame = New("Frame")({
		Parent = uiElements,
		Name = "Changelog",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ZIndex = 15,

		[Children] = {
			New("Frame")({
				Name = "ContentFrame",
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundTransparency = 1,
				ZIndex = 15,
				Position = UDim2.fromScale(0.5, 1.5),
				Size = UDim2.fromScale(0.7, 0.7),
				SizeConstraint = Enum.SizeConstraint.RelativeYY,
				[Ref] = value,
				[Children] = {
					versionListUI,
					mainFrameUI,
				},
			}),
			changelogButtonUI,
		},
	})

	local function compareVersion(lastGameVersion: string, p: string): boolean
		local function tableToNumbers(parts) -- 2 equivalent calls inferred from this helper
			for k, part in parts do
				parts[k] = tonumber(part)
			end
			return parts
		end
		local v, v2, v3 = unpack(tableToNumbers(lastGameVersion:split("."))) -- inferred equivalent call
		local v4, v5, v6 = unpack(tableToNumbers(p:split("."))) -- inferred equivalent call
		return v < v4 or v == v4 and v2 < v5 or v == v4 and v2 == v5 and v3 < v6
	end

	local dataLoading = require(modules2:WaitForChild("dataLoading"))
	repeat
		task.wait()
	until dataLoading.Data
	local data = dataLoading.Data

	if v and data.LastGameVersion and compareVersion(data.LastGameVersion, v) then
		Changelog:SetOpened(true)
	end

	MouseModule.MouseEnterLeaveEvent(value:get())
end

function Changelog:SetOpened(opened: boolean)
	v = opened

	local result = value:get()

	if opened then
		result:TweenPosition(UDim2.new(0.5, 0, 0.5, 0), nil, nil, 0.25, true)
	else
		result:TweenPosition(UDim2.new(0.5, 0, 1.5, 0), nil, nil, 0.25, true)
	end
end

function Changelog:IsOpen()
	return v and frame ~= nil and frame.Visible
end

function Changelog:Show()
	if frame then
		frame.Visible = true
	end
	if currentChangelogButtonUI then
		currentChangelogButtonUI.Visible = not flag
	end
end

function Changelog:Hide()
	if frame then
		frame.Visible = false
	end
end

function Changelog:SetCloseCallback(closeCallback)
	currentCloseCallback = closeCallback
end

function Changelog:SetTriggerVisible(visible: boolean)
	flag = not visible
	if currentChangelogButtonUI then
		currentChangelogButtonUI.Visible = visible
	end
end

task.defer(init)

return Changelog