-- 2 of 3 functions are the same as in cmdr 1.12.0 (evaera/Cmdr, MIT) and take their names from there; others: the main chunk

local StarterGui = game:GetService("StarterGui")
local Window = require("./CmdrInterface/Window")

return function(Cmdr)
	Cmdr:HandleEvent("Message", function(text)
		StarterGui:SetCore("ChatMakeSystemMessage", {
			Text = ("[Announcement] %s"):format(text),
			Color = Color3.fromRGB(249, 217, 56),
		})
	end)

	Cmdr:HandleEvent("AddLine", function(...)
		Window:AddLine(...)
	end)
end