local TweenServicePlus = {}

local SyncedTime = require("@self/SyncedTime")

local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")

local wrap = coroutine.wrap

local TweenCommunication = script:WaitForChild("TweenCommunication")

if RunService:IsServer() and not SyncedTime:IsSynced() then
	repeat
		SyncedTime:Sync()
		task.wait(0.5)
	until SyncedTime:IsSynced()
end

local function infoToTable(tweenInfo)
	local tweenInfo2 = ({})
	tweenInfo2.Time = tweenInfo.Time or 1
	tweenInfo2.EasingStyle = tweenInfo.EasingStyle or Enum.EasingStyle.Quad
	tweenInfo2.EasingDirection = tweenInfo.EasingDirection or Enum.EasingDirection.Out
	tweenInfo2.RepeatCount = tweenInfo.RepeatCount or 0
	tweenInfo2.Reverses = tweenInfo.Reverses or false
	tweenInfo2.DelayTime = tweenInfo.DelayTime or 0
	return tweenInfo2
end

local function assign(p, items, value)
	if not p or not items then return end

	for k, item in pairs(items) do
		p[k] = item

		if value then
			print("Set " .. p.Name .. "'s " .. k .. " to " .. tostring(item) .. ".")
		end
	end
end

function TweenServicePlus:Construct(dict, tweenInfo, items, value, value2, value3)
	if not dict then
		warn("This object doesn't exist.")
		return
	end
	if not tweenInfo then
		warn("Please provide some TweenInfo!")
		return
	end
	if not items then
		warn("Please provide some properties to tween to!")
		return
	end

	if value and (not type(value)) == "number" then
		warn("Latency threshold must be a number!")
		return
	end
	if value2 and (not type(value2)) == "boolean" then
		warn("The debugMode parameter must be true or false!")
		return
	end
	if value3 and (not type(value3)) == "boolean" then
		warn("The parameter clientSync must be true or false!")
		return
	end

	if tweenInfo.Reverses then
		for k, _ in pairs(items) do
			(nil)[k] = dict[k]
		end
	end

	value2 = value2 or false
	value3 = value3 or true

	local bindableEvents = {
		Cancelled = true,
		Completed = true,
		Paused = true,
		Resumed = true,
	}

	local events = {}
	events.PlaybackState = Enum.PlaybackState.Begin
	events.TweenId = HttpService:GenerateGUID(false)
	events.IsPaused = false
	events.IsCancelled = false
	events.LastPlay = SyncedTime:GetTime()
	events.TimeElapsed = 0

	local function changeState(playbackState) -- 6 equivalent calls inferred from this helper
		events.PlaybackState = playbackState

		if value2 then
			print("Playback state changed. New playback state:", tostring(playbackState))
		end
	end

	for k, _ in pairs(bindableEvents) do
		bindableEvents[k] = Instance.new("BindableEvent")
		events[k] = bindableEvents[k].Event
	end

	local function fn(duration)
		duration = duration or 0.0333
		local startTime = tick()
		repeat
			task.wait()
			if events.IsPaused == true or events.IsCancelled == true then
				if value2 then
					print("Tween cancelled/paused server-side.")
				end
				return true
			end
		until duration <= tick() - startTime
	end

	local function completionWait(duration) -- 1 equivalent call inferred from this helper
		local thread = wrap(function()
			if events.IsPaused then
				duration -= events.TimeElapsed

				if value2 then
					print("Tween is resuming from a pause. Length:", duration)
				end

				bindableEvents.Resumed:Fire()
				events.IsPaused = false
			end

			if events.IsCancelled then
				events.IsCancelled = false
			end

			if tweenInfo.DelayTime > 0 then
				changeState(Enum.PlaybackState.Delayed) -- inferred equivalent call
				task.wait(tweenInfo.DelayTime)
			end

			events.LastPlay = SyncedTime:GetTime()

			changeState(Enum.PlaybackState.Playing) -- inferred equivalent call
			local result = fn(duration)

			if not result then
				assign(dict, items, value2)

				if not tweenInfo.Reverses then
					changeState(Enum.PlaybackState.Completed) -- inferred equivalent call
					bindableEvents.Completed:Fire()
				elseif tweenInfo.Reverses then
					task.wait(duration)

					if not events.IsPaused then
						assign(dict, nil, value2)
						changeState(Enum.PlaybackState.Completed) -- inferred equivalent call
						bindableEvents.Completed:Fire()
					end
				end
			end
		end)

		thread()
	end

	function events:Play(players, maxDistance, childName, part)
		childName = childName or "HumanoidRootPart"

		if part and (not part:IsA("BasePart") or not part:IsDescendantOf(workspace)) then
			warn("The mainObject must be a BasePart in the workspace.")
			return
		end

		part = part or dict

		if part ~= dict and value2 then
			print("Set the main object to", part.Name)
		end

		if players then
			players = type(players) == "table" and players or { players }

			if maxDistance then
				for _, player in ipairs(players) do
					if player and player:IsA("Player") and player.Character then
						local thread = wrap(function()
							local child = player.Character:FindFirstChild(childName, true)

							if child then
								if value2 then
									print("Found root part of " .. player.Name .. ":", childName)
								end

								local distance = (part.Position - child.Position).magnitude

								if distance <= maxDistance then
									TweenCommunication:FireClient(
										player, dict, infoToTable(tweenInfo), items, SyncedTime:GetTime(),
										events.TweenId, value, value2, nil, value3
									)

									if value2 then
										print(
											"Sent tween data to " .. player.Name .. ". Distance from object:",
											distance
										)
									end
								end
							end
						end)

						thread()
					end
				end
			else
				for _, player in ipairs(players) do
					if player and player:IsA("Player") and player.Character then
						local thread = wrap(function()
							TweenCommunication:FireClient(
								player, dict, infoToTable(tweenInfo), items, SyncedTime:GetTime(), events.TweenId,
								value, value2, nil, value3
							)
						end)

						thread()
					end
				end
			end
		elseif maxDistance then
			for _, player in ipairs(game.Players:GetPlayers()) do
				if player and player:IsA("Player") and player.Character then
					local thread = wrap(function()
						local child = player.Character:FindFirstChild(childName, true)

						if child then
							if value2 then
								print("Found root part of " .. player.Name .. ":", childName)
							end

							local distance = (part.Position - child.Position).magnitude

							if distance <= maxDistance then
								TweenCommunication:FireClient(
									player, dict, infoToTable(tweenInfo), items, SyncedTime:GetTime(), events.TweenId,
									value, value2, nil, value3
								)

								if value2 then
									print("Sent tween data to " .. player.Name .. ". Distance from object:", distance)
								end
							end
						end
					end)

					thread()
				end
			end
		else
			TweenCommunication:FireAllClients(
				dict, infoToTable(tweenInfo), items, SyncedTime:GetTime(), events.TweenId, value, value2, nil, value3
			)
		end

		completionWait(tweenInfo.Time) -- inferred equivalent call
	end

	function events:Cancel(players)
		if players then
			players = type(players) == "table" and players or { players }

			for _, player in ipairs(players) do
				TweenCommunication:FireClient(
					player, nil, nil, nil, SyncedTime:GetTime(), events.TweenId, nil, value2, "Cancel"
				)
			end
		else
			TweenCommunication:FireAllClients(
				nil, nil, nil, SyncedTime:GetTime(), events.TweenId, nil, value2, "Cancel"
			)
		end

		bindableEvents.Cancelled:Fire()
		events.IsCancelled = true
		changeState(Enum.PlaybackState.Cancelled) -- inferred equivalent call
	end

	function events:Pause(players)
		if players then
			players = type(players) == "table" and players or { players }

			for _, player in ipairs(players) do
				TweenCommunication:FireClient(
					player, nil, nil, nil, SyncedTime:GetTime(), events.TweenId, nil, value2, "Pause"
				)
			end
		else
			TweenCommunication:FireAllClients(nil, nil, nil, SyncedTime:GetTime(), events.TweenId, nil, value2, "Pause")
		end

		events.TimeElapsed = SyncedTime:GetTime() - events.LastPlay
		events.LastPlay = SyncedTime:GetTime()

		bindableEvents.Paused:Fire()
		events.IsPaused = true
		changeState(Enum.PlaybackState.Paused) -- inferred equivalent call
	end

	return events
