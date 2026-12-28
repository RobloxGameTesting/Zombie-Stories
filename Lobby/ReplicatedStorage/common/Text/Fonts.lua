local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")

local Fonts = {}

for _, moduleScript in CollectionService:GetTagged("Fonts") do
	if moduleScript:IsA("ModuleScript") then
		local fullName = moduleScript:GetFullName()

		local module = require(moduleScript)

		if type(module) ~= "table" then
			warn("'" .. fullName .. "' font data is not a table.")
		elseif not next(module) then
			warn("'" .. fullName .. "' font data table is empty.")
		else
			local localPlayer = Players.LocalPlayer
			local fn
			if localPlayer then
				local screenGui = Instance.new("ScreenGui")
				screenGui.Parent = localPlayer.PlayerGui

				local count = 0
				fn = function(image)
					count += 1

					local imageLabel = Instance.new("ImageLabel")
					imageLabel.Size = UDim2.fromOffset(1, 1)
					imageLabel.BackgroundTransparency = 1
					imageLabel.ImageTransparency = 0.999
					imageLabel.ResampleMode = Enum.ResamplerMode.Pixelated
					imageLabel.Image = "rbxassetid://" .. tostring(image)
					imageLabel.Parent = screenGui

					coroutine.resume(coroutine.create(function()
						while true do
							task.wait()
							if imageLabel.IsLoaded then
								if count == 1 then
									screenGui:Destroy()
								else
									count -= 1
								end
								return
							end
						end
					end))
				end
			end

			local function handleCharacters(characters, size)
				local v = 1 / size

				for k, character in characters do
					if type(k) ~= "string" then return end
					if type(character) ~= "table" then return end
					if type(character[1]) ~= "number" then return end
					if type(character[2]) ~= "number" then return end
					if typeof(character[3]) ~= "Vector2" then return end
					if type(character[4]) ~= "number" then return end
					if type(character[5]) ~= "number" then return end
					if type(character[6]) ~= "number" then return end

					character[4] *= v
					character[5] *= v
					character[6] *= v
				end

				return true
			end

			local list = {}
			local list2 = {}

			local fn2

			local function handleTable(p, data, p2)
				if data.Image or data.Size or data.Characters then
					if type(data.Image) ~= "number" then
						warn("Missing an image ID in '" .. p2 .. "'")
						table.insert(list, p)
						return
					end
					if type(data.Size) ~= "number" then
						warn("Missing a size in '" .. p2 .. "'")
						table.insert(list, p)
						return
					end
					if type(data.Characters) ~= "table" then
						warn("Missing characters in '" .. p2 .. "'")
						table.insert(list, p)
						return
					end
					if not handleCharacters(data.Characters, data.Size) then
						warn("Invalid characters in '" .. p2 .. "'")
						table.insert(list, p)
						return
					end

					table.insert(list2, p)

					Fonts[data] = true

					if localPlayer then
						fn(data.Image)
					end
				else
					fn2(data, p2)
					table.freeze(data)
				end
			end
			fn2 = function(items, p)
				for k, item in items do
					if type(item) ~= "table" then
						table.insert(list, k)
					else
						handleTable(k, item, p .. "." .. k)
					end
				end

				for k, item in list do
					items[item] = nil
					list[k] = nil
				end
				for k, item in list2 do
					table.freeze(items[item])
					list2[k] = nil
				end
			end

			handleTable("", module, fullName)
			if #list2 > 0 then table.freeze(module) end
		end
	end
end

return Fonts