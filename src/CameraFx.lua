local BASE_FOV = 70
local MAX_FOV = 98
local SPEED_FOR_MAX = 95
local TILT_ANGLE = 13
local LERP_RATE = 8

local CameraFx = {}
CameraFx.__index = CameraFx

function CameraFx.new(camera, root)
	local self = setmetatable({}, CameraFx)
	self.camera = camera
	self.root = root
	self.tilt = 0
	self.shake = 0
	return self
end

function CameraFx:kick(strength)
	self.shake = math.max(self.shake, strength or 0.6)
end

function CameraFx:update(dt, wallSide)
	local speed = self.root.AssemblyLinearVelocity.Magnitude
	local targetFov = BASE_FOV + (MAX_FOV - BASE_FOV) * math.clamp(speed / SPEED_FOR_MAX, 0, 1)
	self.camera.FieldOfView += (targetFov - self.camera.FieldOfView) * math.min(dt * LERP_RATE, 1)

	local targetTilt = -wallSide * TILT_ANGLE
	self.tilt += (targetTilt - self.tilt) * math.min(dt * LERP_RATE, 1)

	local roll = self.tilt
	if self.shake > 0.01 then
		roll += (math.random() - 0.5) * self.shake * 6
		local offset = Vector3.new(
			(math.random() - 0.5) * self.shake,
			(math.random() - 0.5) * self.shake,
			0
		) * 0.35
		self.camera.CFrame = self.camera.CFrame * CFrame.new(offset)
		self.shake = math.max(0, self.shake - dt * 2.4)
	end

	if math.abs(roll) > 0.05 then
		self.camera.CFrame = self.camera.CFrame * CFrame.Angles(0, 0, math.rad(roll))
	end
end

return CameraFx
