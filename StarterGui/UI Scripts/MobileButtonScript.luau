local current_base_event = game.ReplicatedStorage:FindFirstChild("System_Gun_Button", true)
local current_base_event_invoke = game.ReplicatedStorage:FindFirstChild("System_Gun_Button_Invoke", true)

local button = script.Parent
--local button2 = script.Parent.Parent.FireButton2
local currentButtonColor = button.BackgroundColor3
local isIn = false
--local isIn2 = false
local fired = false
local tweenService = game:GetService("TweenService")

local wt = 1
local ts = tweenService:Create(button,TweenInfo.new(wt * 0.65, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, -1, true), {BackgroundColor3 = Color3.new(0.654902, 0.576471, 0.435294)})

local condition_turret_event = game.ReplicatedStorage:FindFirstChild("FireSystem_Get_Camera", true)
local condition_turret = false
condition_turret_event.OnClientEvent:Connect(function()
	if condition_turret == false then
		condition_turret = true
	else
		condition_turret = false
	end
end)

local buttonActive = false

button.MouseEnter:Connect(function()
	isIn = true
	buttonActive=true
	local plr = game.Players.LocalPlayer
	local char = plr.Character
	local foundItem = nil
	for i, child in pairs(char:GetChildren()) do
		if child:IsA("Tool") then
			if child:FindFirstChild("SystemValues") ~= nil and foundItem == nil then
				foundItem = child
			end
		end
	end
	if condition_turret == true then
		local current_seat = game.Players.LocalPlayer.Character.Humanoid.SeatPart
		if current_seat == nil then
			return
		else
			foundItem = current_seat.Parent
		end
	end
	if foundItem == nil then
		return
	end
	local waitT = foundItem:FindFirstChild("SystemValues"):FindFirstChild("WaitTime")
	if wt ~= waitT.Value then
		ts:Cancel()
		ts = tweenService:Create(button,TweenInfo.new(waitT.Value * 0.65, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, -1, true), {BackgroundColor3 = Color3.new(0.654902, 0.576471, 0.435294)})
		wt = waitT.Value
	end
		--local ts2 = tweenService:Create(button2,TweenInfo.new(waitT.Value * 0.65, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, -1, true), {BackgroundColor3 = Color3.new(0.654902, 0.576471, 0.435294)})
	--ts2:Play()
	if ts.PlaybackState == Enum.PlaybackState.Playing then
	else
		ts:Play()
	end
	--current_base_event:FireServer(foundItem.Barrel.CFrame, tostring(foundItem.Name))
	if foundItem.Name == "Turret" then
		current_base_event:FireServer(foundItem)	
	else
		current_base_event:FireServer(tostring(foundItem.Name))		
	end

	--ts2:Cancel()
	
	button.BackgroundColor3 = currentButtonColor
	--button2.BackgroundColor3 = currentButtonColor
	local x=0
	while buttonActive==true do
		local vector = Vector3.new(0,0,0)
		if tostring(foundItem.SystemValues.Reloading.Value) == "Reloading" or tostring(foundItem.SystemValues.Reloading.Value) == "True" or tonumber(foundItem.SystemValues.CurrentAmmo.Value) < 1 then
			task.wait(0.25)
			x=0
		end
		vector=game.Players.LocalPlayer.Character.Humanoid.CameraOffset:Lerp(Vector3.new(0, 0, -x/15), .25)
		game.Players.LocalPlayer.Character.Humanoid.CameraOffset=vector
		task.wait(waitT.Value)
		if x<25 then
			x+=1
		end
	end
end)
button.MouseLeave:Connect(function()
	current_base_event_invoke:FireServer()
	isIn = false
	buttonActive=false
	ts:Cancel()
end)
--button2.MouseLeave:Connect(function()
	--isIn2 = false
--end)
local user_input_service = game:GetService("UserInputService")
local device_type = script.Parent.Parent.Parent.Parent.Camera_Settings.DeviceType
script.Parent.Parent:GetPropertyChangedSignal("Visible"):Connect(function()
	task.wait(1)
	if device_type.Value == "PC" then
		script.Parent.Text = ""
		script.Parent.BackgroundTransparency = 1
		script.Parent.Interactable = false
	elseif device_type.Value == "Mobile" then
		script.Parent.Text = "Shoot - Fire"
		script.Parent.BackgroundTransparency = 0
		script.Parent.Interactable = true
	end
	if device_type.Value == "N/A" then
		return
	end
	if user_input_service.TouchEnabled and not user_input_service.KeyboardEnabled and not user_input_service.MouseEnabled then
		script.Parent.Text = "Shoot - Fire"
		script.Parent.BackgroundTransparency = 0
		script.Parent.Interactable = true
	elseif not user_input_service.TouchEnabled and user_input_service.KeyboardEnabled and user_input_service.MouseEnabled then
		
		script.Parent.Text = ""
		script.Parent.BackgroundTransparency = 1
		script.Parent.Interactable = false
	end
end)
