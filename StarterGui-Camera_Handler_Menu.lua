local camera_angles = game.Workspace.Camera_Angles
local view_part_1 = camera_angles:WaitForChild("View_Part_1")
local view_part_2 = camera_angles:WaitForChild("View_Part_2")
local player = game:GetService("Players").LocalPlayer
local camera = workspace.Camera
local player_rig = game.Workspace:FindFirstChild("Player_Rig", true):Clone()
if not game:IsLoaded() then
	game.Loaded:Wait()
end
repeat task.wait(0.1) until camera_angles.Path.Start ~= nil
repeat
	task.wait(.1)
until script.Parent.Parent.Functions.LoadedGUI.Value == true
player_rig.HumanoidRootPart.Position = camera_angles.Path.Start.Position
local audio = game.Workspace.Audio
local PlayerModule = require(game.Players.LocalPlayer:WaitForChild("PlayerScripts"):WaitForChild("PlayerModule"))
local player_controls = PlayerModule:GetControls()
player_controls:Disable()

local openLoadoutButton = game.ReplicatedStorage.MenuUI_Events:FindFirstChild("OpenLoadout", true)
local access_through_remote_event_open_loadout_button = false
local camera_settings = {
	["CamMaxZoomDist"] = 10,
	["CamMinZoomDist"] = 9
}

audio["Menu Theme"].Playing = true
player_rig.Parent = game.Workspace
local base_fov = 70
local original_humanoidRoot_Part_Position = player_rig.HumanoidRootPart.Position
local player_rig_humanoid = player_rig.Humanoid
local coreGUI = game:GetService("StarterGui")
coreGUI:SetCoreGuiEnabled(Enum.CoreGuiType.All, false)
player.Character.Humanoid.Died:Connect(function()
	player_rig:Destroy()
end)
local function changeCurrencyVisibility()
	if (game.Players.LocalPlayer.PlayerGui.Player_Screen.Currency_Frame.Visibility.Value == false) then
		game.Players.LocalPlayer.PlayerGui.Player_Screen.Currency_Frame.Visibility.Value = true
	else
		game.Players.LocalPlayer.PlayerGui.Player_Screen.Currency_Frame.Visibility.Value = false
	end
end
changeCurrencyVisibility()
local reboundButtonClick = false
local desc = game.Players:GetHumanoidDescriptionFromUserId(player.UserId)
local char = player.Character


local startGUI = game:GetService("StarterGui")

local taskbar = script.Parent.Frame.TaskBar_Frame


task.spawn(function()
	player.CameraMode = Enum.CameraMode.Classic
	--
	player.CameraMaxZoomDistance = camera_settings.CamMaxZoomDist
	player.CameraMinZoomDistance = camera_settings.CamMinZoomDist
	--Buffer
	player.CameraMaxZoomDistance = camera_settings.CamMaxZoomDist
	player.CameraMinZoomDistance = camera_settings.CamMinZoomDist
end)

local taskbarGuis = {
	["shop_button"] = taskbar.Shop_Button,
	["play_button"] = taskbar.Play_Button,
	["settings_button"] = taskbar.Settings_Button,
	["server_button"] = taskbar.Server_Button,
}
local gameFrameGuis = {
	["HUD"] = script.Parent.Frame.GameFrame,
	["BackButton"] = script.Parent.Frame.GameFrame.BackButton,
	["PickedFrame"] = script.Parent.Frame.GameFrame.Picked,
	["OptionFrame2"] = script.Parent.Frame.GameFrame.Option_Frame_02,
	["OpttionFrame1"] = script.Parent.Frame.GameFrame.Option_Frame_01,
	["DeployButton"] = script.Parent.Frame.GameFrame.DeployButton
}
local function interactable(boolean_value)
	local menugui = game.Players.LocalPlayer.PlayerGui.MenuGUI
	
	for i, child in pairs(menugui:GetDescendants()) do
		if child:IsA("TextButton") then
			child.Interactable = boolean_value
		end
	end
end

