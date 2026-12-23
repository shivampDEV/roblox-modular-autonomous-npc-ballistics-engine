local player = game.Players.LocalPlayer

if not game:IsLoaded() then
	game.Loaded:Wait()
end
repeat task.wait(.1) until player.Character ~= nil
repeat task.wait(.1) until player.Character.HumanoidRootPart ~= nil
repeat task.wait(.1) until player.Character.Humanoid ~= nil
local humanoidRootPart = player.Character.HumanoidRootPart

local device_type = script.Parent.Parent.Camera_Settings.DeviceType

local mouse = player:GetMouse()
local camera = game.Workspace.CurrentCamera
local event
local user_input_service = game:GetService("UserInputService")

local leftHandBooleanValue = game.Players.LocalPlayer.Character:FindFirstChild("LeftHand")


game:GetService("RunService").Heartbeat:Connect(function()
	if player.Character.Humanoid.Sit == true then
		return
	end
	
	if player.Character.Head.LocalTransparencyModifier > .95 then
		player.Character.Humanoid.AutoRotate = true
		humanoidRootPart.Parent.Humanoid.CameraOffset = humanoidRootPart.Parent.Humanoid.CameraOffset:Lerp(Vector3.new(0,0,0), .05)
		return
	end
	
	player.Character.Humanoid.AutoRotate = false
	if device_type.Value == "PC" then
		humanoidRootPart.CFrame = CFrame.lookAt(humanoidRootPart.Position, (mouse.Hit.Position*Vector3.new(1,0,1))+Vector3.new(0,humanoidRootPart.Position.Y, 0))
	elseif device_type.Value == "Mobile" then
		humanoidRootPart.CFrame = CFrame.lookAt(humanoidRootPart.Position, humanoidRootPart.Position+camera.CFrame.LookVector*Vector3.new(1,0,1))
		if leftHandBooleanValue.Value == true then

			humanoidRootPart.Parent.Humanoid.CameraOffset = Vector3.new(-2.5, 0, 0)
		else

			humanoidRootPart.Parent.Humanoid.CameraOffset = Vector3.new(2.5, 0, 0)
		end
	end
	if device_type.Value ~= "N/A" then
		return
	end
	if user_input_service.TouchEnabled and not user_input_service.KeyboardEnabled and not user_input_service.MouseEnabled then
		humanoidRootPart.CFrame = CFrame.lookAt(humanoidRootPart.Position, humanoidRootPart.Position+camera.CFrame.LookVector*Vector3.new(1,0,1))
		if leftHandBooleanValue.Value == true then

			humanoidRootPart.Parent.Humanoid.CameraOffset = Vector3.new(-2.5, 0, 0)
		else

			humanoidRootPart.Parent.Humanoid.CameraOffset = Vector3.new(2.5, 0, 0)
		end
	elseif not user_input_service.TouchEnabled and user_input_service.KeyboardEnabled and user_input_service.MouseEnabled then
		humanoidRootPart.CFrame = CFrame.lookAt(humanoidRootPart.Position, (mouse.Hit.Position*Vector3.new(1,0,1))+Vector3.new(0,humanoidRootPart.Position.Y, 0))
		
	end
end)
game:GetService("RunService").RenderStepped:Connect(function()
	if player.Character.Humanoid.Sit == true then
		return
	end
	if player.Character.Head.LocalTransparencyModifier > .95 then
		player.Character.Humanoid.AutoRotate = true
		return
	end
	
	--[[if (player.Character.Head.CFrame.Position - camera.CFrame.Position).Magnitude < 1 then
		player.Character.Humanoid.AutoRotate = true
		return
	elseif (player.Character.Head.CFrame.Position-(Vector3.new(4,0,0)*player.Character.Head.CFrame.LookVector)-camera.CFrame.Position).Magnitude < 1 then
		player.Character.Humanoid.AutoRotate = true
		return
	end]]
	player.Character.Humanoid.AutoRotate = false
	
	if device_type.Value == "PC" then
		humanoidRootPart.CFrame = CFrame.lookAt(humanoidRootPart.Position, (mouse.Hit.Position*Vector3.new(1,0,1))+Vector3.new(0,humanoidRootPart.Position.Y, 0))
	elseif device_type.Value == "Mobile" then
		humanoidRootPart.CFrame = CFrame.lookAt(humanoidRootPart.Position, humanoidRootPart.Position+camera.CFrame.LookVector*Vector3.new(1,0,1))
		if leftHandBooleanValue.Value == true then

			humanoidRootPart.Parent.Humanoid.CameraOffset = Vector3.new(-2.5, 0, 0)
		else

			humanoidRootPart.Parent.Humanoid.CameraOffset = Vector3.new(2.5, 0, 0)
		end
	end
	if device_type.Value ~= "N/A" then
		return
	end
	
	if user_input_service.TouchEnabled and not user_input_service.KeyboardEnabled and not user_input_service.MouseEnabled then
		humanoidRootPart.CFrame = CFrame.lookAt(humanoidRootPart.Position, humanoidRootPart.Position+camera.CFrame.LookVector*Vector3.new(1,0,1))
		if leftHandBooleanValue.Value == true then

			humanoidRootPart.Parent.Humanoid.CameraOffset = Vector3.new(-2.5, 0, 0)
		else

			humanoidRootPart.Parent.Humanoid.CameraOffset = Vector3.new(2.5, 0, 0)
		end
	elseif not user_input_service.TouchEnabled and user_input_service.KeyboardEnabled and user_input_service.MouseEnabled then
		humanoidRootPart.CFrame = CFrame.lookAt(humanoidRootPart.Position, (mouse.Hit.Position*Vector3.new(1,0,1))+Vector3.new(0,humanoidRootPart.Position.Y, 0))

	end
end)

