local userinputservice = game:GetService("UserInputService")
local usergamesettings = UserSettings():GetService("UserGameSettings")
local camera_sensitivity = script.Camera_Sensitivity
local aiming_sensitivity = script.Aiming_Sensitivity
local mds = camera_sensitivity.Value/usergamesettings.MouseSensitivity
userinputservice.MouseDeltaSensitivity = mds
local aiming = false

script.Aiming:GetPropertyChangedSignal("Value"):Connect(function()
	aiming = script.Aiming.Value
	if aiming==true then
		mds = aiming_sensitivity.Value/usergamesettings.MouseSensitivity
		userinputservice.MouseDeltaSensitivity = mds
	else
		mds = camera_sensitivity.Value/usergamesettings.MouseSensitivity
		userinputservice.MouseDeltaSensitivity = mds
	end
	
end)
camera_sensitivity.Changed:Connect(function()
	if aiming == true then
		
		mds = aiming_sensitivity.Value/usergamesettings.MouseSensitivity
		userinputservice.MouseDeltaSensitivity = mds
		return
	end
	mds = camera_sensitivity.Value/usergamesettings.MouseSensitivity
	userinputservice.MouseDeltaSensitivity = mds
end)

usergamesettings:GetPropertyChangedSignal("MouseSensitivity"):Connect(function()
	if aiming == true then
		mds = aiming_sensitivity.Value/usergamesettings.MouseSensitivity
		userinputservice.MouseDeltaSensitivity = mds
		return
	end
	mds = camera_sensitivity.Value/usergamesettings.MouseSensitivity
	userinputservice.MouseDeltaSensitivity = mds
end)

