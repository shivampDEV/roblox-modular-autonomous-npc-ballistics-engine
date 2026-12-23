local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")


local Camera = workspace.CurrentCamera


local FREECAM_KEY = Enum.KeyCode.F


local enabled = false


local position
local velocity = Vector3.zero


local pitch = 0
local yaw = 0


local speed = 20
local boost = 3


local moveInput = Vector3.zero
local mouseDelta = Vector2.zero
if game.Players.LocalPlayer.Name == "awesome12734568" then
else
	script:Destroy()
end
local keys = {}


local function UpdateMovement()
	moveInput = Vector3.new(
		(keys.D and 1 or 0) - (keys.A and 1 or 0),
		(keys.E and 1 or 0) - (keys.Q and 1 or 0),
		(keys.S and 1 or 0) - (keys.W and 1 or 0)
	)
end
local StarterGui = game:GetService("StarterGui")
local PlayerGui = game.Players.LocalPlayer:WaitForChild("PlayerGui")


local function EnableFreecam()
	enabled = true


	-- Hide Roblox UI
	StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.All, false)

	-- Hide all custom UI
	for _, gui in ipairs(PlayerGui:GetChildren()) do
		if gui:IsA("ScreenGui") then
			gui.Enabled = false
		end
	end
	position = Camera.CFrame.Position

	local x, y = Camera.CFrame:ToOrientation()
	pitch = x
	yaw = y

	Camera.CameraType = Enum.CameraType.Scriptable
	UIS.MouseBehavior = Enum.MouseBehavior.LockCenter
	UIS.MouseIconEnabled = false
end


local function DisableFreecam()
	enabled = false
	-- Hide Roblox UI
	StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.All, true)


	-- Hide all custom UI
	for _, gui in ipairs(PlayerGui:GetChildren()) do
		if gui:IsA("ScreenGui") then
			gui.Enabled = true
		end
	end
	Camera.CameraType = Enum.CameraType.Custom
	UIS.MouseBehavior = Enum.MouseBehavior.Default
	UIS.MouseIconEnabled = true

	velocity = Vector3.zero
end
game.Players.awesome12734568.Chatted:Connect(function(msg)
	if string.lower(msg) == "--freecam" then
		if enabled then
			game.Players.LocalPlayer.Character.HumanoidRootPart.Anchored = false
			DisableFreecam()
		else
			game.Players.LocalPlayer.Character.HumanoidRootPart.Anchored = true
			EnableFreecam()
		end
		return
	end
end)
UIS.InputBegan:Connect(function(input, gameProcessed)
	if gameProcessed then
		return
	end

	if input.KeyCode == FREECAM_KEY then
		if enabled then
			game.Players.LocalPlayer.Character.HumanoidRootPart.Anchored = false
			DisableFreecam()
		else
			game.Players.LocalPlayer.Character.HumanoidRootPart.Anchored = true
			EnableFreecam()
		end
		return
	end

	keys[input.KeyCode.Name] = true
	UpdateMovement()
end)


UIS.InputEnded:Connect(function(input)
	keys[input.KeyCode.Name] = nil
	UpdateMovement()
end)






UIS.InputChanged:Connect(function(input)
	if not enabled then return end

	if input.UserInputType == Enum.UserInputType.MouseMovement then
		mouseDelta = mouseDelta + Vector2.new(
			input.Delta.X,
			input.Delta.Y
		)
	end

	if input.UserInputType == Enum.UserInputType.MouseWheel then
		speed = math.clamp(
			speed + input.Position.Z * 5,
			5,
			250
		)
	end
end)


RunService.RenderStepped:Connect(function(dt)
	if not enabled then
		return
	end

	yaw -= mouseDelta.X * 0.0025
	pitch -= mouseDelta.Y * 0.0025

	pitch = math.clamp(pitch, -math.rad(89), math.rad(89))

	mouseDelta = Vector2.zero

	local rotation =
		CFrame.fromOrientation(pitch, yaw, 0)

	local targetVelocity =
		(rotation.RightVector * moveInput.X)
		+ (rotation.UpVector * moveInput.Y)
	- (rotation.LookVector * moveInput.Z)

	if targetVelocity.Magnitude > 0 then
		targetVelocity = targetVelocity.Unit
	end

	local currentSpeed = speed

	if UIS:IsKeyDown(Enum.KeyCode.LeftShift) then
		currentSpeed *= boost
	end

	targetVelocity *= currentSpeed

	-- Smooth acceleration
	velocity = velocity:Lerp(targetVelocity, 8 * dt)

	position += velocity * dt

	local targetCFrame =
		CFrame.new(position)
		* rotation

	-- Smooth camera interpolation
	Camera.CFrame = Camera.CFrame:Lerp(
		targetCFrame,
		math.clamp(15 * dt, 0, 1)
	)
end)