end

if RunService:IsClient() then
	local localPlayer = game.Players.LocalPlayer

	local tweens = {}

	TweenCommunication.OnClientEvent:Connect(function(instance, tweenInfo, goal, p, key, value, flag, kind, flag2)
		if kind then
			local tween = tweens[key]

			if not tween then
				if kind ~= "Cancel" then
					warn("The tween you tried to modify does not exist.")
				end
				return
			end

			if kind == "Cancel" then
				tween:Cancel()

				if flag then
					local difference = SyncedTime:GetTime() - p
					print("Cancelled a tween. Latency:", difference)
				end

				return
			end
			if kind == "Pause" then
				tween:Pause()

				if flag then
					local difference = SyncedTime:GetTime() - p
					print("Paused a tween. Latency:", difference)
				end

				return
			end
		end

		local difference = SyncedTime:GetTime() - p

		local duration = flag2 and tweenInfo.Time - difference or tweenInfo.Time

		if flag then
			print(
				"Approximate latency for " .. localPlayer.Name .. ": " .. difference
					.. " seconds. \n New tween time: " .. duration .. " seconds"
			)
		end

		value = value or 0

		if value < duration and instance and goal and key then
			local tweenInfo2 = TweenInfo.new(
				duration, tweenInfo.EasingStyle, tweenInfo.EasingDirection, tweenInfo.RepeatCount, tweenInfo.Reverses,
				tweenInfo.DelayTime
			)

			local thread = wrap(function()
				if not tweens[key] then
					tweens[key] = TweenService:Create(instance, tweenInfo2, goal)
				end

				tweens[key]:Play()
				tweens[key].Completed:Wait()
				tweens[key] = nil
			end)

			thread()

			if flag then
				local thread2 = wrap(function()
					print("Currently tweening properties of " .. instance.Name .. ":")

					for k, v in pairs(goal) do
						print(k .. " to " .. tostring(v))
					end
				end)

				thread2()
			end
		end
	end)
end

return TweenServicePlus