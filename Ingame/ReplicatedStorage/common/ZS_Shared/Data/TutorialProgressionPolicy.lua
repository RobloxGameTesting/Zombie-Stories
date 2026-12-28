local TutorialProgressionPolicy = {}

function TutorialProgressionPolicy.Resolve(kind: string?)
	local isTutorial = kind == "Tutorial"
	local isTutorialMission = kind == "TutorialMission"
	local isTutorialPlace = isTutorial or isTutorialMission

	return {
		IsTutorial = isTutorial,
		IsTutorialMission = isTutorialMission,
		IsTutorialPlace = isTutorialPlace,
		ClassXpActive = not isTutorial,
		PersistentProgressionActive = not isTutorialPlace,
		QuestSystemActive = not isTutorialPlace,
	}
end

return TutorialProgressionPolicy