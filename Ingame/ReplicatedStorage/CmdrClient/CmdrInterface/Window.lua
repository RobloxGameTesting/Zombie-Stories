-- 8 of 16 functions are the same as in cmdr 1.12.0 (evaera/Cmdr, MIT) and take their names from there; others: isInsideWindow, UpdateWindowHeight, SetVisible, LoseFocus, the main chunk and 3 more

local GuiService = game:GetService("GuiService")
local UserInputService = game:GetService("UserInputService")
local TextChatService = game:GetService("TextChatService")
local Players = game:GetService("Players")
local Player = Players.LocalPlayer
local TouchLayout = require(script.Parent:WaitForChild("TouchLayout"))

local list = { Enum.UserInputType.MouseButton1, Enum.UserInputType.MouseButton2, Enum.UserInputType.Touch }

local Window = {
	Valid = true,
	AutoComplete = nil,
	ProcessEntry = nil,
	OnTextChanged = nil,
	Cmdr = nil,
	HistoryState = nil,
}

local Gui = Player:WaitForChild("PlayerGui"):WaitForChild("Cmdr"):WaitForChild("Frame")
local Line = Gui:WaitForChild("Line")
local Entry = Gui:WaitForChild("Entry")

Line.Parent = nil

if TouchLayout.IsTouch then
	TouchLayout.ApplyToWindow(Gui, Entry, Line)
end

local function isInsideWindow(position): boolean -- 3 equivalent calls inferred from this helper
	local absolutePosition = Gui.AbsolutePosition
	local absoluteSize = Gui.AbsoluteSize
	return position.X >= absolutePosition.X
		and position.X <= absolutePosition.X + absoluteSize.X
		and position.Y >= absolutePosition.Y
		and position.Y <= absolutePosition.Y + absoluteSize.Y
end

function Window:UpdateLabel()
	Entry.TextLabel.Text = Player.Name .. "@" .. self.Cmdr.PlaceName .. "$"
end

function Window:GetLabel()
	return Entry.TextLabel.Text
end

function Window:UpdateWindowHeight()
	local y = Gui.UIListLayout.AbsoluteContentSize.Y + Gui.UIPadding.PaddingTop.Offset
		+ Gui.UIPadding.PaddingBottom.Offset
	local KEYBOARD_WINDOW_HEIGHT
	if TouchLayout.GetKeyboardTop(Entry.TextBox) then
		KEYBOARD_WINDOW_HEIGHT = TouchLayout.KEYBOARD_WINDOW_HEIGHT
	else
		KEYBOARD_WINDOW_HEIGHT = 300
	end

	Gui.Size = UDim2.new(Gui.Size.X.Scale, Gui.Size.X.Offset, 0, math.clamp(y, 0, KEYBOARD_WINDOW_HEIGHT))
	Gui.CanvasPosition = Vector2.new(0, y)
end

function Window:AddLine(text, options)
	options = options or {}
	text = tostring(text)

	if typeof(options) == "Color3" then
		options = { Color = options }
	end

	if #text == 0 then
		Window:UpdateWindowHeight()
		return
	end

	local str = self.Cmdr.Util.EmulateTabstops(text or "nil", 8)

	local line = Line:Clone()
	line.Text = str
	line.TextColor3 = options.Color or line.TextColor3
	line.RichText = options.RichText or false
	line.Parent = Gui
end

function Window:IsVisible()
	return Gui.Visible
end

