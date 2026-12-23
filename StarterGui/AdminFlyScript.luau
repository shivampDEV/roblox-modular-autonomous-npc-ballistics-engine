local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer

-- WHITELIST
local Whitelist = {
	[1988597800] = true
	
}

if not Whitelist[player.UserId] then
	script:Destroy()
	return
end

local character
local rootPart

local flying = false
local flySpeed = 50

local bodyVelocity
local bodyGyro

local lastJumpTap = 0
local doubleTapWindow = 0.35

local renderConnection

local function stopFlying()
	flying = false

	if renderConnection then
		renderConnection:Disconnect()
		renderConnection = nil
	end

	if bodyVelocity then
		bodyVelocity:Destroy()
		bodyVelocity = nil
	end

	if bodyGyro then
		bodyGyro:Destroy()
		bodyGyro = nil
	end
end

local function startFlying()
	if flying then
		return
	end

	if not rootPart then
		return
	end

	flying = true

	bodyVelocity = Instance.new("BodyVelocity")
	bodyVelocity.MaxForce = Vector3.new(1e9, 1e9, 1e9)
	bodyVelocity.Velocity = Vector3.zero
	bodyVelocity.Parent = rootPart

	bodyGyro = Instance.new("BodyGyro")
	bodyGyro.MaxTorque = Vector3.new(1e9, 1e9, 1e9)
	bodyGyro.P = 10000
	bodyGyro.Parent = rootPart

	renderConnection = RunService.RenderStepped:Connect(function()
		if not flying then
			return
		end

		local camera = workspace.CurrentCamera

		bodyVelocity.Velocity =
			camera.CFrame.LookVector * flySpeed

		bodyGyro.CFrame = camera.CFrame
	end)
end

local function toggleFly()
	if flying then
		stopFlying()
	else
		startFlying()
	end
end

local function setupCharacter(char)
	character = char
	rootPart = char:WaitForChild("HumanoidRootPart")

	stopFlying()
end

setupCharacter(player.Character or player.CharacterAdded:Wait())

player.CharacterAdded:Connect(function(char)
	setupCharacter(char)
end)

-- PC keybind (F)
UserInputService.InputBegan:Connect(function(input, processed)
	if processed then
		return
	end

	if input.KeyCode == Enum.KeyCode.F then
		toggleFly()
	end
end)

-- Mobile double jump toggle
UserInputService.JumpRequest:Connect(function()
	local currentTime = tick()

	if currentTime - lastJumpTap <= doubleTapWindow then
		toggleFly()
	end

	lastJumpTap = currentTime
end)
