local NotificationSystem = {}

local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")
local player = Players.LocalPlayer
local PlayerGui = player:WaitForChild("PlayerGui")



-- CONFIG
local WIDTH = 300
local HEIGHT = 80
local GAP = 10
local STACK_X = 0.7
local STACK_Y = 0.05

local active = {}

-- Create template programmatically
local function createTemplate()
	local screenGui = Instance.new("ScreenGui")
	screenGui.Name = "NotificationUI"
	screenGui.Parent = PlayerGui

	local frame = Instance.new("Frame")
	frame.Name = "NotificationTemplate"
	frame.Size = UDim2.new(0.25, 0, 0.15, 0)
	frame.Position = UDim2.new(STACK_X, 0, STACK_Y, 0)
	frame.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
	frame.BackgroundTransparency = 1
	frame.BorderSizePixel = 0
	frame.Visible = false
	frame.Parent = screenGui

	local title = Instance.new("TextLabel")
	title.Name = "Title"
	title.Size = UDim2.new(1, -10, 0.45, 0)
	title.Position = UDim2.new(0, 5, 0, 5)
	title.BackgroundTransparency = 1
	title.TextColor3 = Color3.fromRGB(255, 255, 255)
	title.Font = Enum.Font.GothamBold
	title.TextScaled = true
	title.Parent = frame

	local message = Instance.new("TextLabel")
	message.Name = "Message"
	message.Size = UDim2.new(1, -10, 0.45, 0)
	message.Position = UDim2.new(0, 5, 0.45, 0)
	message.BackgroundTransparency = 1
	message.TextColor3 = Color3.fromRGB(220, 220, 220)
	message.Font = Enum.Font.Gotham
	message.TextScaled = true
	message.Parent = frame

	return frame
end

local template = createTemplate()

-- FIXED STACKING (pixel offsets only)
local function updateStack()
	for i, notif in ipairs(active) do
		local offsetY = (HEIGHT + GAP) * (i - 1)
		local targetPos = UDim2.new(STACK_X, 0, STACK_Y, offsetY)

		TweenService:Create(
			notif,
			TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
			{Position = targetPos}
		):Play()
	end
end

function NotificationSystem:Push(titleText, messageText, duration)
	duration = duration or 3
	
	local notif = template:Clone()
	notif.Visible = true
	notif.Parent = template.Parent

	notif.Title.Text = titleText
	notif.Message.Text = messageText

	table.insert(active, notif)
	updateStack()

	-- Fade in
	TweenService:Create(notif, TweenInfo.new(0.3), {BackgroundTransparency = 0.2}):Play()

	task.delay(duration, function()
		-- Fade out
		local tween = TweenService:Create(notif, TweenInfo.new(0.3), {BackgroundTransparency = 1})
		tween:Play()
		tween.Completed:Wait()

		-- Remove from stack
		for i, v in ipairs(active) do
			if v == notif then
				table.remove(active, i)
				break
			end
		end

		notif:Destroy()
		updateStack()
	end)
end





----------------------------------------------------------------
-- RADIO UI TEMPLATE
----------------------------------------------------------------

local radioTemplate = nil
local radioActive = {}

local function createRadioTemplate()
	local screenGui = Instance.new("ScreenGui")
	screenGui.Name = "RadioUI"
	screenGui.Parent = PlayerGui

	local frame = Instance.new("Frame")
	frame.Name = "RadioTemplate"
	frame.Size = UDim2.new(0.28, 0, 0.10, 0)
	frame.Position = UDim2.new(0.72, 0, 0.20, 0)
	frame.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
	frame.BackgroundTransparency = 0.15
	frame.BorderSizePixel = 0
	frame.Visible = false
	frame.Parent = screenGui

	-- Accent bar
	local accent = Instance.new("Frame")
	accent.Name = "Accent"
	accent.Size = UDim2.new(0, 6, 1, 0)
	accent.Position = UDim2.new(0, 0, 0, 0)
	accent.BackgroundColor3 = Color3.fromRGB(0, 170, 255)
	accent.BorderSizePixel = 0
	accent.Parent = frame

	local title = Instance.new("TextLabel")
	title.Name = "Title"
	title.Size = UDim2.new(1, -10, 0.45, 0)
	title.Position = UDim2.new(0, 10, 0, 5)
	title.BackgroundTransparency = 1
	title.TextColor3 = Color3.fromRGB(0, 170, 255)
	title.Font = Enum.Font.GothamBold
	title.TextScaled = true
	title.Text = "[RADIO]"
	title.Parent = frame

	local message = Instance.new("TextLabel")
	message.Name = "Message"
	message.Size = UDim2.new(1, -10, 0.45, 0)
	message.Position = UDim2.new(0, 10, 0.45, 0)
	message.BackgroundTransparency = 1
	message.TextColor3 = Color3.fromRGB(230, 230, 230)
	message.Font = Enum.Font.Gotham
	message.TextScaled = true
	message.Parent = frame

	return frame