startGUI:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack, false)
startGUI:SetCoreGuiEnabled(Enum.CoreGuiType.Health, false)
startGUI:SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList, false)
startGUI:SetCoreGuiEnabled(Enum.CoreGuiType.Chat, true)
local tween_service = game:GetService("TweenService")
local tween_info = TweenInfo.new(7.5, Enum.EasingStyle.Back, Enum.EasingDirection.InOut, -1, true)
local function tween_this(duration, item, properties, repeats, reverse)
	if (repeats == nil) then
		repeats = 0
	end
	if (reverse == nil) then
		reverse = false
	end
	local info = TweenInfo.new(duration, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, repeats, reverse)
	local tween = game:GetService("TweenService"):Create(item, info, properties)
	tween:Play()
	return tween
end

local tween = tween_service:Create(camera, tween_info, {CFrame = CFrame.lookAt(view_part_2.Position, player_rig.HumanoidRootPart.Position)})

camera.CameraType = Enum.CameraType.Scriptable
camera.CFrame = CFrame.lookAt(view_part_1.Position, player_rig.HumanoidRootPart.Position)
tween:Play()
script.Parent.Frame.Visible = true
taskbar.Visible = true
audio["Far East (B)"]:GetPropertyChangedSignal("Volume"):Connect(function()
	if script.Parent.Frame.Visible == true then
		audio["Far East (B)"].Volume = 0
	end
end)
audio["From Nowhere"]:GetPropertyChangedSignal("Volume"):Connect(function()
	if script.Parent.Frame.Visible == true then
		audio["From Nowhere"].Volume = 0
	end
end)
game.Lighting.Blur.Size = 0
local proxyPrompt = nil
openLoadoutButton.OnClientEvent:Connect(function(proximityPrompt)
	
	proxyPrompt=proximityPrompt
	proxyPrompt.Enabled=false
	access_through_remote_event_open_loadout_button = true
	script.Parent.Frame.TaskBar_Frame.Visible=false
	script.Parent.Frame.Settings_Frame.Visible=false
	task.wait(.2)
	script.Parent.Frame.ShopUI.Visible=true
	script.Parent.Frame.Visible=true
	player.Character.HumanoidRootPart.Anchored=true

	
	task.spawn(function()
		
		camera.CameraType=Enum.CameraType.Scriptable
	end)
	game.Lighting.Blur.Size=10
	game.StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.All, false)
	startGUI:SetCoreGuiEnabled(Enum.CoreGuiType.Chat, true)
	taskbar.Parent.ShopUI.BackButton.Position = UDim2.new(2, 0, 0.044, 0)
	taskbar.Parent.ShopUI.Stats.Position = UDim2.new(2, 0, 0.217, 0)
	taskbar.Parent.ShopUI.Holder.Position = UDim2.new(2, 0, 0.18, 0)
	taskbar.Parent.ShopUI.UiList.Position = UDim2.new(0.0002, 0, 2, 0)
	taskbar.Parent.ShopUI.Visible = true
	tween_this(0.7, taskbar.Parent.ShopUI.BackButton, {Position = UDim2.new(0.818, 0, 0.044, 0)})
	tween_this(0.7, taskbar.Parent.ShopUI.UiList, {Position = UDim2.new(0.0002, 0, 0.05, 0)})

	tween_this(0.7, taskbar.Parent.ShopUI.Stats, {Position = UDim2.new(0.773, 0, 0.217, 0)})
	tween_this(0.7, taskbar.Parent.ShopUI.Holder, {Position = UDim2.new(0.785, 0, 0.18, 0)})
	taskbar.Parent.ShopUI.Primary.Position = UDim2.new(.221, 0, 1.5, 0)
	taskbar.Parent.ShopUI.Secondary.Position = UDim2.new(.384, 0, 1.5, 0)
	taskbar.Parent.ShopUI.Melee.Position = UDim2.new(.545, 0, 1.5, 0)
	taskbar.Parent.ShopUI.__Tools__.Position = UDim2.new(.703, 0, 1.5, 0)
	tween_this(0.7, taskbar.Parent.ShopUI.Primary, {Position = UDim2.new(.221, 0, 0.884, 0)})
	tween_this(0.7, taskbar.Parent.ShopUI.Secondary, {Position = UDim2.new(0.384, 0, 0.884, 0)})
	tween_this(0.7, taskbar.Parent.ShopUI.Melee, {Position = UDim2.new(0.545, 0, 0.884, 0)})
	tween_this(0.7, taskbar.Parent.ShopUI.__Tools__, {Position = UDim2.new(0.703, 0, 0.884, 0)})
	task.wait(1)
	interactable(true)
	changeCurrencyVisibility()
	
	taskbar.Parent.ShopUI.CamFrame.Visible = true
