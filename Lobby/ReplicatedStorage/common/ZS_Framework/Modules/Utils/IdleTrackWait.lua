local IdleTrackWait = { TIMEOUT = 5 }
local assetIdSet = {}

function IdleTrackWait.await(p, options)
	local startTime = os.clock()
	local timeout = options.timeout or IdleTrackWait.TIMEOUT
	while true do
		if options.isCancelled() then
			return "cancelled"
		end
		if p.Length > 0 then
			return "loaded"
		end
		if os.clock() - startTime >= timeout then
			local assetId = options.assetId or "(unknown asset)"
			if not assetIdSet[assetId] then
				assetIdSet[assetId] = true
				warn(
					string.format(
						"[Viewmodel] Idle animation %s for %s did not load within %g s; showing the weapon without its idle pose",
						assetId,
						options.label or "(unknown weapon)",
						timeout
					)
				)
			end
			return "timeout"
		end
		task.wait()
	end
end

function IdleTrackWait.bindLateLoad(instance, callback)
	local lengthChangedConnection
	local function checkLength() -- 1 equivalent call inferred from this helper
		if lengthChangedConnection.Connected and instance.Length > 0 then
			lengthChangedConnection:Disconnect()
			callback()
		end
	end
	lengthChangedConnection = instance:GetPropertyChangedSignal("Length"):Connect(checkLength)
	checkLength() -- inferred equivalent call

	return if lengthChangedConnection.Connected then lengthChangedConnection else nil
end

function IdleTrackWait._resetWarnings()
	table.clear(assetIdSet)
end

return IdleTrackWait