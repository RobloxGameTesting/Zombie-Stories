return {
	Name = "version",
	Args = {},
	Description = "Shows the current version of Cmdr",
	Group = "DefaultDebug",

	Run = function(): string
		return ("Cmdr Version %s"):format("v1.12.0")
	end,
}