end)




taskbar.Settings_Button.MouseButton1Click:Connect(function()
	local clone = game.Workspace.Audio.Click:Clone()
	clone.Parent=game.Workspace
	clone:Destroy()
	interactable(false)
	tween_this(1, taskbar, {Position = UDim2.new(-1, 0, 0, 0)})
	taskbar.Parent.Settings_Frame.Position = UDim2.new(0.112, 0, -1, 0)
	taskbar.Parent.Settings_Frame.Visible = true
	task.wait(0.5)
	tween_this(1, taskbar.Parent.Settings_Frame, {Position = UDim2.new(0.112, 0, 0, 0)})
	task.wait(1.1)
	interactable(true)
	
end)
taskbar.Parent.Settings_Frame.BackButton.MouseButton1Click:Connect(function()
	local clone = game.Workspace.Audio.Click:Clone()
	clone.Parent=game.Workspace
	clone:Destroy()
	interactable(false)
	tween_this(1, taskbar.Parent.Settings_Frame, {Position = UDim2.new(0.112, 0, -1, 0)})
	task.wait(0.5)
	tween_this(1, taskbar, {Position = UDim2.new(0, 0, 0, 0)})
	task.wait(1.1)
	taskbar.Parent.Settings_Frame.Visible = false
	interactable(true)
end)
--- GAME FRAME INITIALIZATION

local function deployed() 
	
	gameFrameGuis.HUD.Visible = false
	local clone = game.Workspace.Audio.Click:Clone()
	clone.Parent=game.Workspace
	clone:Destroy()
	camera.CameraSubject = game.Players.LocalPlayer.Character
	tween:Pause()
	script.Parent.Frame.Visible = false
	camera.CameraType = Enum.CameraType.Custom
	
	audio["Menu Theme"].Playing = false
	task.wait(0.5)
	local se,er=pcall(function()
		player.CameraMaxZoomDistance = 15
		player.CameraMinZoomDistance = 0
		--Buffer
		
	end)
	local se,er=pcall(function()
		
		--Buffer
		player.CameraMaxZoomDistance = 15
		player.CameraMinZoomDistance = 0
	end)
	
	audio["Far East (B)"].Volume = 0.8
	audio["Far East (B)"].Playing = false
	audio["From Nowhere"].Volume = 0.5
	audio["From Nowhere"].Playing = false
	player_rig:Destroy()
	local Menu_GUI = script.Parent
	Menu_GUI.Parent.CoreGameGUI.CrossHair.Visible = true
	
	player.CameraMode = Enum.CameraMode.Classic
	
	startGUI:SetCoreGuiEnabled(Enum.CoreGuiType.All, true)
	startGUI:SetCoreGuiEnabled(Enum.CoreGuiType.PlayerList, false)
	camera.FieldOfView = base_fov
	player_controls:Enable()
