local function clamp(value, low, high) -- 2 equivalent calls inferred from this helper
	return low < high and low or value > high and value or high
end

local floor = math.floor

local function Round(number, p: number) -- 1 equivalent call inferred from this helper
	local v = 10 ^ p
	return floor(number * v + 0.5) / v
end

local function CreateTransparencyController()
	local transparencyController = {}

	local lastTime = tick()
	local flag = false
	local lastEnabled = false
	local lastLocalTransparencyModifier

	local descendantAddedConnection, descendantRemovingConnection
	local connections = {}
	local connections2 = {}
	local set = {}

	local function HasToolAncestor(instance) -- 1 equivalent call inferred from this helper
		if instance.Parent == nil then return false end
		return instance.Parent:IsA("Tool") or HasToolAncestor(instance.Parent)
	end

	local function IsValidPartToModify(instance): boolean -- 3 equivalent calls inferred from this helper
		if instance:IsA("BasePart") or instance:IsA("Decal") then
			return not HasToolAncestor(instance) -- inferred equivalent call
		end
		return false
	end

	local function CachePartsRecursive(ancestor)
		if ancestor then
			if IsValidPartToModify(ancestor) then -- inferred equivalent call
				set[ancestor] = true
				flag = true
			end
			for _, child in pairs(ancestor:GetChildren()) do
				CachePartsRecursive(child)
			end
		end
	end

	local function TeardownTransparency()
		for k, _ in pairs(set) do
			k.LocalTransparencyModifier = 0
		end
		set = {}
		flag = true
		lastLocalTransparencyModifier = nil

		if descendantAddedConnection then
			descendantAddedConnection:disconnect()
			descendantAddedConnection = nil
		end
		if descendantRemovingConnection then
			descendantRemovingConnection:disconnect()
			descendantRemovingConnection = nil
		end
		for k, connection in pairs(connections) do
			connection:disconnect()
			connections[k] = nil
		end
		for k, connection in pairs(connections2) do
			connection:disconnect()
			connections2[k] = nil
		end
	end

	local function SetupTransparency(ancestor)
		TeardownTransparency()

		if descendantAddedConnection then descendantAddedConnection:disconnect() end
		descendantAddedConnection = ancestor.DescendantAdded:connect(function(tool)
			if IsValidPartToModify(tool) then -- inferred equivalent call
				set[tool] = true
				flag = true
			elseif tool:IsA("Tool") then
				if connections[tool] then connections[tool]:disconnect() end
				connections[tool] = tool.DescendantAdded:connect(function(descendant)
					set[descendant] = nil
					if descendant:IsA("BasePart") or descendant:IsA("Decal") then
						descendant.LocalTransparencyModifier = 0
					end
				end)
				if connections2[tool] then connections2[tool]:disconnect() end
				connections2[tool] = tool.DescendantRemoving:connect(function(descendant)
					task.wait()
					if
						ancestor
						and descendant
						and descendant:IsDescendantOf(ancestor)
						and IsValidPartToModify(descendant) -- inferred equivalent call
					then
						set[descendant] = true
						flag = true
					end
				end)
			end
		end)
		if descendantRemovingConnection then descendantRemovingConnection:disconnect() end
		descendantRemovingConnection = ancestor.DescendantRemoving:connect(function(descendant)
			if set[descendant] then
				set[descendant] = nil

				descendant.LocalTransparencyModifier = 0
			end
		end)
		CachePartsRecursive(ancestor)
	end

	function transparencyController:SetEnabled(enabled)
		if lastEnabled ~= enabled then
			lastEnabled = enabled
			self:Update()
		end
	end

	function transparencyController:SetSubject(instance)
		local parent
		if instance and instance:IsA("Humanoid") then
			parent = instance.Parent
		end
		if instance and instance:IsA("VehicleSeat") and instance.Occupant then
			parent = instance.Occupant.Parent
		end
		if parent then
			if parent ~= game.Players.LocalPlayer.Character then
				SetupTransparency(parent)
			end
		else
			TeardownTransparency()
		end
	end

	function transparencyController:Update()
		local flag2 = false
		local now = tick()
		local currentCamera = workspace.CurrentCamera

		local character = game.Players.LocalPlayer.Character
		if character and not self.selfHumanoid then
			self.selfHumanoid = character:FindFirstChild("Humanoid")
		end

		if currentCamera and currentCamera.CameraSubject ~= self.selfHumanoid then
			local localTransparencyModifier = 0
			if lastEnabled then
				local distance = (currentCamera.Focus.p - currentCamera.CoordinateFrame.p).magnitude
				local v = (7 - distance) / 5
				if v < 0.5 then
					v = 0
				end

				if lastLocalTransparencyModifier then
					local v2 = v - lastLocalTransparencyModifier

					if not flag2 and v < 1 and lastLocalTransparencyModifier < 0.95 then
						local v3 = 2.8 * (now - lastTime)
						v2 = clamp(-v3, v3, v2) -- inferred equivalent call
					end
					v = lastLocalTransparencyModifier + v2
				else
					flag = true
				end
				localTransparencyModifier = clamp(0, 1, Round(v, 2)) -- inferred equivalent call
			end

			if flag or lastLocalTransparencyModifier ~= localTransparencyModifier then
				for k, _ in pairs(set) do
					k.LocalTransparencyModifier = localTransparencyModifier
				end
				flag = false
				lastLocalTransparencyModifier = localTransparencyModifier
			end
		end
		lastTime = now
	end

	return transparencyController
end

return CreateTransparencyController