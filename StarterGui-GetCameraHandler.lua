if not game.Loaded then
	game.Loaded:Wait()	
end
FireSystem_Get_Camera_Event= game.ReplicatedStorage:FindFirstChild("FireSystem_Get_Camera", true)
local camera = game.Workspace.CurrentCamera
local fire_system_state = false
local mouse_state = false
game.Players.LocalPlayer:GetMouse().Button1Down:Connect(function()
	if fire_system_state == false then
		return
	else
		mouse_state = true
		while mouse_state == true do
			task.wait(0.1)
			FireSystem_Get_Camera_Event:FireServer(camera.CFrame.LookVector, true)
		end

	end
end)
game.Players.LocalPlayer:GetMouse().Button1Up:Connect(function()
	mouse_state = false
end)
FireSystem_Get_Camera_Event.OnClientEvent:Connect(function(condition)
	fire_system_state = condition
	local rs_system
	local prev_lookVector = Vector3.new(-10, -10, -10)
	rs_system = game:GetService("RunService").RenderStepped:Connect(function()
		if fire_system_state == false then
			rs_system:Disconnect()
			return
		else
			if camera.CFrame.LookVector == prev_lookVector then
			else
				prev_lookVector = camera.CFrame.LookVector
				FireSystem_Get_Camera_Event:FireServer(camera.CFrame.LookVector)
			end

		end
	end)
end)


