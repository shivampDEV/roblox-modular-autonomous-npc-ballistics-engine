if not game:IsLoaded() then
	game.Loaded:Wait()
end
local cutscene_event = game.ReplicatedStorage.CutsceneInvoke.CutsceneInvoke
local camera = game.Workspace.CurrentCamera
local playerGui = game.Players.LocalPlayer.PlayerGui
local starterGui = game:GetService("StarterGui")
local cutscene_folder = game.ReplicatedStorage.Cutscenes
local display_text = script.Parent.Frame.DisplayText
local anim_module = require(script.Animation_Module)
local run_service = game:GetService("RunService")
local function turnOnCamera(condition:boolean)
	if condition == true then
		camera.CameraType = Enum.CameraType.Scriptable
	else
		camera.CameraType = Enum.CameraType.Custom
	end
end

local function TypeText(text, speed)
	local textLabel = display_text
	textLabel.RichText = true
	textLabel.Text = text
	
	textLabel.MaxVisibleGraphemes = 0
	
	local length = utf8.len(text) or #text
	
	for i = 1, length do
		textLabel.MaxVisibleGraphemes = i
		task.wait(speed/length)
	end
end
local function Color3ToHex(color)
	return string.format(
		"#%02X%02X%02X",
		math.floor(color.R * 255),
		math.floor(color.G * 255),
		math.floor(color.B * 255)
	)
end
function turnOnGUIS()
	starterGui:SetCoreGuiEnabled(Enum.CoreGuiType.All, true)
end
function turnOffGUIS()
	starterGui:SetCoreGuiEnabled(Enum.CoreGuiType.All, false)
end
function enableLoadingScreen(condition:boolean)
	script.Parent.Parent.Loading.LoadingFrame.ActiveLoading.Value = condition
end
function clearText()
	display_text.Text = ""
end
function showText()
	display_text.Visible = true
end
function hideText()
	display_text.Visible = false
end
local cutsceneFrames = {}

cutsceneFrames["The Cliff Start"] = function()
	turnOffGUIS()
	local __cutscene__ = cutscene_folder["The Cliff Start"]
	turnOnCamera(true)
	camera.CFrame = __cutscene__.View1.CFrame
	clearText()
	showText()
	TypeText("The <font color='" .. Color3ToHex(Color3.fromRGB(95, 82, 33)).."'>Cliff.</font>", 3)
	task.wait(.1)
	clearText()
	camera.CFrame = __cutscene__.View2.CFrame
	TypeText("Your objective.", 2)
	task.wait(.1)
	camera.CFrame = __cutscene__.View3.CFrame
	clearText()
	task.spawn(function()
		TypeText("<font color='" .. Color3ToHex(Color3.fromRGB(255, 0, 4)).."'>Survive...</font>", 8)
	end)

	task.wait(2)
	camera.CFrame = __cutscene__.View4.CFrame
	local t:Tween = anim_module.Tween(camera, 5, {CFrame=__cutscene__.View5.CFrame})
	t:Play()
	t.Completed:Wait()
	camera.CFrame = __cutscene__.View6.CFrame
	t = anim_module.Tween(camera, 4, {CFrame=__cutscene__.View7.CFrame})
	t:Play()
	t.Completed:Wait()
	clearText()
	TypeText("Good luck.", 1)
	task.wait(3)
	hideText()
	clearText()
	turnOnGUIS()
	turnOnCamera(false)
end

cutsceneFrames["Snowy Stronghold Start"] = function()
	turnOffGUIS()
	local __cutscene__ = cutscene_folder["Snowy Stronghold Start"]
	turnOnCamera(true)
	camera.CFrame = __cutscene__.View1.CFrame
	clearText()
	showText()
	TypeText("Snowy <font color='" .. Color3ToHex(Color3.fromRGB(99, 169, 255)).."'>Stronghold.</font>", 3)
	task.wait(.1)
	clearText()
	camera.CFrame = __cutscene__.View2.CFrame
	TypeText("Your objective.", 2)
	task.wait(.1)
	camera.CFrame = __cutscene__.View3.CFrame
	clearText()
	task.spawn(function()
		TypeText("<font color='" .. Color3ToHex(Color3.fromRGB(255, 0, 4)).."'>Survive...</font>", 8)
	end)
	
	task.wait(2)
	camera.CFrame = __cutscene__.View4.CFrame
	local t:Tween = anim_module.Tween(camera, 5, {CFrame=__cutscene__.View5.CFrame})
	t:Play()
	t.Completed:Wait()
	camera.CFrame = __cutscene__.View6.CFrame
	t = anim_module.Tween(camera, 4, {CFrame=__cutscene__.View7.CFrame})
	t:Play()
	t.Completed:Wait()
	clearText()
	TypeText("Good luck.", 1)
	task.wait(3)
	hideText()
	clearText()
	turnOnGUIS()
	turnOnCamera(false)
end

