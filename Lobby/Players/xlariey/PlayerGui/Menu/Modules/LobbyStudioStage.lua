local functions = {}

function functions.ChristmasEvent(p)
	p.Open("Roll", { Preview = true })
end

function functions.ChristmasChallenges(p)
	p.Open("Challenges", { Preview = true })
end

local LobbyStudioStage = {}

function LobbyStudioStage.StageName()
	return workspace:GetAttribute("LobbyStudioStage") or "none"
end

function LobbyStudioStage.Select(isStudio, gameId, value: string?)
	if isStudio and gameId == 0 then
		return functions[value or "none"]
	end
	return nil
end

function LobbyStudioStage.Current()
	return LobbyStudioStage.Select(game:GetService("RunService"):IsStudio(), game.GameId, LobbyStudioStage.StageName())
end

return LobbyStudioStage