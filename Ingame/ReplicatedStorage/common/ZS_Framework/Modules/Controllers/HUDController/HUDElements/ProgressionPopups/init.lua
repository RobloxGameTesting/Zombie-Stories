local redEvents = game.ReplicatedStorage.common.RedEvents
local TweenService = game:GetService("TweenService")

local Earnings = script.UI.Earnings
local earnings = Earnings.Earnings
local Items = Earnings.Items
local Template = Items.Template

local LevelUp = script.UI.LevelUp
local ClipFrame = LevelUp.ClipFrame
local ContentFrame = ClipFrame.ContentFrame

local WeaponUp = script.UI.WeaponUp
local clipFrame = WeaponUp.ClipFrame
local contentFrame = clipFrame.ContentFrame

local common = game.ReplicatedStorage.common
local Values = workspace:FindFirstChild("Values")
local isDoubleXP = Values and Values:FindFirstChild("IsDoubleXP")
local isWeekend = Values and Values:FindFirstChild("IsWeekend")
local stackableDoubleXP = Values and Values:FindFirstChild("StackableDoubleXP")

require(game.ReplicatedStorage.common:WaitForChild("HUDService"))
local ItemData = require(common.ItemData)

local ProgressionEvent = require(redEvents.General.ProgressionEvent)
local list = {}
local list2 = {}
local list3 = {}
local flag = false
local images = {
	Assault = "rbxassetid://4458718282",
	Medic = "rbxassetid://2706886795",
	Support = "rbxassetid://2706886028",
	Sniper = "rbxassetid://4458692655",
}
local count = 0
local v, sum, currentValue

Earnings.Parent = game.Players.LocalPlayer.PlayerGui
LevelUp.Parent = game.Players.LocalPlayer.PlayerGui
WeaponUp.Parent = game.Players.LocalPlayer.PlayerGui

local ProgressionPopups = {}
ProgressionPopups.IsShowing = true

function ProgressionPopups:Show()
	ProgressionPopups.IsShowing = true
	Earnings.Enabled = true
	LevelUp.Enabled = true
	WeaponUp.Enabled = true
end

function ProgressionPopups:Hide()
	ProgressionPopups.IsShowing = false
	Earnings.Enabled = false
	LevelUp.Enabled = false
	WeaponUp.Enabled = false
end

ProgressionEvent:SetClientListener(function(data)
	if data.Type then
		if data.Type == "LevelUpClass" then
			table.insert(list, {
				Class = data.Class,
				Level = data.Level,
				ZBucks = data.ZBucks,
			})
			runQueue()
		elseif data.Type == "LevelUpWeapon" then
			table.insert(list2, {
				WeaponID = data.ID,
				Level = data.Level,
			})
			runQueue()
		elseif data.Type == "UnlockedWeapon" then
			table.insert(list3, { WeaponID = data.ID })
			runQueue()
		elseif data.Type == "XPEarned" then
			local text = "XP"
			if isDoubleXP and isDoubleXP.Value then
				if stackableDoubleXP and stackableDoubleXP.Value and isWeekend and isWeekend.Value then
					text = "XP (x4)"
				else
					text = "XP (x2)"
				end
			end

			if not sum then
				sum = 0
			end
			sum += data.AddedXP

			earnings.XP.Text = ("+%d %s"):format(sum, text)
			earnings:TweenSize(UDim2.new(0.35, 0, 0.05, 0), "Out", "Quad", 0.25, true)

			local rounded = math.floor(tick() * 1000)
			currentValue = rounded
			task.wait(3)
			if currentValue == rounded then
				v, sum = nil, nil
				earnings:TweenSize(UDim2.new(0, 0, 0.05, 0), "Out", "Quad", 0.25, true)
			end
		elseif data.Type == "AddXPItem" then
			count += 1
			local clone = Template:Clone()
			clone.LayoutOrder = -count
			clone:WaitForChild("Reason").Text = data.Reason
			if data.Color then
				clone.Reason.TextColor3 = data.Color
			end
			clone.Parent = Items
			clone.Visible = true
			clone.Reason:TweenPosition(UDim2.new(0, 0, 0, 0), "Out", "Quad", 0.25, true)
			task.wait(3)
			clone.Reason:TweenPosition(UDim2.new(0, 0, 1, 0), "Out", "Quad", 0.25, true)
			task.wait(0.25)
			clone:Destroy()
		end
	end
end)

function runQueue()
	if not flag then
		flag = true

		repeat
			if #list > 0 then
				script.LevelUp:Play()
				local item = list[1]
				ContentFrame.ClassIcon.Image = images[item.Class]
				ContentFrame.Class.Text = ("%s LEVEL %d!"):format(string.upper(item.Class), item.Level)
				ContentFrame.ZB.Text = ("+ %d Z$"):format(item.ZBucks)
				ClipFrame:TweenSize(UDim2.new(0.7, 0, 0.14, 0), "Out", "Quad", 0.2, true)
				task.wait(3)
				ClipFrame:TweenSize(UDim2.new(0.7, 0, 0, 0), "Out", "Quad", 0.2, true)
				task.wait(0.25)
				table.remove(list, 1)
			end

			if #list3 > 0 then
				script.LevelUp:Play()
				local item = list3[1]
				local name = ItemData.List[item.WeaponID].Name
				local image = "rbxgameasset://Images/" .. name
				contentFrame.WeaponImage.ImageLabel.Image = image
				contentFrame.LevelLabel.Text = ("%s UNLOCKED!"):format(string.upper(name))
				clipFrame:TweenSize(UDim2.new(0.6, 0, 0.12, 0), "Out", "Quad", 0.2, true)
				task.wait(3)
				clipFrame:TweenSize(UDim2.new(0.6, 0, 0, 0), "Out", "Quad", 0.2, true)
				task.wait(0.25)
				table.remove(list3, 1)
			end

			if #list2 > 0 then
				script.LevelUp:Play()
				local item = list2[1]
				local name = ItemData.List[item.WeaponID].Name
				local image = "rbxgameasset://Images/" .. name
				contentFrame.WeaponImage.ImageLabel.Image = image
				contentFrame.LevelLabel.Text = ("%s LEVEL %d!"):format(string.upper(name), item.Level)
				clipFrame:TweenSize(UDim2.new(0.6, 0, 0.12, 0), "Out", "Quad", 0.2, true)
				task.wait(3)
				clipFrame:TweenSize(UDim2.new(0.6, 0, 0, 0), "Out", "Quad", 0.2, true)
				task.wait(0.25)
				table.remove(list2, 1)
			end
		until #list == 0 and #list3 == 0 and #list2 == 0
		flag = false
	end
end

return ProgressionPopups