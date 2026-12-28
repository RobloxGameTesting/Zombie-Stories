local LobbyNet = require(script.Parent.LobbyNet)
local LobbyPromptModal = require(script.Parent.LobbyPromptModal)
local GuiService = game:GetService("GuiService")
local UserInputService = game:GetService("UserInputService")
local Net = LobbyNet.Net

return function()
	local currentText, isMatchRejoinAccept, result
	local function close() -- 4 equivalent calls inferred from this helper
		if currentText then
			currentText = nil

			if result and result.Parent then
				LobbyPromptModal.Hide()
			end
			result = nil
		end
	end
	local function reply(text, kind: string) -- 2 equivalent calls inferred from this helper
		if currentText ~= text then
			return
		end
		currentText = nil
		isMatchRejoinAccept = kind == "MatchRejoinAccept"
		Net:FireServer(kind, text.id)
	end
	Net.OnClientEvent:Connect(function(kind, text)
		if kind == "MatchRejoinClosed" then
			local flag = currentText ~= nil
			close() -- inferred equivalent call

			if isMatchRejoinAccept or flag then
				isMatchRejoinAccept = false
				if text then
					LobbyPromptModal.Notice({ Title = "REJOIN MATCH", Text = text, DisplayOrder = 600 })
				end
			end
		elseif kind == "JoinedQueue" or kind == "Teleporting" then
			close() -- inferred equivalent call
		elseif kind == "MatchRejoinOffer" then
			if currentText and currentText.id == text.id then
				currentText.reason, currentText.count = text.reason, text.count
				return
			end
			close() -- inferred equivalent call
			currentText = text
			local function body(): string
				local timeLeft = math.max(0, math.ceil(text.expires - workspace:GetServerTimeNow()))
				local text2 = text.reason and "\n\n" .. text.reason .. " No completion rewards while ineligible." or ""

				return string.format(
					"Your squad is still playing %s.\n%s — Chapter %d\n%s\n%d %s remaining\n\n%d:%02d remaining to reconnect%s",
					text.title,
					text.story,
					text.chapter,
					LobbyNet.difIndexToName[text.difficulty] or tostring(text.difficulty),
					text.count,
					text.count == 1 and "player" or "players",
					math.floor(timeLeft / 60),
					timeLeft % 60,
					text2
				)
			end
			local function decline()
				reply(text, "MatchRejoinDecline") -- inferred equivalent call
			end

			local function present()
				result = LobbyPromptModal.Show({
					Name = "MatchRejoin",
					DisplayOrder = 600,
					Title = "REJOIN MATCH?",
					Text = body(),
					Size = UDim2.fromOffset(460, 0),
					ButtonWidth = 190,
					PanelScale = math.min(
						1,
						workspace.CurrentCamera.ViewportSize.X / 480,
						workspace.CurrentCamera.ViewportSize.Y / 390
					),
					LeftText = "REJOIN MATCH",
					RightText = "STAY IN LOBBY",

					OnLeft = function()
						reply(text, "MatchRejoinAccept") -- inferred equivalent call
					end,
					OnRight = decline,
				})
				local button1 = result.Buttons.Button1
				local button2 = result.Buttons.Button2
				button1.NextSelectionRight = button2
				button2.NextSelectionLeft = button1
				result.SelectionGroup = true
				local selectedObject = GuiService.SelectedObject
				if UserInputService.GamepadEnabled then
					GuiService.SelectedObject = button1
				end
				result.Destroying:Once(function()
					if selectedObject and selectedObject.Parent then
						GuiService.SelectedObject = selectedObject
					end
				end)
			end
			present()
			while currentText == text do
				if workspace:GetServerTimeNow() >= text.expires then
					close() -- inferred equivalent call
					break
				elseif result.Parent then
					result.Body.Text = body()
				elseif not LobbyPromptModal.IsOpen() then
					present()
				end
				task.wait(0.5)
			end
		end
	end)
	Net:FireServer("MatchRejoinCheck")
end