local reload_button = script.Parent
local reload_event = game.ReplicatedStorage.Gun_Events:FindFirstChild("System_Gun_Reload", true)
local user_input_service = game:GetService("UserInputService")

local condition_turret_event = game.ReplicatedStorage:FindFirstChild("FireSystem_Get_Camera", true)
local condition_turret = false
condition_turret_event.OnClientEvent:Connect(function()
	
	if condition_turret == false then
		condition_turret = true
	else
		condition_turret = false
	end
end)

reload_button.MouseButton1Click:Connect(function()
	local weapon
	
	for i, child in pairs(game.Players.LocalPlayer.Character:GetDescendants()) do
		if child:IsA("Tool") then
			weapon = child.Name
		end
	end
	if condition_turret == true then
		local current_seat = game.Players.LocalPlayer.Character.Humanoid.SeatPart
		if current_seat == nil then
			return
		else
			weapon = current_seat.Parent
		end
	end
	if (weapon == nil) then
		return
	end
	reload_event:FireServer(weapon)
end)

user_input_service.InputBegan:Connect(function(input, gm)
	if input.KeyCode == Enum.KeyCode.R and gm == false then
		local weapon

		for i, child in pairs(game.Players.LocalPlayer.Character:GetDescendants()) do
			if child:IsA("Tool") then
				weapon = child.Name
			end
		end
		if condition_turret == true then
			local current_seat = game.Players.LocalPlayer.Character.Humanoid.SeatPart
			
			if current_seat == nil then
				
			else
				weapon = current_seat.Parent
			end
		end
		
		if (weapon == nil) then
			return
		end
		reload_event:FireServer(weapon)
	else
		return
	end
end)

local device_type = script.Parent.Parent.Parent.Parent.Camera_Settings.DeviceType
script.Parent.Parent:GetPropertyChangedSignal("Visible"):Connect(function()
	task.wait(1)
	if device_type.Value == "PC" then
		script.Parent.Text = ""
		script.Parent.BackgroundTransparency = 1
		script.Parent.Interactable = false
	elseif device_type.Value == "Mobile" then
		script.Parent.Text = "Reload"
		script.Parent.BackgroundTransparency = 0
		script.Parent.Interactable = true
	end
	if device_type.Value == "N/A" then
		return
	end
	if user_input_service.TouchEnabled and not user_input_service.KeyboardEnabled and not user_input_service.MouseEnabled then
		script.Parent.Text = "Reload"
		script.Parent.BackgroundTransparency = 0
		script.Parent.Interactable = true
	elseif not user_input_service.TouchEnabled and user_input_service.KeyboardEnabled and user_input_service.MouseEnabled then
		script.Parent.Text = ""
		script.Parent.BackgroundTransparency = 1
		script.Parent.Interactable=false
	end
end)