cutsceneFrames["Snowy Stronghold Start2"] = function()
	turnOffGUIS()
	local __cutscene__ = cutscene_folder["Snowy Stronghold Start2"]
	turnOnCamera(true)
	camera.CFrame = __cutscene__.View1.CFrame
	clearText()
	showText()
	TypeText("Snowy <font color='" .. Color3ToHex(Color3.fromRGB(99, 169, 255)).."'>Stronghold.</font>", 3)
	task.wait(.1)
	clearText()
	camera.CFrame = __cutscene__.View2.CFrame
	TypeText("Your objective.", 2)
	task.wait(.1)
	camera.CFrame = __cutscene__.View3.CFrame
	clearText()
	task.spawn(function()
		TypeText("<font color='" .. Color3ToHex(Color3.fromRGB(255, 0, 4)).."'>Survive 10 rushes...</font>", 8)
	end)

	task.wait(2)
	camera.CFrame = __cutscene__.View4.CFrame
	local t:Tween = anim_module.Tween(camera, 5, {CFrame=__cutscene__.View5.CFrame})
	t:Play()
	t.Completed:Wait()
	camera.CFrame = __cutscene__.View6.CFrame
	t = anim_module.Tween(camera, 4, {CFrame=__cutscene__.View7.CFrame})
	t:Play()
	t.Completed:Wait()
	clearText()
	TypeText("Good luck.", 1)
	task.wait(3)
	hideText()
	clearText()
	turnOnGUIS()
	turnOnCamera(false)
end
cutsceneFrames["Snowy Stronghold Lost Scene"] = function()
	turnOffGUIS()
	enableLoadingScreen(true)
	local __cutscene__ = cutscene_folder["Snowy Stronghold Lost Scene"]:Clone()
	local audio = script.Audios["Smg shot"]:Clone()
	audio.Parent = script
	__cutscene__.Parent = game.Workspace
	local animation = __cutscene__.Animation
	local animation_controller = __cutscene__.Scene.AnimationController.Animator
	
	local loaded_animation:AnimationTrack = animation_controller:LoadAnimation(animation)
	local rbx_run_service_connection:RBXScriptConnection = run_service.Stepped:Connect(function()
		camera.CFrame = __cutscene__.Scene.AnimCam.CFrame
	end)
	task.wait(3)
	turnOnCamera(true)
	enableLoadingScreen(false)
	loaded_animation:Play()
	loaded_animation:AdjustSpeed(0)
	task.wait(3)
	loaded_animation:AdjustSpeed(.4)
	task.spawn(function()
		clearText()
		showText()
		TypeText("<font color='" .. Color3ToHex(Color3.fromRGB(255, 0, 4)).."'>Snowy Stronghold has been lost.</font>", 3)
		task.wait(4)
		audio:Destroy()
		task.wait(3)
		clearText()
		TypeText("<font color='" .. Color3ToHex(Color3.fromRGB(0, 0, 0)).."'>Better luck next time...</font>", 6)
		task.wait(5)
		hideText()
		clearText()
	end)
	loaded_animation.Stopped:Wait()
	enableLoadingScreen(true)
	rbx_run_service_connection:Disconnect()
	turnOnCamera(false)
	turnOnGUIS()
	__cutscene__:Destroy()
	task.wait(2)
	enableLoadingScreen(false)
end
cutsceneFrames["Campaign Snowy Stronghold"] = function()
	turnOffGUIS()
	enableLoadingScreen(true)
	local __cutscene__ = cutscene_folder["Campaign Snowy Stronghold"]:Clone()
	
	
	__cutscene__.Parent = game.Workspace
	local animation = __cutscene__.Animation
	local animation_controller = __cutscene__.Scene.AnimationController.Animator

	local loaded_animation:AnimationTrack = animation_controller:LoadAnimation(animation)
	local rbx_run_service_connection:RBXScriptConnection = run_service.Stepped:Connect(function()
		camera.CFrame = __cutscene__.Scene.AnimCam.CFrame
	end)
	task.wait(3)
	enableLoadingScreen(false)
	turnOnCamera(true)
	task.wait()
	loaded_animation:Play()
	loaded_animation:AdjustSpeed(0.25)
	clearText()
	showText()
	TypeText("Reinforcements have arrived...", 5)
	task.wait(2)
	clearText()
	loaded_animation:AdjustSpeed(.5)
	TypeText("Campaign sucessfully complete...", 5)
	task.wait(10)
	loaded_animation:AdjustSpeed(.25)
	clearText()
	TypeText("Good Job <font color='" .. Color3ToHex(Color3.fromRGB(0, 0, 0)).."'>"..tostring(game.Players.LocalPlayer.Name).."</font>.", 1)
	task.wait(3)
	enableLoadingScreen(true)
	task.wait(3)
	rbx_run_service_connection:Disconnect()
	loaded_animation:Stop()
	turnOnGUIS()
	__cutscene__:Destroy()
	task.wait(2)
	turnOnCamera(false)
	enableLoadingScreen(false)
end
cutsceneFrames["Wave Cleared Snowy Stronghold"] = function()
	turnOffGUIS()
	local __cutscene__ = cutscene_folder["Snowy Stronghold Start2"]
	turnOnCamera(true)
	
	camera.CFrame = __cutscene__.View1.CFrame
	
	showText()
	task.spawn(function()
		TypeText("<font color='" .. Color3ToHex(Color3.fromRGB(255, 0, 4)).."'>Wave cleared...</font>", 6)
		clearText()
		TypeText("Good job soldier.", 3)
	end)
	task.wait(3)
	
	camera.CFrame = __cutscene__.View2.CFrame
	
	task.wait(3)
	camera.CFrame = __cutscene__.View3.CFrame
	
	

	
	task.wait(4)
	hideText()
	clearText()
	turnOnGUIS()
	turnOnCamera(false)
end
cutscene_event.OnClientEvent:Connect(function(event)
	cutsceneFrames[event]()
end)
