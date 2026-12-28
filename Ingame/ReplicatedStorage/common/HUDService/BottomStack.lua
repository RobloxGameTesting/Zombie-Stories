local BottomStack = {}

BottomStack.Layers = {
	Hotbar = 100,
	Rail = 200,
	Dialogue = 300,
}

local states = {}
local i = 0
local debounce = false
local viewportSizeChangedConnection

local function viewportHeight() -- 1 equivalent call inferred from this helper
	local currentCamera = workspace.CurrentCamera
	return if currentCamera then currentCamera.ViewportSize.Y else 0
end

local function gap(): number -- 1 equivalent call inferred from this helper
	return math.max(8, viewportHeight() * 0.012) -- inferred equivalent call
end

local function queueLayout() -- 5 equivalent calls inferred from this helper
	if debounce then
		return
	end
	debounce = true
	task.defer(function()
		debounce = false

		local layerSet = {}
		for _, state in pairs(states) do
			if not layerSet[state.layer] then
				layerSet[state.layer] = true
			end
		end

		local keys = {}
		for key in pairs(layerSet) do
			table.insert(keys, key)
		end
		table.sort(keys)

		local maxValue = 0
		for _, key in ipairs(keys) do
			local maxValue2 = 0
			for _, state in pairs(states) do
				if state.layer == key then
					local bottom = math.max(0, state.bottom())
					local clamped = math.max(0, maxValue + gap() - bottom) -- inferred equivalent call
					state.apply(clamped, not state.needsInitialApply)
					state.needsInitialApply = false
					if state.occupying then
						maxValue2 = math.max(maxValue2, state.reserve() + clamped)
					end
				end
			end
			maxValue = math.max(maxValue, maxValue2)
		end
	end)
end

local function watchCamera() -- 1 equivalent call inferred from this helper
	if viewportSizeChangedConnection then
		viewportSizeChangedConnection:Disconnect()
		viewportSizeChangedConnection = nil
	end
	local currentCamera = workspace.CurrentCamera
	if currentCamera then
		viewportSizeChangedConnection = currentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(queueLayout)
	end
	queueLayout() -- inferred equivalent call
end

workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(watchCamera)
watchCamera() -- inferred equivalent call

function BottomStack.Register(props)
	assert(type(props) == "table", "BottomStack.Register expects a config table")
	assert(type(props.Layer) == "number", "BottomStack.Register requires Layer")
	assert(type(props.Reserve) == "function", "BottomStack.Register requires Reserve")
	assert(type(props.Bottom) == "function", "BottomStack.Register requires Bottom")
	assert(type(props.Apply) == "function", "BottomStack.Register requires Apply")

	i += 1
	local state = {
		name = props.Name or "BottomStack_" .. i,
		layer = props.Layer,
		reserve = props.Reserve,
		bottom = props.Bottom,
		apply = props.Apply,
		occupying = false,
		needsInitialApply = true,
	}
	states[i] = state
	local currentIndex = i
	queueLayout() -- inferred equivalent call

	local functions = {}
	function functions:SetOccupying(occupying)
		if states[currentIndex] and state.occupying ~= (occupying == true) then
			state.occupying = occupying == true
			queueLayout() -- inferred equivalent call
		end
	end

	function functions:Invalidate()
		if states[currentIndex] then
			queueLayout() -- inferred equivalent call
		end
	end

	function functions:Destroy()
		if states[currentIndex] then
			states[currentIndex] = nil
			queueLayout() -- inferred equivalent call
		end
	end

	return functions
end

return BottomStack