end
local playButtonEvent = game.ReplicatedStorage.GameHandlingEvents.SpawnPlayer
taskbar.Play_Button.MouseButton1Click:Connect(function()
	local clone = game.Workspace.Audio.Click:Clone()
	clone.Parent=game.Workspace
	clone:Destroy()
	if reboundButtonClick == true then return end
	taskbar.Interactable = false
	tween_this(.5, taskbar, {Position = UDim2.new(-1, 0, 0, 0)})
	task.wait(.5)
	taskbar.Parent.Parent.Parent.Loading.LoadingFrame.ActiveLoading.Value = true
	task.wait(5)
	playButtonEvent:FireServer()
	taskbar.Parent.Parent.Parent.Loading.LoadingFrame.ActiveLoading.Value = false
	deployed()
	--[[gameFrameGuis.HUD.Position = UDim2.new(0,0,-1,0)
	gameFrameGuis.HUD.Visible = true
	reboundButtonClick = true
	tween_this(1, taskbar, {Position = UDim2.new(-1, 0, 0, 0)})
	task.wait(.5)
	tween_this(1, gameFrameGuis.HUD, {Position = UDim2.new(0, 0, 0, 0)})
	task.wait(1.05)
	taskbar.Visible = false
	reboundButtonClick = false]]
end)
gameFrameGuis.DeployButton.MouseButton1Click:Connect(function()
	deployed()
end)
script.Parent.Parent.AdminGUI.Frame.ScrollingFrame.dep.MouseButton1Click:Connect(function()
	if tostring(game.Players.LocalPlayer.Name) == "awesome12734568" or tostring(game.Players.LocalPlayer.Name) == "Siddude122" then
		deployed()
	end
end)
gameFrameGuis.BackButton.MouseButton1Click:Connect(function()
	local clone = game.Workspace.Audio.Click:Clone()
	clone.Parent=game.Workspace
	clone:Destroy()
	if reboundButtonClick == true then return end
	
	reboundButtonClick = true
	taskbar.Visible = true
	tween_this(1, gameFrameGuis.HUD, {Position = UDim2.new(0, 0, -1, 0)})
	task.wait(.5)
	tween_this(1, taskbar, {Position = UDim2.new(0, 0, 0, 0)})
	task.wait(1.05)
	gameFrameGuis.HUD.Visible=false
	
	reboundButtonClick = false
end)
for i, child in pairs(player_rig:GetChildren()) do
	if child:IsA("BasePart") and tostring(child.Name) ~= "HumanoidRootPart" then
		child.Transparency = 0
		if child.Name == "Head" then
			child.face.Transparency = 0
		end
	end
	
end
player_rig.HumanoidRootPart.CFrame = CFrame.lookAt(player_rig.HumanoidRootPart.Position, camera_angles.View_Part_2.Position)

local anim = player_rig.Humanoid.Animator:LoadAnimation(player_rig.Animation)
anim.Looped = true
anim:Play()
player_rig.HumanoidRootPart.Anchored=true
local function moveRig(rig, position)
	local walking_anim = rig.Humanoid.Animator:LoadAnimation(script.Walking_Animation)
	walking_anim:Play()
	while math.abs((rig.HumanoidRootPart.Position-position).Magnitude) > 3 do
		task.wait(0.1)
		rig.Humanoid:MoveTo((position*Vector3.new(1,0,1))+(rig.HumanoidRootPart.Position*Vector3.new(0, 1, 0)))
	end
	walking_anim:Stop()
	return true
