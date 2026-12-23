if not game:IsLoaded() then
	game.Loaded:Wait()
end
local scope_event = game.ReplicatedStorage:FindFirstChild("Scope_Event", true)

local button = script.Parent

local tween_service = game:GetService("TweenService")

local gun = nil

local player = game.Players.LocalPlayer
repeat task.wait(0.1) until player.Character ~= nil
repeat task.wait(0.1) until player.Character.Humanoid ~= nil
local humanoid = player.Character.Humanoid

local camera = game.Workspace.CurrentCamera

local base_fov = 70
local multipliers = {
	["Holographic"] = 1.5
}
local device_type = script.Parent.Parent.Parent.Parent.Camera_Settings.DeviceType

local active = false

local user_input_service = game:GetService("UserInputService")

humanoid.CameraOffset = Vector3.new(0, 0, 0)
local leftHandBooleanValue = game.Players.LocalPlayer.Character:FindFirstChild("LeftHand")

camera:GetPropertyChangedSignal("FieldOfView"):Connect(function()
	if active == true then
		script.Parent.Parent.Parent.Parent.Camera_Settings.Aiming.Value = true
		if camera.FieldOfView ~= base_fov then
		else
			local active_multipliers = 1
			local _tool_ = game.Players.LocalPlayer.Character:FindFirstChildWhichIsA("Tool")
			if _tool_ == nil then
			else
				for i, child in pairs(_tool_:GetChildren()) do
					if multipliers[tostring(child.Name)] ~= nil then
						active_multipliers = multipliers[tostring(child.Name)]
					end
				end
			end
			
			local tween_info = TweenInfo.new(.3, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, 0, false)
			local tween = tween_service:Create(camera, tween_info, {FieldOfView = base_fov-(20*active_multipliers)})
			tween:Play()
			tween.Completed:Connect(function() tween:Destroy() end)
		end
	else
		script.Parent.Parent.Parent.Parent.Camera_Settings.Aiming.Value = false
		return
	end
end)

-- Aiming using keyboard
local aiming_bool = false
user_input_service.InputBegan:Connect(function(inp, gpe)
	
	if gpe == false and gun ~= nil and gun.Parent == player.Character then
		if inp.UserInputType == Enum.UserInputType.MouseButton2 then
			if active == false and aiming_bool == false then
				aiming_bool = true
				scope_event:FireServer(true, tostring(gun.Name))
				if leftHandBooleanValue.Value == true then
					humanoid.CameraOffset = Vector3.new(-.5, 0, humanoid.CameraOffset.Z)
				else
					humanoid.CameraOffset = Vector3.new(.5, 0, humanoid.CameraOffset.Z)
				end
				active = true
				if camera.FieldOfView ~= base_fov then
				else
					local active_multipliers = 1
					local _tool_ = game.Players.LocalPlayer.Character:FindFirstChildWhichIsA("Tool")
					if _tool_ == nil then
					else
						for i, child in pairs(_tool_:GetChildren()) do
							if multipliers[tostring(child.Name)] ~= nil then
								active_multipliers = multipliers[tostring(child.Name)]
							end
						end
					end
					local tween_info = TweenInfo.new(.3, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, 0, false)
					local tween = tween_service:Create(camera, tween_info, {FieldOfView = base_fov-(20*active_multipliers)})
					tween:Play()
					tween.Completed:Connect(function() tween:Destroy() end)
				end
			end
		end
	end
end)
user_input_service.InputEnded:Connect(function(inp, gpe)
	if gpe == false and gun ~= nil and gun.Parent == player.Character then
		if inp.UserInputType == Enum.UserInputType.MouseButton2 then
			if active == true and aiming_bool == true then
				scope_event:FireServer(false, tostring(gun.Name))
				if leftHandBooleanValue.Value == true then
					humanoid.CameraOffset = Vector3.new(-.5, 0, humanoid.CameraOffset.Z)
				else
					humanoid.CameraOffset = Vector3.new(.5, 0, humanoid.CameraOffset.Z)
				end
				active = false
				camera.FieldOfView = base_fov
				aiming_bool = false
			end
		end
	end
end)




local scoped = {
	"Pistol",
	"Admin Weapon",
	"SMG",
	"AR",
	"Dragunov"
}


local run_service = game:GetService("RunService")

