local loaded = require(game:GetService("ServerScriptService"):FindFirstChild("LoaderUtils", true).Parent).load(script)

local Maid = loaded("Maid")
local SoftShutdownTranslator = loaded("SoftShutdownTranslator")
local SoftShutdownUI = loaded("SoftShutdownUI")
local ServiceBag = loaded("ServiceBag")

return function(parent)
	local maid = Maid.new()
	local serviceBag = ServiceBag.new()
	maid:GiveTask(serviceBag)

	local service = serviceBag:GetService(SoftShutdownTranslator)

	local softShutdownUI = SoftShutdownUI.new()
	maid:GiveTask(softShutdownUI)

	maid:GivePromise(service:PromiseFormatByKey("shutdown.lobby.title")):Then(function(title)
		softShutdownUI:SetTitle(title)
	end)

	maid:GivePromise(service:PromiseFormatByKey("shutdown.lobby.subtitle")):Then(function(subtitle)
		softShutdownUI:SetSubtitle(subtitle)
	end)

	softShutdownUI:Show()

	softShutdownUI.Gui.Parent = parent

	return function()
		maid:DoCleaning()
	end
end