function Window:SetVisible(visible)
	Gui.Visible = visible
	if self.Toolbar then
		self.Toolbar.Visible = visible
	end

	if visible then
		self.PreviousChatWindowConfigurationEnabled = TextChatService.ChatWindowConfiguration.Enabled
		self.PreviousChatInputBarConfigurationEnabled = TextChatService.ChatInputBarConfiguration.Enabled
		self.PreviousChannelTabsConfigurationEnabled = TextChatService.ChannelTabsConfiguration.Enabled
		TextChatService.ChatWindowConfiguration.Enabled = false
		TextChatService.ChatInputBarConfiguration.Enabled = false
		TextChatService.ChannelTabsConfiguration.Enabled = false

		Entry.TextBox:CaptureFocus()
		self:SetEntryText("")

		if self.Cmdr.ActivationUnlocksMouse then
			self.PreviousMouseBehavior = UserInputService.MouseBehavior
			UserInputService.MouseBehavior = Enum.MouseBehavior.Default
		end
	else
		TextChatService.ChatWindowConfiguration.Enabled = self.PreviousChatWindowConfigurationEnabled == nil
			or self.PreviousChatWindowConfigurationEnabled
		TextChatService.ChatInputBarConfiguration.Enabled = self.PreviousChatInputBarConfigurationEnabled == nil
			or self.PreviousChatInputBarConfigurationEnabled
		TextChatService.ChannelTabsConfiguration.Enabled = self.PreviousChannelTabsConfigurationEnabled == nil
			or self.PreviousChannelTabsConfigurationEnabled

		Entry.TextBox:ReleaseFocus()
		self.AutoComplete:Hide()

		if self.PreviousMouseBehavior then
			UserInputService.MouseBehavior = self.PreviousMouseBehavior
			self.PreviousMouseBehavior = nil
		end
	end
end

function Window:Hide()
	return self:SetVisible(false)
end

function Window:Show()
	return self:SetVisible(true)
end

function Window:SetEntryText(text)
	Entry.TextBox.Text = text

	if self:IsVisible() then
		Entry.TextBox:CaptureFocus()
		Entry.TextBox.CursorPosition = #text + 1
		Window:UpdateWindowHeight()
	end
end

function Window:GetEntryText(): (string, number)
	return Entry.TextBox.Text:gsub("\t", "")
end

function Window:SetIsValidInput(isValid, errorText)
	Entry.TextBox.TextColor3 = isValid and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(255, 73, 73)
	self.Valid = isValid
	self._errorText = errorText
end

function Window:HideInvalidState()
	Entry.TextBox.TextColor3 = Color3.fromRGB(255, 255, 255)
end

function Window:LoseFocus(enterPressed)
	local text = Entry.TextBox.Text

	self:ClearHistoryState()

	if Gui.Visible and not GuiService.MenuIsOpen then
		if enterPressed or not TouchLayout.IsTouch then
			Entry.TextBox:CaptureFocus()
		end
	elseif GuiService.MenuIsOpen and Gui.Visible then
		self:Hide()
	end

	if enterPressed and self.Valid then
		wait()
		self:SetEntryText("")
		self.ProcessEntry(text)
	elseif enterPressed then
		self:AddLine(self._errorText, Color3.fromRGB(255, 153, 153))
	end
end

