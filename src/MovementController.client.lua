local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local modules = ReplicatedStorage:WaitForChild("MovementModules")
local Grapple = require(modules:WaitForChild("Grapple"))
local WallRun = require(modules:WaitForChild("WallRun"))
local Dash = require(modules:WaitForChild("Dash"))
local Slide = require(modules:WaitForChild("Slide"))
local CameraFx = require(modules:WaitForChild("CameraFx"))
local Hud = require(modules:WaitForChild("Hud"))

local player = Players.LocalPlayer
local camera = workspace.CurrentCamera
local mouse = player:GetMouse()

local hud = Hud.new(player:WaitForChild("PlayerGui"))

local grapple, wallRun, dash, slide, cameraFx
local humanoid, root
local speedTrail
local firstPerson = false

local function bindCharacter(character)
	humanoid = character:WaitForChild("Humanoid")
	root = character:WaitForChild("HumanoidRootPart")

	grapple = Grapple.new(character)
	wallRun = WallRun.new(character)
	dash = Dash.new(character)
	slide = Slide.new(character)
	cameraFx = CameraFx.new(camera, root)

	local trailAttachment = Instance.new("Attachment")
	trailAttachment.Parent = root
	speedTrail = Instance.new("ParticleEmitter")
	speedTrail.Texture = "rbxassetid://243098098"
	speedTrail.Lifetime = NumberRange.new(0.25, 0.45)
	speedTrail.Speed = NumberRange.new(1, 3)
	speedTrail.Rate = 0
	speedTrail.Color = ColorSequence.new(Color3.fromRGB(255, 200, 120))
	speedTrail.Transparency = NumberSequence.new(0.55, 1)
	speedTrail.Parent = trailAttachment

	humanoid.Died:Connect(function()
		grapple:release()
		slide:stop()
	end)
end

player.CharacterAdded:Connect(bindCharacter)
if player.Character then
	bindCharacter(player.Character)
end

local function setFirstPerson(enabled)
	firstPerson = enabled
	if enabled then
		player.CameraMode = Enum.CameraMode.LockFirstPerson
	else
		player.CameraMode = Enum.CameraMode.Classic
		player.CameraMinZoomDistance = 8
		player.CameraMaxZoomDistance = 28
		task.defer(function()
			player.CameraMinZoomDistance = 0.5
		end)
	end
end

UserInputService.InputBegan:Connect(function(input, processed)
	if processed or not grapple then
		return
	end

	if input.UserInputType == Enum.UserInputType.MouseButton1 then
		grapple:fire(camera, mouse.Hit.Position)
	elseif input.KeyCode == Enum.KeyCode.E then
		if grapple:isActive() then
			grapple:release()
		else
			grapple:fire(camera, mouse.Hit.Position)
		end
	elseif input.KeyCode == Enum.KeyCode.Q then
		if dash:try(camera) then
			cameraFx:kick(0.8)
		end
	elseif input.KeyCode == Enum.KeyCode.C or input.KeyCode == Enum.KeyCode.LeftControl then
		slide:try()
	elseif input.KeyCode == Enum.KeyCode.V then
		setFirstPerson(not firstPerson)
	elseif input.KeyCode == Enum.KeyCode.Space then
		if wallRun:isRunning() then
			wallRun:tryJump()
			cameraFx:kick(0.4)
		end
	end
end)

UserInputService.InputEnded:Connect(function(input)
	if not grapple then
		return
	end
	if input.UserInputType == Enum.UserInputType.MouseButton1 then
		grapple:release()
	end
end)

RunService.Heartbeat:Connect(function(dt)
	if not grapple or not humanoid then
		return
	end

	local reelIn = UserInputService:IsKeyDown(Enum.KeyCode.W)
	local reelOut = UserInputService:IsKeyDown(Enum.KeyCode.S)
	grapple:update(dt, humanoid.MoveDirection, reelIn, reelOut)

	if not grapple:isActive() and not slide:isSliding() then
		wallRun:update(dt)
	else
		wallRun:stop()
	end

	local speed = root.AssemblyLinearVelocity.Magnitude
	if speedTrail then
		speedTrail.Rate = speed > 55 and math.min((speed - 55) * 1.2, 60) or 0
	end
end)

RunService.RenderStepped:Connect(function(dt)
	if not cameraFx or not root then
		return
	end
	cameraFx:update(dt, wallRun:getSide())

	local dashCooldown = dash:cooldownLeft()
	local targetValid = grapple:aim(camera, mouse.Hit.Position) ~= nil
	hud:update(
		root.AssemblyLinearVelocity.Magnitude,
		dashCooldown <= 0 and 1 or 1 - dashCooldown / 1.4,
		targetValid,
		grapple:isActive()
	)
end)
