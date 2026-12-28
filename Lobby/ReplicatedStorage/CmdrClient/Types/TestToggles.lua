return function(registry)
	local makeEnumType = registry.Cmdr.Util.MakeEnumType
	registry:RegisterType("difficulty", makeEnumType("Difficulty", { "Easy", "Medium", "Hard", "Nightmare" }))
	registry:RegisterType("onOff", makeEnumType("Toggle", { "on", "off" }))
	registry:RegisterType("tutorialGateAction", makeEnumType("Action", { "on", "off", "status" }))
end