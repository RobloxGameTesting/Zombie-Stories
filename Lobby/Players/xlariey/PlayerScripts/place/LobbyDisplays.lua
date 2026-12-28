local LobbyDisplays = {}
local byName = {
	shop = {
		["Axiom AS VAL"] = true,
		["Cybernetic P226"] = true,
		["Harvester HK21"] = true,
		["Krampus Revolver"] = true,
		["Vampire Vityaz"] = true,
	},
	tradingPlaza = { izumiCrate = true },
}
function LobbyDisplays.Update(state, distance)
	local on = distance <= (if state.on then 115 else 95)
	if state.on == on then
		return
	end
	local emitter = state.emitter
	emitter.Enabled = on
	if not on then
		emitter:Clear()
	elseif state.on == false then
		emitter:Emit(math.min(60, math.ceil(state.steady)))
	end
	state.on = on
end

function LobbyDisplays.Start(instance)
	local connections = {}
	local valuesByKey = {}
	local function forget(descendant) -- 1 equivalent call inferred from this helper
		if valuesByKey[descendant] then
			descendant.Enabled = true
			valuesByKey[descendant] = nil
		end
	end
	local function track(emitter)
		if not emitter:IsA("ParticleEmitter") or not emitter.Enabled or emitter.Rate <= 0 or valuesByKey[emitter] then
			return
		end
		local currentEmitter = emitter
		while currentEmitter.Parent and currentEmitter.Parent.Parent ~= instance do
			currentEmitter = currentEmitter.Parent
		end
		local v = currentEmitter.Parent and byName[currentEmitter.Parent.Name]
		if not v or not v[currentEmitter.Name] then
			return
		end
		local basePart = emitter:FindFirstAncestorWhichIsA("BasePart")
		if basePart then
			valuesByKey[emitter] = {
				emitter = emitter,
				part = basePart,
				steady = emitter.Rate * (emitter.Lifetime.Min + emitter.Lifetime.Max) / 2,
			}
		end
	end
	for childName in byName do
		local child = instance:WaitForChild(childName)
		table.insert(connections, child.DescendantAdded:Connect(track))
		table.insert(connections, child.DescendantRemoving:Connect(forget))
		for _, descendant in child:GetDescendants() do
			track(descendant)
		end
	end
	local localPlayer = game:GetService("Players").LocalPlayer
	local thread = task.defer(function()
		while true do
			local currentCamera = workspace.CurrentCamera
			if currentCamera then
				local lobbyDisplayActive, lobbyDisplayTotal, sum = 0, 0, 0
				local position = currentCamera.CFrame.Position
				for _, value in valuesByKey do
					LobbyDisplays.Update(value, (value.part.Position - position).Magnitude)
					lobbyDisplayTotal += 1
					if value.on then
						lobbyDisplayActive += 1
					else
						sum += value.steady
					end
				end
				localPlayer:SetAttribute("LobbyDisplayActive", lobbyDisplayActive)
				localPlayer:SetAttribute("LobbyDisplayTotal", lobbyDisplayTotal)
				localPlayer:SetAttribute("LobbyDisplaySaved", math.round(sum))
			end
			task.wait(0.25)
		end
	end)
	return function()
		task.cancel(thread)
		for _, connection in connections do
			connection:Disconnect()
		end
		for k in valuesByKey do
			forget(k) -- inferred equivalent call
		end
	end
end
return LobbyDisplays