local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Fusion = require(ReplicatedStorage.Packages.Fusion)
local lockvalue = require(script.Parent.utils["lock-value"])
local usecamera = require(script.Parent["use-camera"])

local scope = Fusion.scoped(Fusion)

local state = usecamera()
local value = scope:Value(Vector2.zero)

onViewportChanged = nil

local function setupHook()
	local currentState = scope.peek(state)
	if onViewportChanged then
		onViewportChanged:Disconnect()
	end
	onViewportChanged = currentState:GetPropertyChangedSignal("ViewportSize"):Connect(function()
		value:set(currentState.ViewportSize)
	end)
	value:set(currentState.ViewportSize)
end

setupHook()
scope:Observer(state):onChange(setupHook)

return function()
	return value
end