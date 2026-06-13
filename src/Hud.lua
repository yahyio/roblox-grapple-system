local ACCENT = Color3.fromRGB(255, 170, 60)
local READY = Color3.fromRGB(120, 255, 160)
local DIM = Color3.fromRGB(160, 160, 175)

local Hud = {}
Hud.__index = Hud

function Hud.new(playerGui)
	local self = setmetatable({}, Hud)

	local old = playerGui:FindFirstChild("MovementHud")
	if old then old:Destroy() end

	local gui = Instance.new("ScreenGui")
	gui.Name = "MovementHud"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = true
	gui.Parent = playerGui

	local crosshair = Instance.new("Frame")
	crosshair.AnchorPoint = Vector2.new(0.5, 0.5)
	crosshair.Position = UDim2.fromScale(0.5, 0.5)
	crosshair.Size = UDim2.fromOffset(8, 8)
	crosshair.BackgroundColor3 = DIM
	crosshair.BorderSizePixel = 0
	crosshair.Rotation = 45
	crosshair.Parent = gui
	self.crosshair = crosshair

	local ring = Instance.new("UIStroke")
	ring.Thickness = 2
	ring.Color = DIM
	ring.Parent = crosshair
	self.ring = ring

	local panel = Instance.new("Frame")
	panel.AnchorPoint = Vector2.new(0.5, 1)
	panel.Position = UDim2.new(0.5, 0, 1, -28)
	panel.Size = UDim2.fromOffset(280, 64)
	panel.BackgroundColor3 = Color3.fromRGB(14, 14, 20)
	panel.BackgroundTransparency = 0.25
	panel.BorderSizePixel = 0
	panel.Parent = gui

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 12)
	corner.Parent = panel

	local speedLabel = Instance.new("TextLabel")
	speedLabel.BackgroundTransparency = 1
	speedLabel.Position = UDim2.fromOffset(16, 6)
	speedLabel.Size = UDim2.fromOffset(120, 30)
	speedLabel.Font = Enum.Font.GothamBlack
	speedLabel.TextSize = 26
	speedLabel.TextColor3 = ACCENT
	speedLabel.TextXAlignment = Enum.TextXAlignment.Left
	speedLabel.Text = "0"
	speedLabel.Parent = panel
	self.speedLabel = speedLabel

	local speedCaption = Instance.new("TextLabel")
	speedCaption.BackgroundTransparency = 1
	speedCaption.Position = UDim2.fromOffset(16, 36)
	speedCaption.Size = UDim2.fromOffset(120, 16)
	speedCaption.Font = Enum.Font.Gotham
	speedCaption.TextSize = 11
	speedCaption.TextColor3 = DIM
	speedCaption.TextXAlignment = Enum.TextXAlignment.Left
	speedCaption.Text = "STUDS/S"
	speedCaption.Parent = panel

	local function cooldownBar(offsetX, label)
		local caption = Instance.new("TextLabel")
		caption.BackgroundTransparency = 1
		caption.Position = UDim2.fromOffset(offsetX, 10)
		caption.Size = UDim2.fromOffset(60, 14)
		caption.Font = Enum.Font.GothamBold
		caption.TextSize = 11
		caption.TextColor3 = DIM
		caption.TextXAlignment = Enum.TextXAlignment.Left
		caption.Text = label
		caption.Parent = panel

		local track = Instance.new("Frame")
		track.Position = UDim2.fromOffset(offsetX, 30)
		track.Size = UDim2.fromOffset(96, 8)
		track.BackgroundColor3 = Color3.fromRGB(40, 40, 52)
		track.BorderSizePixel = 0
		track.Parent = panel

		local trackCorner = Instance.new("UICorner")
		trackCorner.CornerRadius = UDim.new(1, 0)
		trackCorner.Parent = track

		local fill = Instance.new("Frame")
		fill.Size = UDim2.fromScale(1, 1)
		fill.BackgroundColor3 = READY
		fill.BorderSizePixel = 0
		fill.Parent = track

		local fillCorner = Instance.new("UICorner")
		fillCorner.CornerRadius = UDim.new(1, 0)
		fillCorner.Parent = fill

		return fill
	end

	self.dashFill = cooldownBar(160, "DASH  [Q]")

	local hint = Instance.new("TextLabel")
	hint.AnchorPoint = Vector2.new(0.5, 1)
	hint.Position = UDim2.new(0.5, 0, 1, -6)
	hint.Size = UDim2.fromOffset(560, 16)
	hint.BackgroundTransparency = 1
	hint.Font = Enum.Font.Gotham
	hint.TextSize = 11
	hint.TextColor3 = DIM
	hint.Text = "HOLD LMB grapple · W zip · Q dash · C slide · V camera · SPACE wall jump"
	hint.Parent = gui

	return self
end

function Hud:update(speed, dashReadyFraction, targetValid, grappling)
	self.speedLabel.Text = tostring(math.floor(speed))
	self.dashFill.Size = UDim2.fromScale(math.clamp(dashReadyFraction, 0, 1), 1)
	self.dashFill.BackgroundColor3 = dashReadyFraction >= 1 and READY or DIM

	if grappling then
		self.crosshair.BackgroundColor3 = ACCENT
		self.ring.Color = ACCENT
	elseif targetValid then
		self.crosshair.BackgroundColor3 = READY
		self.ring.Color = READY
	else
		self.crosshair.BackgroundColor3 = DIM
		self.ring.Color = DIM
	end
end

return Hud
