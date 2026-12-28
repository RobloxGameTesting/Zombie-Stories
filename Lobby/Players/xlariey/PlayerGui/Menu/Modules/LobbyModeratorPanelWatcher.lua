local Players = game:GetService("Players")

local LocalPlayer = Players.LocalPlayer
local LobbyModeratorPanelWatcher = {}

local done = false

function LobbyModeratorPanelWatcher.Start(p)
	if done then
		return
	end
	done = true

	local function watchPanel(screenGui) -- 1 equivalent call inferred from this helper
		if not screenGui:IsA("ScreenGui") or screenGui.Name ~= "Panel" then
			return
		end

		task.spawn(function()
			local elements = screenGui:FindFirstChild("Elements") or screenGui:WaitForChild("Elements", 30)
			if not elements or not screenGui.Parent then
				return
			end

			local guiObjectSet = {}
			local dict = {}
			local connections = {}

			local function hasOpenVisual(instance): boolean -- 1 equivalent call inferred from this helper
				if instance.Visible then
					return true
				end

				local uiScale = instance:FindFirstChild("UIScale")
				return uiScale ~= nil and uiScale.Scale >= 0.99
			end

			local function isOpen(): boolean
				for k in pairs(guiObjectSet) do
					if dict[k] and k.Parent == elements and hasOpenVisual(k) then -- inferred equivalent call
						return true
					end
				end
				return false
			end

			local function updateSuppression() -- 4 equivalent calls inferred from this helper
				p.SetMainMenuSuppressed("ModeratorPanel", isOpen())
			end

			local function track(guiObject)
				if not guiObject:IsA("GuiObject") or guiObject.Name == "Topbar" or guiObjectSet[guiObject] then
					return
				end

				local visibleChangedConnection = guiObject:GetPropertyChangedSignal("Visible")
					:Connect(updateSuppression)
				local uiScale = guiObject:FindFirstChild("UIScale")

				local scaleChangedConnection =
					if uiScale then uiScale:GetPropertyChangedSignal("Scale"):Connect(updateSuppression) else nil

				local destroyingConnection
				destroyingConnection = guiObject.Destroying:Connect(function()
					visibleChangedConnection:Disconnect()
					if scaleChangedConnection then
						scaleChangedConnection:Disconnect()
					end
					destroyingConnection:Disconnect()
					guiObjectSet[guiObject] = nil
					dict[guiObject] = nil
					updateSuppression() -- inferred equivalent call
				end)
				guiObjectSet[guiObject] = true
				dict[guiObject] = false

				task.delay(0.35, function()
					if guiObjectSet[guiObject] and guiObject.Parent == elements then
						dict[guiObject] = true
						updateSuppression() -- inferred equivalent call
					end
				end)
			end

			for _, child in ipairs(elements:GetChildren()) do
				track(child)
			end
			table.insert(
				connections,
				elements.ChildAdded:Connect(function(child)
					track(child)
					updateSuppression() -- inferred equivalent call
				end)
			)

			table.insert(
				connections,
				screenGui.Destroying:Connect(function()
					for _, connection in ipairs(connections) do
						connection:Disconnect()
					end
					for k in pairs(guiObjectSet) do
						guiObjectSet[k] = nil
					end
					p.SetMainMenuSuppressed("ModeratorPanel", false)
				end)
			)
			updateSuppression() -- inferred equivalent call
		end)
	end

	local playerGui = LocalPlayer:WaitForChild("PlayerGui")
	for _, child in ipairs(playerGui:GetChildren()) do
		watchPanel(child) -- inferred equivalent call
	end

	playerGui.ChildAdded:Connect(watchPanel)
end

return LobbyModeratorPanelWatcher