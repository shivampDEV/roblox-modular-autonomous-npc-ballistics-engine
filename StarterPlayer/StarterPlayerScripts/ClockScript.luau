local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local clockEvent = ReplicatedStorage:WaitForChild("ClockEvent")

-- GUI
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "ClockGui"
screenGui.ResetOnSpawn = false
screenGui.Parent = player:WaitForChild("PlayerGui")

local timerLabel = Instance.new("TextLabel")
timerLabel.Size = UDim2.new(0, 300, 0, 50)
timerLabel.Position = UDim2.new(0.5, -150, 0, 10)
timerLabel.BackgroundTransparency = 1
timerLabel.TextColor3 = Color3.new(1, 1, 1)
timerLabel.TextStrokeTransparency = 0
timerLabel.Font = Enum.Font.GothamBold
timerLabel.TextScaled = true
timerLabel.Visible = false
timerLabel.Parent = screenGui

local activeCountdown = false

clockEvent.OnClientEvent:Connect(function(startTime)
	if activeCountdown then
		return -- Prevent multiple countdowns
	end
	
	activeCountdown = true
	timerLabel.Visible = true
	
	for timeLeft = startTime, 0, -1 do
		local minutes = math.floor(timeLeft / 60)
		local seconds = timeLeft % 60
		
		timerLabel.Text = string.format("%02d:%02d", minutes, seconds)
		
		if timeLeft > 0 then
			task.wait(1)
		end
	end
	
	timerLabel.Visible = false
	activeCountdown = false
end)
