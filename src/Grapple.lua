local Workspace = game:GetService("Workspace")
local TweenService = game:GetService("TweenService")

local MAX_RANGE = 300
local REEL_SPEED = 30
local ZIP_PULL = 95
local MIN_LENGTH = 6
local RELEASE_BOOST = 22
local SWING_FORCE = 3200
local HOOK_TRAVEL_SPEED = 420

local Grapple = {}
Grapple.__index = Grapple

function Grapple.new(character)
	local self = setmetatable({}, Grapple)
	self.character = character
	self.root = character:WaitForChild("HumanoidRootPart")
	self.humanoid = character:WaitForChild("Humanoid")
	self.active = false
	self.firing = false
	self._gen = 0
	return self
end

function Grapple:aim(camera, targetPosition)
	local origin = self.root.Position
	local direction = (targetPosition - origin)
	if direction.Magnitude < 1 then
		return nil
	end

	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { self.character }
	params.RespectCanCollide = true

	local result = Workspace:Raycast(origin, direction.Unit * MAX_RANGE, params)
	if result and result.Instance.CanCollide then
		return result
	end
	return nil
end

function Grapple:_cleanup()
	for _, item in ipairs({ self.rope, self.beam, self.visualAttachment, self.hookAttachment, self.rootAttachment, self.hook }) do
		if item and item.Parent then
			item:Destroy()
		end
	end
	self.rope = nil
	self.beam = nil
	self.visualAttachment = nil
	self.hookAttachment = nil
	self.rootAttachment = nil
	self.hook = nil
end

function Grapple:fire(camera, targetPosition)
	self:release()

	local result = self:aim(camera, targetPosition)
	if not result then
		return false
	end

	self._gen += 1
	local myGen = self._gen
	self.firing = true

	local hook = Instance.new("Part")
	hook.Name = "GrappleHook"
	hook.Shape = Enum.PartType.Ball
	hook.Size = Vector3.new(0.8, 0.8, 0.8)
	hook.Material = Enum.Material.Neon
	hook.Color = Color3.fromRGB(255, 170, 60)
	hook.Anchored = true
	hook.CanCollide = false
	hook.CFrame = CFrame.new(self.root.Position)
	hook.Parent = Workspace

	local hookAttachment = Instance.new("Attachment")
	hookAttachment.Parent = hook

	local rootAttachment = Instance.new("Attachment")
	rootAttachment.Name = "GrappleRootAttachment"
	rootAttachment.Parent = self.root

	self.hook = hook
	self.hookAttachment = hookAttachment
	self.rootAttachment = rootAttachment

	local distance = (result.Position - self.root.Position).Magnitude
	local travel = TweenService:Create(hook,
		TweenInfo.new(distance / HOOK_TRAVEL_SPEED, Enum.EasingStyle.Linear),
		{ CFrame = CFrame.new(result.Position) })

	travel.Completed:Connect(function()
		if myGen ~= self._gen or not self.firing then return end
		if not (rootAttachment and rootAttachment.Parent) then return end
		if not (hookAttachment and hookAttachment.Parent) then return end
		self.firing = false

		-- Beam on Head so rope is visible in first-person
		local head = self.character:FindFirstChild("Head") or self.root
		local visualAttachment = Instance.new("Attachment")
		visualAttachment.Position = Vector3.new(0, 0, -0.5)
		visualAttachment.Parent = head

		local beam = Instance.new("Beam")
		beam.Attachment0 = visualAttachment
		beam.Attachment1 = hookAttachment
		beam.Width0 = 0.18
		beam.Width1 = 0.08
		beam.FaceCamera = true
		beam.Color = ColorSequence.new(Color3.fromRGB(255, 170, 60))
		beam.LightEmission = 0.8
		beam.Segments = 8
		beam.Parent = head

		local rope = Instance.new("RopeConstraint")
		rope.Attachment0 = rootAttachment
		rope.Attachment1 = hookAttachment
		rope.Length = math.max((result.Position - self.root.Position).Magnitude * 0.94, MIN_LENGTH)
		rope.Visible = false
		rope.Parent = self.root

		self.beam = beam
		self.visualAttachment = visualAttachment
		self.rope = rope
		self.active = true
		self.anchorPosition = result.Position
	end)
	travel:Play()

	return true
end

function Grapple:update(dt, moveDirection, reelIn, reelOut)
	if not self.active or not self.rope then
		return
	end

	local toAnchor = (self.anchorPosition - self.root.Position)
	local anchorDirection = toAnchor.Unit

	if reelIn then
		self.rope.Length = math.max(self.rope.Length - REEL_SPEED * dt, MIN_LENGTH)
		self.root:ApplyImpulse(anchorDirection * ZIP_PULL * dt * self.root.AssemblyMass)
	elseif reelOut then
		self.rope.Length = math.min(self.rope.Length + REEL_SPEED * dt, MAX_RANGE)
	end

	if moveDirection.Magnitude > 0 then
		local tangent = (moveDirection - anchorDirection * moveDirection:Dot(anchorDirection))
		if tangent.Magnitude > 0.05 then
			self.root:ApplyImpulse(tangent.Unit * SWING_FORCE * dt)
		end
	end
end

function Grapple:release()
	self.firing = false
	local wasActive = self.active
	self.active = false
	self._gen += 1

	if wasActive then
		local velocity = self.root.AssemblyLinearVelocity
		if velocity.Magnitude > 24 then
			self.root.AssemblyLinearVelocity = velocity + Vector3.new(0, RELEASE_BOOST, 0)
		end
	end

	self:_cleanup()
end

function Grapple:isActive()
	return self.active or self.firing
end

return Grapple
