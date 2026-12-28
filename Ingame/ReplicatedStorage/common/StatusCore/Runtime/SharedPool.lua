local RunService = game:GetService("RunService")

local isServer = RunService:IsServer()

local parent = script.Parent.Parent

local SharedPool = {}

function SharedPool.get(p: string)
	local attribute = parent:GetAttribute("Pool_" .. p)
	return if type(attribute) == "number" then attribute else 0
end

function SharedPool.add(p: string, p2: number, value: number?)
	local v = SharedPool.get(p)
	if not isServer or p2 <= 0 then
		return v
	end
	v = math.min(v + p2, value or math.huge)
	parent:SetAttribute("Pool_" .. p, v)
	return v
end

function SharedPool.spend(p: string, p2: number): number
	local result = SharedPool.get(p)
	if not isServer or p2 <= 0 or result <= 0 then
		return 0
	end
	local min = math.min(p2, result)
	parent:SetAttribute("Pool_" .. p, result - min)
	return min
end

function SharedPool.reset(p: string)
	if isServer then
		parent:SetAttribute("Pool_" .. p, nil)
	end
end

function SharedPool.changed(p: string): RBXScriptSignal
	return parent:GetAttributeChangedSignal("Pool_" .. p)
end

return SharedPool