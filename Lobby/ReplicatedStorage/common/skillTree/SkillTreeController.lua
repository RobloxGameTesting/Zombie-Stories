local UserInputService = game:GetService("UserInputService")

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Packages = ReplicatedStorage.Packages
local Fusion = require(Packages.Fusion)

local SkillTreeRenderer = require("./SkillTreeRenderer")
local SkillTreeCamera = require("./SkillTreeCamera")

local SkillTreeController = {}
SkillTreeController.__index = SkillTreeController

function SkillTreeController.new(renderer, camera)
	local self = setmetatable({}, SkillTreeController)

	self.renderer = renderer
	self.camera = camera
	self.selectedSkillId = nil
	self.isAnimating = false
	self.animatingSkillId = nil
	self.currentAnimationId = 0
	self.connections = {}
	self.onBuyCallback = nil

	self.scope = Fusion.scoped(Fusion)
	self.selectedSkillValue = self.scope:Value(nil)

	function renderer.onSkillClicked(selectedSkillId: string)
		self:onSkillClicked(selectedSkillId)
	end

	self:setupClickAwayDetection()

	return self
end

function SkillTreeController:onSkillClicked(selectedSkillId: string)
	self.renderer:clearHoverStates()

	if self.animatingSkillId == selectedSkillId then
		return
	end

	if self.selectedSkillId == selectedSkillId then
		self:deselectSkill()
		return
	end

	local selectedSkillId2 = self.selectedSkillId or self.animatingSkillId
	if selectedSkillId2 then
		self:resetCardInstant(selectedSkillId2)
	end

	self:selectSkill(selectedSkillId)
end

function SkillTreeController:selectSkill(selectedSkillId: string)
	self.selectedSkillId = selectedSkillId
	self.selectedSkillValue:set(selectedSkillId)

	self.renderer:setSkillSelected(selectedSkillId, true)

	self.renderer:setSkillTierAlwaysOnTop(selectedSkillId, false)

	self:tweenCameraToSkill(selectedSkillId)

	self:flipCard(selectedSkillId, true)
end

function SkillTreeController:resetCardInstant(selectedSkillId: string)
	local square = self.renderer:getSquare(selectedSkillId)
	if not square then
		return
	end

	self.currentAnimationId += 1
	self.isAnimating = false
	if self.animatingSkillId == selectedSkillId then
		self.animatingSkillId = nil
	end

	self.renderer:setSkillShowDescription(selectedSkillId, false)
	self.renderer:setSkillSelected(selectedSkillId, false)

	self.renderer:setSkillTierAlwaysOnTop(selectedSkillId, true)

	local skillWorldPosition = SkillTreeCamera.getSkillWorldPosition(selectedSkillId)
	if skillWorldPosition then
		square:PivotTo(CFrame.new(skillWorldPosition))
	end
end

function SkillTreeController:deselectSkill(callback)
	self.renderer:clearHoverStates()
	if not self.selectedSkillId then
		if callback then
			callback()
		end
		return
	end

	local selectedSkillId = self.selectedSkillId
	self.selectedSkillId = nil
	self.selectedSkillValue:set(nil)

	self.renderer:setSkillSelected(selectedSkillId, false)

	self.renderer:setSkillTierAlwaysOnTop(selectedSkillId, true)

	self:flipCard(selectedSkillId, false, callback)
end

function SkillTreeController:tweenCameraToSkill(selectedSkillId: string)
	local skillWorldPosition = SkillTreeCamera.getSkillWorldPosition(selectedSkillId)
	if not skillWorldPosition then
		return
	end

	local targetPosition = self.camera.targetPosition
	local vector3 = Vector3.new(skillWorldPosition.X, targetPosition.Y, skillWorldPosition.Z)
	local elapsed = 0

	task.spawn(function()
		while elapsed < 0.3 do
			local dt = task.wait()
			elapsed += dt
			local progress = math.min(elapsed / 0.3, 1)

			local alpha = 1 - (1 - progress) ^ 2

			self.camera.targetPosition = targetPosition:Lerp(vector3, alpha)
		end
	end)
end

function SkillTreeController:flipCard(animatingSkillId: string, flag: boolean, callback)
	local square = self.renderer:getSquare(animatingSkillId)
	if not square then
		if callback then
			callback()
		end
		return
	end

	self.currentAnimationId += 1
	local currentAnimationId = self.currentAnimationId

	self.isAnimating = true
	self.animatingSkillId = animatingSkillId

	local skillWorldPosition = SkillTreeCamera.getSkillWorldPosition(animatingSkillId)
	local cframe = skillWorldPosition and CFrame.new(skillWorldPosition) or square:GetPivot()
	square:PivotTo(cframe)

	local flag2 = false

	local elapsed = 0

	task.spawn(function()
		while elapsed < 0.4 do
			local dt = task.wait()

			if self.currentAnimationId ~= currentAnimationId then
				return
			end

			elapsed += dt
			local progress = math.min(elapsed / 0.4, 1)

			local v = (if progress < 0.5 then progress * 2 * progress else 1 - (progress * -2 + 2) ^ 2 / 2)
				* (2 * math.pi)

			local cframe2 = CFrame.fromAxisAngle(Vector3.xAxis, v)
			square:PivotTo(cframe * cframe2)

			if not flag2 and elapsed >= 0.2 then
				flag2 = true
				self.renderer:setSkillShowDescription(animatingSkillId, flag)
			end
		end

		if self.currentAnimationId ~= currentAnimationId then
			return
		end

		square:PivotTo(cframe)
		self.renderer:setSkillShowDescription(animatingSkillId, flag)

		self.isAnimating = false
		self.animatingSkillId = nil

		if callback then
			callback()
		end
	end)
end

function SkillTreeController:setupClickAwayDetection()
	local inputBeganConnection = UserInputService.InputBegan:Connect(function(input, gameProcessed)
		if input.UserInputType ~= Enum.UserInputType.MouseButton1 then
			return
		end

		if gameProcessed then
			return
		end

		if self.selectedSkillId and not self.isAnimating then
			self:deselectSkill()
		end
	end)

	table.insert(self.connections, inputBeganConnection)
end

function SkillTreeController:getSelectedSkill()
	return self.selectedSkillId
end

function SkillTreeController:isFlipping()
	return self.isAnimating
end

function SkillTreeController:getScope()
	return self.scope
end

function SkillTreeController:getSelectedSkillValue()
	return self.selectedSkillValue
end

function SkillTreeController:getSelectedSkillRankComputed()
	return self.scope:Computed(function(use)
		local selectedSkillValue = use(self.selectedSkillValue)
		if not selectedSkillValue then
			return 0
		end

		local skillState = self.renderer:getSkillState(selectedSkillValue)
		if not skillState then
			return 0
		end

		return use(skillState.currentRank)
	end)
end

function SkillTreeController:setOnBuyCallback(onBuyCallback)
	self.onBuyCallback = onBuyCallback
end

function SkillTreeController:handleBuy()
	if self.selectedSkillId and self.onBuyCallback then
		self.onBuyCallback(self.selectedSkillId)
	end
end

function SkillTreeController:handleExit()
	self:deselectSkill()
end

function SkillTreeController:destroy()
	for _, connection in self.connections do
		connection:Disconnect()
	end
	self.connections = {}
	self.renderer.onSkillClicked = nil
	self.scope:doCleanup()
end

return SkillTreeController