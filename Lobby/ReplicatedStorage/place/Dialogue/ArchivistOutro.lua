local list = {
	"Good luck out there, operative.",
	"Return when you have something new for the archive.",
	"Remember what you read. It may keep you alive.",
	"Until next time, operative.",
}

local random = Random.new()
local maxInteger

local function outroLine(p)
	if p.values.firstVisit then
		return "If that's all, then I will see you another time. Welcome to the Odysseus."
	end

	local integer

	if #list == 1 then
		integer = 1
	elseif maxInteger then
		integer = random:NextInteger(1, #list - 1)
		if integer >= maxInteger then
			integer += 1
		end
	else
		integer = random:NextInteger(1, #list)
	end
	maxInteger = integer
	return list[integer]
end

return {
	id = "ArchivistOutro",
	speaker = "ARCHIVIST",
	root = "root",
	interactRange = 9,
	leaveRange = 15,
	nodes = {
		root = {
			lines = { outroLine },
		},
	},
}