run_service.Stepped:Connect(function()
	if active == true then
		if leftHandBooleanValue.Value == true then
			humanoid.CameraOffset = Vector3.new(-1, 0, humanoid.CameraOffset.Z)
		else
			humanoid.CameraOffset = Vector3.new(1, 0, humanoid.CameraOffset.Z)
		end
		
	end
end)
run_service.RenderStepped:Connect(function()
	if active == true then
		if leftHandBooleanValue.Value == true then
			humanoid.CameraOffset = Vector3.new(-1, 0, humanoid.CameraOffset.Z)
		else
			humanoid.CameraOffset = Vector3.new(1, 0, humanoid.CameraOffset.Z)
		end
	end
end)
run_service.Heartbeat:Connect(function()
	if active == true then
		if leftHandBooleanValue.Value == true then
			humanoid.CameraOffset = Vector3.new(-1, 0, humanoid.CameraOffset.Z)
		else
			humanoid.CameraOffset = Vector3.new(1, 0, humanoid.CameraOffset.Z)
		end
	end
end)


button.Parent:GetPropertyChangedSignal("Visible"):Connect(function()
	camera.FieldOfView = base_fov
	if gun ~= nil then
		scope_event:FireServer(false, tostring(gun.Name))
		if leftHandBooleanValue.Value == true then
			humanoid.CameraOffset = Vector3.new(-.5, 0, humanoid.CameraOffset.Z)
		else
			humanoid.CameraOffset = Vector3.new(.5, 0, humanoid.CameraOffset.Z)
		end
		gun = nil
	end

	active = false
	
	local found = false
	for i, child in pairs(player.Character:GetChildren()) do
		if table.find(scoped, tostring(child.Name)) ~= nil then
			found = true
			gun = child
		end
	end
	if found == false then
		button.Visible = false
	else
		button.Visible = true
	end
end)
button.MouseButton1Click:Connect(function()
	if active == false then
		scope_event:FireServer(true, tostring(gun.Name))
		humanoid.CameraOffset = Vector3.new(.5, 0, 0)
		active = true
		if camera.FieldOfView ~= base_fov then
		else
			local active_multipliers = 1
			local _tool_ = game.Players.LocalPlayer.Character:FindFirstChildWhichIsA("Tool")
			if _tool_ == nil then
			else
				for i, child in pairs(_tool_:GetChildren()) do
					if multipliers[tostring(child.Name)] ~= nil then
						active_multipliers = multipliers[tostring(child.Name)]
					end
				end
			end
			local tween_info = TweenInfo.new(.3, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, 0, false)
			local tween = tween_service:Create(camera, tween_info, {FieldOfView = base_fov-(20*active_multipliers)})
			tween:Play()
			tween.Completed:Connect(function() tween:Destroy() end)
		end
	else
		scope_event:FireServer(false, tostring(gun.Name))
		humanoid.CameraOffset = Vector3.new(.5, 0, 0)
		active = false
		camera.FieldOfView = base_fov
	end
end)

user_input_service.InputBegan:Connect(function(gameProccessedEvent, gm)
	if gameProccessedEvent.KeyCode == Enum.KeyCode.E and script.Parent.Visible == true and gm == false and gun~=nil then
		if active == false then
			scope_event:FireServer(true, tostring(gun.Name))
			humanoid.CameraOffset = Vector3.new(.5, 0, 0)
			active = true	
			if camera.FieldOfView ~= base_fov then
			else
				local active_multipliers = 1
				local _tool_ = game.Players.LocalPlayer.Character:FindFirstChildWhichIsA("Tool")
				if _tool_ == nil then
				else
					for i, child in pairs(_tool_:GetChildren()) do
						if multipliers[tostring(child.Name)] ~= nil then
							active_multipliers = multipliers[tostring(child.Name)]
						end
					end
				end
				local tween_info = TweenInfo.new(.3, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, 0, false)
				local tween = tween_service:Create(camera, tween_info, {FieldOfView = base_fov-(20*active_multipliers)})
				tween:Play()
				tween.Completed:Connect(function() tween:Destroy() end)
			end
		else
			scope_event:FireServer(false, tostring(gun.Name))
			humanoid.CameraOffset = Vector3.new(0, 0, 0)
			active = false
			camera.FieldOfView = base_fov
		end
	end
end)


script.Parent.Parent:GetPropertyChangedSignal("Visible"):Connect(function()
	
	if device_type.Value == "PC" then
		script.Parent.Text = ""
		script.Parent.BackgroundTransparency = 1
		script.Parent.Interactable = false
	elseif device_type.Value == "Mobile" then
		script.Parent.Text = "Aim"
		script.Parent.BackgroundTransparency = 0
		script.Parent.Interactable = true
	end
	if device_type.Value == "N/A" then
		return
	end
	if user_input_service.TouchEnabled and not user_input_service.KeyboardEnabled and not user_input_service.MouseEnabled then
		script.Parent.Text = "Aim"
		script.Parent.BackgroundTransparency = 0
		script.Parent.Interactable = true
	elseif not user_input_service.TouchEnabled and user_input_service.KeyboardEnabled and user_input_service.MouseEnabled then
		script.Parent.Text = ""
		script.Parent.BackgroundTransparency = 1
		script.Parent.Interactable = false
	end
end)
