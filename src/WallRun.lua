local Workspace = game:GetService("Workspace")

local WALL_CHECK_DISTANCE = 4.6
local MIN_SPEED = 9
local RUN_SPEED = 26
local RUN_GRAVITY_HOLD = 4
local WALL_JUMP_UP = 46
local WALL_JUMP_AWAY = 40
local MAX_DURATION = 2.4
local JUMP_COOLDOWN = 0.6
local MAX_WALL_SPEED = 60

local WallRun = {}
WallRun.__index = WallRun

function WallRun.new(character)
	local self = setmetatable({}, WallRun)
	self.character = character
	self.root = character:WaitForChild("HumanoidRootPart")
	self.humanoid = character:WaitForChild("Humanoid")
	self.running = false
	self.side = 0
	self.timer = 0
	self.jumpCooldownTimer = 0
	self.originalJumpPower = self.humanoid.JumpPower
	self.originalJumpHeight = self.humanoid.JumpHeight
	return self
end

local function castSide(root, character, sideSign)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { character }
	params.RespectCanCollide = true

	local direction = root.CFrame.RightVector * sideSign * WALL_CHECK_DISTANCE
	local result = Workspace:Raycast(root.Position, direction, params)
	if result and result.Instance.CanCollide and math.abs(result.Normal.Y) < 0.35 then
		return result
	end
	return nil
end

function WallRun:update(dt)
	local airborne = self.humanoid.FloorMaterial == Enum.Material.Air
	local velocity = self.root.AssemblyLinearVelocity
	local horizontalSpeed = Vector3.new(velocity.X, 0, velocity.Z).Magnitude

	if not airborne or horizontalSpeed < MIN_SPEED then
		self:stop()
		return
	end

	local hit, side = nil, 0
	local rightHit = castSide(self.root, self.character, 1)
	local leftHit = castSide(self.root, self.character, -1)
	if rightHit then
		hit, side = rightHit, 1
	elseif leftHit then
		hit, side = leftHit, -1
	end

	if not hit then
		self:stop()
		return
	end

	self.timer += dt
	if self.timer > MAX_DURATION then
		self:stop()
		return
	end

	self.running = true
	self.side = side
	self.wallNormal = hit.Normal

	local wallDirection = Vector3.new(-hit.Normal.Z, 0, hit.Normal.X)
	local flat = Vector3.new(velocity.X, 0, velocity.Z)
	if wallDirection:Dot(flat) < 0 then
		wallDirection = -wallDirection
	end

	local held = velocity.Y < 0 and -RUN_GRAVITY_HOLD or velocity.Y * 0.9
	self.root.AssemblyLinearVelocity = wallDirection * math.max(horizontalSpeed, RUN_SPEED)
		+ Vector3.new(0, held, 0)
		- hit.Normal * 6
end

function WallRun:tryJump()
	if not self.running or not self.wallNormal then
		return false
	end
	local velocity = self.root.AssemblyLinearVelocity
	self.root.AssemblyLinearVelocity = Vector3.new(velocity.X, 0, velocity.Z)
		+ self.wallNormal * WALL_JUMP_AWAY
		+ Vector3.new(0, WALL_JUMP_UP, 0)
	self:stop()
	return true
end

function WallRun:stop()
	self.running = false
	self.side = 0
	self.timer = 0
	self.wallNormal = nil
end

function WallRun:isRunning()
	return self.running
end

function WallRun:getSide()
	return self.side
end

return WallRun