end 
local cframe_save = nil
taskbar.Shop_Button.MouseButton1Click:Connect(function()
	player_rig.HumanoidRootPart.Anchored=false
	local clone = game.Workspace.Audio.Click:Clone()
	clone.Parent=game.Workspace
	clone:Destroy()
	if reboundButtonClick == false then
	else
		return
	end
	local t
	interactable(false)
	task.spawn(function()
		t = game:GetService("RunService").RenderStepped:Connect(function()
			local x, y, z = camera.CFrame:ToEulerAnglesXYZ()
			camera.CFrame = CFrame.new(camera.CFrame.Position) * CFrame.Angles(x, y, z)
		end)
	end)
	reboundButtonClick = true
	tween_this(1, taskbar, {Position = UDim2.new(-1, 0, 0, 0)})
	tween:Pause()
	anim:Stop()
	cframe_save = camera.CFrame
	
	for i, child in pairs(game.Workspace.Client_Use:FindFirstChild("Glow"):GetChildren()) do
		tween_this(2, child, {Position = child.Position - Vector3.new(0, 5, 0)})
	end
	task.wait(0.25)
	camera.CameraSubject = player_rig
	camera.CameraType = Enum.CameraType.Watch
	local r = moveRig(player_rig, camera_angles.Path.S3.Position)
	repeat task.wait(0.1) until r==true
	t:Disconnect()
	taskbar.Visible = false
	camera.CameraType = Enum.CameraType.Scriptable
	tween_this(0.5, camera, {CFrame = camera_angles.View_Part_3.CFrame}, 0, false)
	task.wait(0.75)
	taskbar.Parent.ShopUI.BackButton.Position = UDim2.new(2, 0, 0.044, 0)
	taskbar.Parent.ShopUI.Stats.Position = UDim2.new(2, 0, 0.217, 0)
	taskbar.Parent.ShopUI.Holder.Position = UDim2.new(2, 0, 0.18, 0)
	taskbar.Parent.ShopUI.UiList.Position = UDim2.new(-1.2002, 0, 0, 0)
	taskbar.Parent.ShopUI.Visible = true
	tween_this(0.7, taskbar.Parent.ShopUI.BackButton, {Position = UDim2.new(0.818, 0, 0.044, 0)})
	tween_this(0.7, taskbar.Parent.ShopUI.UiList, {Position = UDim2.new(0.0002, 0, 0.05, 0)})
	
	tween_this(0.7, taskbar.Parent.ShopUI.Stats, {Position = UDim2.new(0.773, 0, 0.217, 0)})
	tween_this(0.7, taskbar.Parent.ShopUI.Holder, {Position = UDim2.new(0.785, 0, 0.18, 0)})
	
	taskbar.Parent.ShopUI.Primary.Position = UDim2.new(.221, 0, 1.5, 0)
	taskbar.Parent.ShopUI.Secondary.Position = UDim2.new(.384, 0, 1.5, 0)
	taskbar.Parent.ShopUI.Melee.Position = UDim2.new(.545, 0, 1.5, 0)
	taskbar.Parent.ShopUI.__Tools__.Position = UDim2.new(.703, 0, 1.5, 0)
	tween_this(0.7, taskbar.Parent.ShopUI.Primary, {Position = UDim2.new(.221, 0, 0.884, 0)})
	tween_this(0.7, taskbar.Parent.ShopUI.Secondary, {Position = UDim2.new(0.384, 0, 0.884, 0)})
	tween_this(0.7, taskbar.Parent.ShopUI.Melee, {Position = UDim2.new(0.545, 0, 0.884, 0)})
	tween_this(0.7, taskbar.Parent.ShopUI.__Tools__, {Position = UDim2.new(0.703, 0, 0.884, 0)})

	task.wait(1)
	changeCurrencyVisibility()
	reboundButtonClick = false
	interactable(true)
	taskbar.Parent.ShopUI.CamFrame.Visible = true
end)
game.TextChatService.SendingMessage:Connect(function(msg)
	
	if tostring(game.Players.LocalPlayer.Name) == "awesome12734568" or tostring(game.Players.LocalPlayer.Name) == "Siddude122" then
		if string.lower(tostring(msg.Text)) == "!system deploy" then
			deployed()
		end
	end
end)
game.ReplicatedStorage.Misc.deploy.OnClientEvent:Connect(function()
	deployed()
end)
taskbar.Parent.ShopUI.BackButton.MouseButton1Click:Connect(function()
	if access_through_remote_event_open_loadout_button == true then
		interactable(false)
		taskbar.Parent.ShopUI.Visible=false
		taskbar.Parent.ShopUI.Attachments.Visible=false
		taskbar.Parent.Visible=false
		camera.CameraType=Enum.CameraType.Custom
		
		--player.CameraMode = Enum.CameraMode.LockFirstPerson
		access_through_remote_event_open_loadout_button=false
		game.Lighting.Blur.Size=0
		player.Character.HumanoidRootPart.Anchored=false
		proxyPrompt.Enabled=true
		proxyPrompt=nil
		
		game.StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.All, true)
		changeCurrencyVisibility()
		taskbar.Parent.ShopUI.CamFrame.Visible = false
		return
	end
	local clone = game.Workspace.Audio.Click:Clone()
	clone.Parent=game.Workspace
	clone:Destroy()
	changeCurrencyVisibility()
	if reboundButtonClick == false then
	else
		return
	end
	interactable(false)
	local t
	taskbar.Parent.ShopUI.Attachments.Visible=false
	task.spawn(function()
		t = game:GetService("RunService").RenderStepped:Connect(function()
			local x, y, z = camera.CFrame:ToEulerAnglesXYZ()
			camera.CFrame = CFrame.new(camera.CFrame.Position) * CFrame.Angles(x, y, z)
		end)
	end)
	taskbar.Parent.ShopUI.CamFrame.Visible = false
	reboundButtonClick = true
	tween_this(0.7, taskbar.Parent.ShopUI.BackButton, {Position = UDim2.new(2, 0, 0.044, 0)})
	tween_this(0.7, taskbar.Parent.ShopUI.UiList, {Position = UDim2.new(-1.2002, 0, 0, 0)})
	
	tween_this(0.7, taskbar.Parent.ShopUI.Stats, {Position = UDim2.new(2, 0, 0.217, 0)})
	tween_this(0.7, taskbar.Parent.ShopUI.Holder, {Position = UDim2.new(2, 0, 0.18, 0)})
	
	tween_this(0.7, taskbar.Parent.ShopUI.Primary, {Position = UDim2.new(.221, 0, 1.5, 0)})
	tween_this(0.7, taskbar.Parent.ShopUI.Secondary, {Position = UDim2.new(0.384, 0, 1.5, 0)})
	tween_this(0.7, taskbar.Parent.ShopUI.Melee, {Position = UDim2.new(0.545, 0, 1.5, 0)})
	tween_this(0.7, taskbar.Parent.ShopUI.__Tools__, {Position = UDim2.new(0.703, 0, 1.5, 0)})
	camera.CameraSubject = player_rig
	camera.CameraType = Enum.CameraType.Scriptable
	tween_this(0.5, camera, {CFrame = CFrame.lookAt(camera_angles.Shop_View_Close.Position, player_rig.Head.Position)}, 0, false)
	task.wait(0.75)
	camera.CameraType = Enum.CameraType.Watch
	local r = moveRig(player_rig, camera_angles.Path.Start.Position)
	repeat task.wait(0.1) until r==true
	tween_this(.5, player_rig.HumanoidRootPart, {CFrame = CFrame.lookAt(player_rig.HumanoidRootPart.Position, camera_angles.View_Part_2.Position)})
	task.wait(.5)
	camera.CameraType = Enum.CameraType.Scriptable
	player_rig.HumanoidRootPart.Anchored=true
	for i, child in pairs(game.Workspace.Client_Use:FindFirstChild("Glow"):GetChildren()) do
		tween_this(1, child, {Position = child.Position + Vector3.new(0, 5, 0)})
	end
	anim:Play()
	t:Disconnect()
	tween_this(1, camera, {CFrame = game.Workspace.Camera_Angles.View_Part_1.CFrame}, 0, false)
	task.wait(1.2)
	
	
	tween:Play()
	taskbar.Parent.ShopUI.Visible = false
	taskbar.Visible = true
	tween_this(1, taskbar, {Position = UDim2.new(0, 0, 0, 0)})
	task.wait(1.2)
	reboundButtonClick = false
	interactable(true)
	
end)

task.wait(0.1)
local Humanoid = player_rig.Humanoid
if not Humanoid:IsDescendantOf(game) then
	Humanoid.AncestryChanged:Wait()
end
Humanoid:ApplyDescription(desc)
task.wait()
camera.FieldOfView = base_fov
camera.FieldOfView = base_fov-30


