local SLIDE_SPEED = 70
local SLIDE_DURATION = 0.9
local SLIDE_COOLDOWN = 1.0
local CAMERA_DROP = Vector3.new(0, -1.8, 0)

local Slide = {}
Slide.__index = Slide

function Slide.new(character)
	local self = setmetatable({}, Slide)
	self.character = character
	self.root = character:WaitForChild("HumanoidRootPart")
	self.humanoid = character:WaitForChild("Humanoid")
	self.sliding = false
	self.lastSlide = 0
	return self
end

function Slide:try()
	local now = os.clock()
	if self.sliding or now - self.lastSlide < SLIDE_COOLDOWN then
		return false
	end
	if self.humanoid.FloorMaterial == Enum.Material.Air then
		return false
	end

	local direction = self.humanoid.MoveDirection
	if direction.Magnitude < 0.1 then
		local look = workspace.CurrentCamera.CFrame.LookVector
		direction = Vector3.new(look.X, 0, look.Z)
	end
	if direction.Magnitude < 0.05 then
		return false
	end
	direction = direction.Unit

	self.sliding = true
	self.lastSlide = now

	local startSpeed = math.max(self.root.AssemblyLinearVelocity.Magnitude * 1.15, SLIDE_SPEED)
	self.humanoid.CameraOffset = CAMERA_DROP

	local attachment = Instance.new("Attachment")
	attachment.Position = Vector3.new(0, -2.4, 0)
	attachment.Parent = self.root

	local dust = Instance.new("ParticleEmitter")
	dust.Texture = "rbxassetid://243098098"
	dust.Lifetime = NumberRange.new(0.3, 0.5)
	dust.Speed = NumberRange.new(2, 4)
	dust.Rate = 42
	dust.Color = ColorSequence.new(Color3.fromRGB(170, 170, 190))
	dust.Transparency = NumberSequence.new(0.5, 1)
	dust.Parent = attachment

	task.spawn(function()
		local elapsed = 0
		while elapsed < SLIDE_DURATION and self.sliding do
			local dt = task.wait()
			elapsed += dt
			local decay = 1 - (elapsed / SLIDE_DURATION) * 0.5
			self.root.AssemblyLinearVelocity = direction * startSpeed * decay
				+ Vector3.new(0, math.min(self.root.AssemblyLinearVelocity.Y, 0), 0)
		end
		self.sliding = false
		self.humanoid.CameraOffset = Vector3.zero
		dust.Enabled = false
		task.delay(0.6, function()
			attachment:Destroy()
		end)
	end)

	return true
end

function Slide:stop()
	self.sliding = false
	self.humanoid.CameraOffset = Vector3.zero
end

function Slide:isSliding()
	return self.sliding
end

function Slide:cooldownLeft()
	return math.max(0, SLIDE_COOLDOWN - (os.clock() - self.lastSlide))
end

return Slide
