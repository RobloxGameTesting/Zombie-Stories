local FadeGroup = {}

local function captureInstance(instance)
	local v = {}

	if instance:IsA("GuiObject") then
		v.BackgroundTransparency = instance.BackgroundTransparency
	end
	if instance:IsA("TextLabel") or instance:IsA("TextButton") or instance:IsA("TextBox") then
		v.TextTransparency = instance.TextTransparency
		v.TextStrokeTransparency = instance.TextStrokeTransparency
	end
	if instance:IsA("ImageLabel") or instance:IsA("ImageButton") or instance:IsA("ViewportFrame") then
		v.ImageTransparency = instance.ImageTransparency
	end
	if instance:IsA("UIStroke") then
		v.Transparency = instance.Transparency
	end
	if instance:IsA("ScrollingFrame") then
		v.ScrollBarImageTransparency = instance.ScrollBarImageTransparency
	end

	return v
end

function FadeGroup.capture(instance, callback)
	local v = { entries = {} }

	local function visit(instance)
		if callback and callback(instance) then
			return
		end

		table.insert(v.entries, {
			instance = instance,
			properties = captureInstance(instance),
		})
		for _, child in ipairs(instance:GetChildren()) do
			visit(child)
		end
	end

	visit(instance)
	return v
end

function FadeGroup.apply(p, value: number)
	local clamped = math.clamp(value, 0, 1)
	for _, entry in ipairs(p.entries) do
		if entry.instance.Parent then
			local instance = entry.instance
			for k, property in entry.properties do
				instance[k] = property + (1 - property) * clamped
			end
		end
	end
end

function FadeGroup.restore(p)
	FadeGroup.apply(p, 0)
end

return FadeGroup