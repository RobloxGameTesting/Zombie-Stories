local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Fusion = require(ReplicatedStorage.Packages.Fusion)
local ui = ReplicatedStorage.common.ZS_Framework.UI
local UIKit = require(ui.UIKit)
local Menu = require(ui.Theme).Menu
local LobbyMenuShell = { enabled = require(script.Parent.LobbyUIFlags).FullscreenMenus }

function LobbyMenuShell.lowMotion(): boolean
	return workspace:GetAttribute("LobbyQualityTiers") == true
		and Players.LocalPlayer:GetAttribute("ResolvedQualityTier") == "Low"
end

function LobbyMenuShell.frame(scope, parent, name, position, size)
	return scope:New("Frame")({
		Name = name,
		Parent = parent,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Position = position,
		Size = size,
	})
end

function LobbyMenuShell.label(scope, parent, name, text, position, size, textSize, textColor, textXAlignment)
	return scope:New("TextLabel")({
		Name = name,
		Parent = parent,
		BackgroundTransparency = 1,
		Text = text,
		Position = position,
		Size = size,
		TextColor3 = textColor or Menu.Text,
		Font = Menu.Fonts.Header,
		TextSize = textSize,
		TextTruncate = Enum.TextTruncate.AtEnd,
		TextXAlignment = textXAlignment or Enum.TextXAlignment.Left,
	})
end

function LobbyMenuShell.new(scope, parent, visible, data)
	local root = LobbyMenuShell.frame(scope, parent, data.name, UDim2.new(0.5, 0, 0, 0), UDim2.new(1, -20, 1, -8))
	root.AnchorPoint = Vector2.new(0.5, 0)
	root.Visible = false
	root.ZIndex = data.zIndex or 3
	scope:New("UISizeConstraint")({ Parent = root, MaxSize = Vector2.new(data.width or 1460, 10000) })
	local headerHeight = data.headerHeight or 58
	local header = LobbyMenuShell.frame(
		scope,
		root,
		data.headerName or "Header",
		UDim2.new(),
		scope:Computed(function(use)
			return UDim2.new(1, 0, 0, use(headerHeight))
		end)
	)
	header.ZIndex = 5
	if data.title then
		local label = LobbyMenuShell.label(
			scope, header, "Title", data.title, UDim2.fromOffset(10, 0), UDim2.new(1, -78, 0, 56), 22
		)
		label.Font = Menu.Fonts.Title
	end
	local guiObject = LobbyMenuShell.frame(scope, header, "Divider", UDim2.new(0, 0, 1, -1), UDim2.new(1, 0, 0, 1))
	guiObject.BackgroundTransparency = 0.2
	guiObject.BackgroundColor3 = Menu.Border
	local close = UIKit.CloseButton({
		scope = scope,
		Size = UDim2.fromOffset(44, 44),
		Position = UDim2.new(1, -6, 0, 6),
		AnchorPoint = Vector2.new(1, 0),
		OnClick = data.close,
	})
	close.Name = "Close"
	close.Parent = header

	local function bodyPosition(xScale): UDim2 -- 5 equivalent calls inferred from this helper
		return UDim2.new(xScale, 0, 0, Fusion.peek(headerHeight) + 4)
	end
	local body = LobbyMenuShell.frame(
		scope,
		root,
		"Body",
		bodyPosition(0), -- inferred equivalent call
		scope:Computed(function(use)
			return UDim2.new(1, 0, 1, -use(headerHeight) - 4 - use(data.footer or 0))
		end)
	)
	local textButton = scope:New("TextButton")({
		Name = data.name .. "Shield",
		Parent = parent,
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		Active = true,
		ZIndex = root.ZIndex - 1,
		Visible = visible,
		Selectable = false,
	})
	textButton:SetAttribute("UIKitFeedback", true)
	local tweens = {}
	local function cancel() -- 1 equivalent call inferred from this helper
		for _, tween in tweens do
			tween:Cancel()
		end
		table.clear(tweens)
	end
	table.insert(scope, cancel)
	local function move(instance, position, duration)
		local tween = TweenService:Create(
			instance,
			TweenInfo.new(duration, Enum.EasingStyle.Quart, Enum.EasingDirection.Out),
			{ Position = position }
		)
		table.insert(tweens, tween)
		tween:Play()
		return tween
	end
	local function update()
		cancel() -- inferred equivalent call
		local interactable = Fusion.peek(visible)
		local lowMotion = LobbyMenuShell.lowMotion()
		root.Interactable = interactable
		if interactable then
			if data.exclusive then
				parent.Enabled = true
			end
			if not root.Visible then
				header.Position = UDim2.fromOffset(0, if lowMotion then 0 else -36)
				body.Position = bodyPosition(if lowMotion then 0 else -0.48) -- inferred equivalent call
			end
			root.Visible = true
			move(header, UDim2.new(), if lowMotion then 0.08 else 0.19)
			move(body, bodyPosition(0), if lowMotion then 0.08 else 0.34) -- inferred equivalent call
		else
			local function hide() -- 2 equivalent calls inferred from this helper
				root.Visible = false
				if data.exclusive then
					parent.Enabled = false
				end
			end
			if not root.Visible or lowMotion or data.instantHide and data.instantHide() then
				hide() -- inferred equivalent call
				return
			end
			move(header, UDim2.fromOffset(0, -70), 0.16)
			move(body, bodyPosition(1.2), 0.2).Completed:Once(function(playbackState) -- inferred equivalent call
				if playbackState == Enum.PlaybackState.Completed and not Fusion.peek(visible) then
					hide() -- inferred equivalent call
				end
			end)
		end
	end
	if type(headerHeight) ~= "number" then
		scope:Observer(headerHeight):onChange(function()
			if Fusion.peek(visible) then
				move(body, bodyPosition(0), 0.12) -- inferred equivalent call
			end
		end)
	end
	scope:Observer(visible):onChange(update)
	update()
	return { root = root, header = header, body = body }
end

return LobbyMenuShell