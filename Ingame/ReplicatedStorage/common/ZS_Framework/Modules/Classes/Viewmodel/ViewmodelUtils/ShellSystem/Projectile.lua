local RunService = game:GetService("RunService")

local Projectile = {}
Projectile.__index = Projectile

function Projectile.new(instance, collisionIgnoreList, parameters)
	local self = setmetatable({}, Projectile)

	self.Instance = instance
	self.Velocity = parameters and parameters.Velocity
	self.AngularDisplacement = 0
	self.CollisionIgnoreList = collisionIgnoreList or {}
	self.Parameters = parameters or {}

	table.insert(self.CollisionIgnoreList, instance)

	RunService.Heartbeat:Connect(function(dt: number) self:step(dt) end)

	return self
end

function Projectile:reflect(normal: Vector3)
	local direction = self.Parameters.Direction

	self.Velocity /= 2

	return direction - 2 * direction:Dot(normal) * normal
end

function Projectile:detectCollision(dt: number)
	local raycastParams = RaycastParams.new()
	raycastParams.FilterDescendantsInstances = self.CollisionIgnoreList
	raycastParams.FilterType = Enum.RaycastFilterType.Blacklist

	local raycastResult = workspace:Raycast(
		self.Instance.Position + self.Parameters.Direction * self.Instance.Size.Y / 2,
		self.Parameters.Direction * self.Velocity * dt,
		raycastParams
	)

	if not raycastResult then
		raycastResult = workspace:Raycast(
			self.Instance.Position,
			Vector3.new(0, -self.Instance.Size.Y / 2, 0),
			raycastParams
		)
	end

	if raycastResult and raycastResult.Instance then
		return raycastResult.Instance, raycastResult.Position, raycastResult.Normal
	end
end

function Projectile:applyGravity(dt: number)
	local product = self.Parameters.Mass * workspace.Gravity * self.Parameters.GravityRate * dt

	self.AngularDisplacement -= product
end

function Projectile:step(dt: number)
	local _position = self.Instance.Position

	if self.Velocity <= 5 then return end

	local collision, _, normal = self:detectCollision(dt)
	if collision then
		self.Instance.CFrame = CFrame.new(self.Instance.Position, self.Instance.Position + self:reflect(normal))
	else
		self:applyGravity(dt)
	end

	self.Instance.CFrame = self.Instance.CFrame * CFrame.new(0, 0, -self.Velocity * dt)

	if self.Instance.CFrame.LookVector.Y > -0.95 then
		self.Instance.CFrame = self.Instance.CFrame * CFrame.Angles(math.rad(self.AngularDisplacement), 0, 0)
	end
end

function Projectile:__init() end

return Projectile