end

radioTemplate = createRadioTemplate()

----------------------------------------------------------------
-- RADIO STACKING
----------------------------------------------------------------

local function updateRadioStack()
	for i, notif in ipairs(radioActive) do
		local offsetY = (HEIGHT + GAP) * (i - 1)
		local targetPos = UDim2.new(0.72, 0, 0.20, offsetY)

		TweenService:Create(
			notif,
			TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
			{Position = targetPos}
		):Play()
	end
end

----------------------------------------------------------------
-- PUSH RADIO NOTIFICATION
----------------------------------------------------------------

function NotificationSystem:PushRadio(messageText, duration)
	duration = duration or 4

	local notif = radioTemplate:Clone()
	notif.Visible = true
	notif.Parent = radioTemplate.Parent

	notif.Message.Text = messageText

	table.insert(radioActive, notif)
	updateRadioStack()

	-- Fade in + glow
	TweenService:Create(notif, TweenInfo.new(0.3), {BackgroundTransparency = 0.05}):Play()
	TweenService:Create(notif.Accent, TweenInfo.new(0.3), {BackgroundColor3 = Color3.fromRGB(0, 200, 255)}):Play()

	task.delay(duration, function()
		local tween = TweenService:Create(notif, TweenInfo.new(0.3), {BackgroundTransparency = 1})
		tween:Play()
		tween.Completed:Wait()

		for i, v in ipairs(radioActive) do
			if v == notif then
				table.remove(radioActive, i)
				break
			end
		end

		notif:Destroy()
		updateRadioStack()
	end)
end

----------------------------------------------------------------
-- RANDOM RADIO CALLOUT
----------------------------------------------------------------

function NotificationSystem:RadioCallout()
	local radioUnits = {"Unit 12", "Unit 47", "Bravo-3", "Delta-2", "Car 19", "Squad 5"}
	local radioLocations = {"Sector A-3", "North Gate", "Warehouse District", "Main Concourse", "South Parking", "Block 7"}
	local radioEvents = {
		"status check requested",
		"respond to a disturbance",
		"investigate suspicious activity",
		"assist with crowd control",
		"report possible equipment malfunction",
		"secure perimeter breach alert"
	}

	local unit = radioUnits[math.random(#radioUnits)]
	local location = radioLocations[math.random(#radioLocations)]
	local event = radioEvents[math.random(#radioEvents)]

	local message = unit .. ", " .. event .. " at " .. location .. "."
	if math.random() < 0.3 then
		message = message .. " Please confirm."
	end

	self:PushRadio(message, 4)
end

----------------------------------------------------------------
-- CUSTOM RADIO CALLOUT
----------------------------------------------------------------

function NotificationSystem:CustomRadioCallout(unit, event, location, duration)
	duration = duration or 4

	local message = ""

	if unit and unit ~= "" then
		message = message .. unit .. ", "
	else
		message = message .. "Dispatch, "
	end

	if event and event ~= "" then
		message = message .. event
	else
		message = message .. "report received"
	end

	if location and location ~= "" then
		message = message .. " at " .. location .. "."
	else
		message = message .. "."
	end

	if math.random() < 0.25 then
		message = message .. " Please confirm."
	end

	self:PushRadio(message, duration)
end

player.CharacterAdded:Connect(function()
	task.wait(0.1)
	PlayerGui = player:WaitForChild("PlayerGui")

	-- Destroy old notifications
	for _, notif in ipairs(active) do
		if notif and notif.Parent then
			notif:Destroy()
		end
	end
	for _, notif in ipairs(radioActive) do
		if notif and notif.Parent then
			notif:Destroy()
		end
	end

	-- Clear tables
	table.clear(active)
	table.clear(radioActive)

	-- Recreate templates
	template = createTemplate()
	radioTemplate = createRadioTemplate()
end)








return NotificationSystem
