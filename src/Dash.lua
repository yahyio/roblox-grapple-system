local DASH_SPEED = 115
local DASH_DURATION = 0.22
local DASH_COOLDOWN = 1.4

local Dash = {}
Dash.__index = Dash

function Dash.new(character)
	local self = setmetatable({}, Dash)
	self.character = character
	self.root = character:WaitForChild("HumanoidRootPart")
	self.humanoid = character:WaitForChild("Humanoid")
	self.lastDash = 0
	self.dashing = false
	return self
end

function Dash:try(camera)
	local now = os.clock()
	if self.dashing or now - self.lastDash < DASH_COOLDOWN then
		return false
	end

	local direction = self.humanoid.MoveDirection
	if direction.Magnitude < 0.1 then
		local look = camera.CFrame.LookVector
		direction = Vector3.new(look.X, 0, look.Z)
	end
	if direction.Magnitude < 0.05 then
		return false
	end
	direction = direction.Unit

	self.lastDash = now
	self.dashing = true

	local attachment = Instance.new("Attachment")
	attachment.Parent = self.root
	local trail = Instance.new("ParticleEmitter")
	trail.Texture = "rbxassetid://243098098"
	trail.Lifetime = NumberRange.new(0.25, 0.4)
	trail.Speed = NumberRange.new(2, 5)
	trail.Rate = 90
	trail.Color = ColorSequence.new(Color3.fromRGB(120, 220, 255))
	trail.Transparency = NumberSequence.new(0.4, 1)
	trail.Parent = attachment

	task.spawn(function()
		local elapsed = 0
		while elapsed < DASH_DURATION do
			local dt = task.wait()
			elapsed += dt
			local vertical = math.max(self.root.AssemblyLinearVelocity.Y, 2)
			self.root.AssemblyLinearVelocity = direction * DASH_SPEED + Vector3.new(0, vertical, 0)
		end
		self.dashing = false
		trail.Enabled = false
		task.delay(0.5, function()
			attachment:Destroy()
		end)
	end)

	return true
end

function Dash:cooldownLeft()
	return math.max(0, DASH_COOLDOWN - (os.clock() - self.lastDash))
end

return Dash
