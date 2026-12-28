local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Remotes = {}

local skillTreeRemotes

local function getOrCreateRemote(name: string)
	if not skillTreeRemotes then
		skillTreeRemotes = ReplicatedStorage:FindFirstChild("SkillTreeRemotes")
		if not skillTreeRemotes then
			skillTreeRemotes = Instance.new("Folder")
			skillTreeRemotes.Name = "SkillTreeRemotes"
			skillTreeRemotes.Parent = ReplicatedStorage
		end
	end

	local remote = skillTreeRemotes:FindFirstChild(name)
	if not remote then
		remote = Instance.new("RemoteEvent")
		remote.Name = name
		remote.Parent = skillTreeRemotes
	end
	return remote
end

Remotes.PurchaseSkill = getOrCreateRemote("PurchaseSkill")
Remotes.SkillsUpdated = getOrCreateRemote("SkillsUpdated")
Remotes.RequestSync = getOrCreateRemote("RequestSync")

return Remotes