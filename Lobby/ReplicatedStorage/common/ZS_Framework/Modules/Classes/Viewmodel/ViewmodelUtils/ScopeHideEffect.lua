local partsByParent = {}
local clonesByParent = {}
local parents = {}

local ScopeHideEffect = {}

function easeInQuart(position: number): number
	return position * position * position * position
end

local function initialize(parent)
	local parts = {}
	partsByParent[parent] = parts

	local clones = {}
	clonesByParent[parent] = clones
	local glassParts = Instance.new("Folder")
	glassParts.Name = "GlassParts"
	glassParts.Parent = parent

	for _, part0 in parent:QueryDescendants("BasePart[$HideScope]") do
		table.insert(parts, part0)
		part0:SetAttribute("OriginalTransparency", part0.Transparency)

		if part0.Material ~= Enum.Material.Glass and not part0:GetAttribute("NoGlass") then
			local clone = part0:Clone()
			clone.Material = "Glass"
			clone.Transparency *= 0.5
			clone:SetAttribute("OriginalTransparency", clone.Transparency)
			table.insert(clones, clone)

			local weld = Instance.new("Weld")
			weld.Part0 = part0
			weld.Part1 = clone
			weld.Parent = clone
			clone.Parent = glassParts
		end
	end

	for _, part in parent:QueryDescendants("Texture") do
		local parent2 = part.Parent
		if parent2:GetAttribute("HideScope") then
			part:SetAttribute("OriginalTransparency", part.Transparency)
			table.insert(parts, part)
		end
	end
end

local function setPartVisible(part, partVisible: boolean) -- 2 equivalent calls inferred from this helper
	if not partVisible and part.Parent ~= nil then
		parents[part] = part.Parent
		part.Parent = nil
	elseif partVisible and part.Parent == nil then
		part.Parent = parents[part]
	end
end

local function correctGlassVisibility(p) -- 2 equivalent calls inferred from this helper
	setPartVisible(p, p.Transparency ~= 1) -- inferred equivalent call
end

function ScopeHideEffect:Update(parent, p)
	if not partsByParent[parent] then
		initialize(parent)
	end

	local part = partsByParent[parent]
	local clone = clonesByParent[parent]

	local result = easeInQuart(p.Position)
	local v = math.min(result, 0.5) * 2
	for _, part2 in part do
		local originalTransparency = part2:GetAttribute("OriginalTransparency") or 0
		part2.Transparency = originalTransparency + (1 - originalTransparency) * v
		if part2:IsA("BasePart") and part2.Material == Enum.Material.Glass then
			correctGlassVisibility(part2) -- inferred equivalent call
		end
	end

	local clamped = math.min(math.max(result - 0.45, 0) * 2, 1)
	for _, instance in clone do
		local originalTransparency = instance:GetAttribute("OriginalTransparency")
		instance.Transparency = originalTransparency + (1 - originalTransparency) * clamped
		if clamped == 0 then
			setPartVisible(instance) -- inferred equivalent call
		else
			correctGlassVisibility(instance) -- inferred equivalent call
		end
	end
end

return ScopeHideEffect