local TooltipGate = {}

local set = {}
local count = 0
local currentHide

function TooltipGate.SetHide(hide)
	currentHide = hide
	if count > 0 and currentHide then
		currentHide()
	end
end

function TooltipGate.Hide()
	if currentHide then
		currentHide()
	end
end

function TooltipGate.IsSuppressed(): boolean
	return count > 0
end

function TooltipGate.Push(key)
	if set[key] then
		return
	end
	set[key] = true
	count += 1
	if count == 1 and currentHide then
		local success, result = pcall(currentHide)
		if not success then
			warn("TooltipGate hide failed: " .. tostring(result))
		end
	end
end

function TooltipGate.Pop(key)
	if not set[key] then
		return
	end
	set[key] = nil
	count -= 1
end

function TooltipGate._Reset()
	table.clear(set)
	count = 0
	currentHide = nil
end

return TooltipGate