function Window:TraverseHistory(delta)
	local history = self.Cmdr.Dispatcher:GetHistory()

	if self.HistoryState == nil then
		self.HistoryState = {
			Position = #history + 1,
			InitialText = self:GetEntryText(),
		}
	end

	self.HistoryState.Position = math.clamp(self.HistoryState.Position + delta, 1, #history + 1)

	self:SetEntryText(
		self.HistoryState.Position == #history + 1 and self.HistoryState.InitialText
			or history[self.HistoryState.Position]
	)
end

function Window:ClearHistoryState()
	self.HistoryState = nil
end

function Window:SelectVertical(delta)
	if self.AutoComplete:IsVisible() and not self.HistoryState then
		self.AutoComplete:Select(delta)
	else
		self:TraverseHistory(delta)
	end
end

local lastTime = 0
local count = 0

function Window:BeginInput(input, gameProcessed)
	if GuiService.MenuIsOpen then
		self:Hide()
	end

	if gameProcessed and self:IsVisible() == false then
		return
	end

	if self.Cmdr.ActivationKeys[input.KeyCode] then
		if self.Cmdr.MashToEnable and not self.Cmdr.Enabled then
			if tick() - lastTime < 1 then
				if count >= 5 then
					return self.Cmdr:SetEnabled(true)
				end
				count += 1
			else
				count = 1
			end
			lastTime = tick()
		elseif self.Cmdr.Enabled then
			self:SetVisible(not self:IsVisible())
			wait()
			self:SetEntryText("")

			if GuiService.MenuIsOpen then
				self:Hide()
			end
		end

		return
	end

	if self.Cmdr.Enabled == false or not self:IsVisible() then
		if self:IsVisible() then
			self:Hide()
		end

		return
	end

	if TouchLayout.IsTouch and input.UserInputType == Enum.UserInputType.Touch then
		self.TouchStart = if isInsideWindow(input.Position) then input.Position else nil -- inferred equivalent call
	elseif self.Cmdr.HideOnLostFocus and table.find(list, input.UserInputType) then
		if not isInsideWindow(input.Position) then -- inferred equivalent call
			self:Hide()
		end
	elseif input.KeyCode == Enum.KeyCode.Down then
		self:SelectVertical(1)
	elseif input.KeyCode == Enum.KeyCode.Up then
		self:SelectVertical(-1)
	elseif input.KeyCode == Enum.KeyCode.Return then
		wait()
		self:SetEntryText(self:GetEntryText():gsub("\n", ""):gsub("\r", ""))
	elseif input.KeyCode == Enum.KeyCode.Tab then
		local completion = self:GetCompletion()

		wait()
		self:SetEntryText(completion or self:GetEntryText())
	else
		self:ClearHistoryState()
	end
end

function Window:GetCompletion()
	local selectedItem = self.AutoComplete:GetSelectedItem()
	local entryText = self:GetEntryText()
	if not selectedItem or entryText:sub(#entryText, #entryText):match("%s") and self.AutoComplete.LastItem then
		return nil
	end

	local rawSegment = selectedItem[2]

	local flag = true
	local v
	local command = self.AutoComplete.Command

	if command then
		local arg = self.AutoComplete.Arg

		v = command.Alias
		flag = self.AutoComplete.NumArgs ~= #command.ArgumentDefinitions and self.AutoComplete.IsPartial == false

		local arguments = command.Arguments
		for i = 1, #arguments do
			local argument = arguments[i]
			local rawSegments = argument.RawSegments
			if argument == arg then
				rawSegments[#rawSegments] = rawSegment
			end

			local text = argument.Prefix .. table.concat(rawSegments, ",")

			if text:find(" ") or text == "" then
				text = ("%q"):format(text)
			end

			v = ("%s %s"):format(v, text)

			if argument == arg then
				break
			end
		end
	else
		v = rawSegment
	end
	return v .. (flag and " " or "")
end

function Window:CompleteSelection()
	self:SetEntryText(self:GetCompletion() or self:GetEntryText())
end

Entry.TextBox.FocusLost:Connect(function(enterPressed)
	return Window:LoseFocus(enterPressed)
end)

UserInputService.InputBegan:Connect(function(input, gameProcessed)
	return Window:BeginInput(input, gameProcessed)
end)

Entry.TextBox:GetPropertyChangedSignal("Text"):Connect(function()
	Gui.CanvasPosition = Vector2.new(0, Gui.AbsoluteCanvasSize.Y)

	if Entry.TextBox.Text:match("\t") then
		Entry.TextBox.Text = Entry.TextBox.Text:gsub("\t", "")
		return
	end
	if Window.OnTextChanged then
		return Window.OnTextChanged(Entry.TextBox.Text)
	end
end)

Gui.ChildAdded:Connect(function()
	task.defer(Window.UpdateWindowHeight)
end)

if TouchLayout.IsTouch then
	local function refocus() -- 3 equivalent calls inferred from this helper
		Entry.TextBox:CaptureFocus()
	end

	Window.Toolbar = TouchLayout.CreateToolbar(Gui, {
		{
			"Tab",
			function()
				Window:CompleteSelection()
			end,
		},
		{
			"Up",
			function()
				Window:SelectVertical(-1)
				refocus() -- inferred equivalent call
			end,
		},
		{
			"Down",
			function()
				Window:SelectVertical(1)
				refocus() -- inferred equivalent call
			end,
		},
		{
			"Close",
			function()
				Window:Hide()
			end,
		},
	})

	UserInputService.InputEnded:Connect(function(input)
		local touchStart = Window.TouchStart
		Window.TouchStart = nil
		if not touchStart or input.UserInputType ~= Enum.UserInputType.Touch or not Gui.Visible then
			return
		end
		local magnitude = Vector2.new(input.Position.X - touchStart.X, input.Position.Y - touchStart.Y).Magnitude
		if magnitude <= TouchLayout.TAP_SLOP and isInsideWindow(input.Position) then -- inferred equivalent call
			refocus() -- inferred equivalent call
		end
	end)

	TouchLayout.OnKeyboardChanged(Entry.TextBox, function()
		task.defer(Window.UpdateWindowHeight)
	end)
end

return Window