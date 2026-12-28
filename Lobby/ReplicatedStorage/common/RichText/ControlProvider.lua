local ControlProvider = {}
ControlProvider.__index = ControlProvider
local v = {
	Crouch = {
		Label = "Crouch",
		MouseKeyboard = {
			{ Action = "CrouchToggle", Gesture = "Toggle" },
			{ Action = "CrouchHold", Gesture = "Hold" },
		},
		Gamepad = { { Action = "CrouchProneToggle", Gesture = "Tap" } },
		TouchImage = "rbxassetid://6377495066",
	},
}

v.CrouchToggle = v.Crouch
local function keyName(value) -- 4 equivalent calls inferred from this helper
	if value == nil then
		return nil
	end
	return if type(value) == "string" then value else value.Name
end
local function lookupIcon(icon, binding, bindingName)
	local item = icon[binding] or icon[bindingName]
	if item then
		return item
	end

	for k, item2 in pairs(icon) do
		if keyName(k) == bindingName then -- inferred equivalent call
			return item2
		end
	end
	return nil
end
local dict = {
	xbox = { ButtonA = "A", ButtonB = "B", ButtonX = "X", ButtonY = "Y" },
	ps = { ButtonA = "Cross", ButtonB = "Circle", ButtonX = "Square", ButtonY = "Triangle" },
}
function ControlProvider.ResolveContext(actionLabel, context, actions)
	local action = (actions or v)[actionLabel]
	if not action then
		return { Label = "[" .. actionLabel .. "]", ActionLabel = actionLabel }
	end
	local inputMethod = context.InputMethod or "MouseKeyboard"
	if inputMethod == "Touch" then
		return {
			Image = action.TouchImage,
			Label = action.Label or actionLabel,
			ActionLabel = action.Label or actionLabel,
			Gesture = "Tap",
		}
	end
	local alternates = {}
	for _, v2 in ipairs(action[inputMethod] or {}) do
		local bind = (context.Binds or {})[v2.Action] or {}
		for _, key in ipairs(if inputMethod == "Gamepad" then { "Gamepad" } else { "Keyboard", "Mouse" }) do
			local binding = bind[key]
			if binding ~= nil and keyName(binding) ~= "Unknown" then -- inferred equivalent call
				local bindingName = ({
					MouseButton1 = "MouseLeftButton",
					MouseButton2 = "MouseRightButton",
					MouseButton3 = "MouseMiddleButton",
				})[keyName(binding)] or keyName(binding) -- inferred equivalent call
				local gamepadFamily = if inputMethod == "Gamepad" then context.GamepadFamily or "xbox" else "keyboard"
				local icon = (context.Icons or {})[gamepadFamily] or {}
				table.insert(alternates, {
					Image = lookupIcon(icon, binding, bindingName),
					Label = ((context.Labels or {})[gamepadFamily] or {})[bindingName]
						or (dict[gamepadFamily] or {})[bindingName]
						or bindingName,

					ActionLabel = action.Label or actionLabel,
					Binding = binding,
					BindingName = bindingName,
					Gesture = v2.Gesture,
					Action = v2.Action,
				})
			end
		end
	end
	if #alternates == 0 then
		return {
			Label = "[" .. (action.Label or actionLabel) .. ": unbound]",
			ActionLabel = action.Label or actionLabel,
		}
	end
	local clone = table.clone(alternates[1])
	clone.Alternates = alternates
	return clone
end
function ControlProvider.new(context, actions)
	return setmetatable({ _context = context or {}, _actions = actions, _listeners = {} }, ControlProvider)
end
function ControlProvider:Resolve(actionLabel)
	return ControlProvider.ResolveContext(actionLabel, self._context, self._actions)
end
function ControlProvider:Subscribe(key)
	self._listeners[key] = true
	return function()
		self._listeners[key] = nil
	end
end
function ControlProvider:SetContext(context)
	self._context = context
	for k in pairs(table.clone(self._listeners)) do
		if self._listeners[k] then
			k()
		end
	end
end
return ControlProvider