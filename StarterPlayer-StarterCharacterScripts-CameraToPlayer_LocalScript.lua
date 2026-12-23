local FireSystem_Event_Camera = game.ReplicatedStorage:FindFirstChild("FireSystem_Event_Camera", true)
local player = game.Players.LocalPlayer
local camera = game.Workspace.CurrentCamera
local runService = game:GetService("RunService")
local user_input_service = game:GetService("UserInputService")

local char = player.Character
local hum = char:WaitForChild("HumanoidRootPart")
local neck = char:FindFirstChild("Neck", true)
local torso = char:FindFirstChild("Torso", true)
local tool = nil
local mouse = player:GetMouse()
local ySet = neck.C0
local waistYSet = torso["Right Shoulder"].C0
local otherWaistYSet = torso["Left Shoulder"].C0
player.CharacterAdded:Connect(function()
	
	local cf_cam = camera.CFrame
	
	
	
	
	local cameraAngle = hum.CFrame:toObjectSpace(cf_cam).lookVector
	local camX = cameraAngle.x
	local camY = cameraAngle.y
	


	FireSystem_Event_Camera:FireServer("camera:false", camX, camY, {ySet, waistYSet, otherWaistYSet})
end)
local lastCamX = -1000
local lastCamY = -1000
local increments = .01
local plrList = {}
local function fixCam(plr, boolean, camX, camY, originalC0)
	if plr.Character.Humanoid.Health <= 1 then
		return
	end
	if (plrList[tostring(plr.Name)]) == nil then
		plrList[tostring(plr.Name)] = {
			["camX"] = -1000,
			["camY"] = -1000
		}
	end
	if (math.abs(plrList[tostring(plr.Name)]["camX"] - camX)) < increments and (math.abs(plrList[tostring(plr.Name)]["camY"] - camY)) < increments  then
		plrList[tostring(plr.Name)]["camX"] = camX
		plrList[tostring(plr.Name)]["camY"] = camY
		return
	else
		plrList[tostring(plr.Name)]["camX"] = camX
		plrList[tostring(plr.Name)]["camY"] = camY
	end
	local char = plr.Character

	local hum = char:WaitForChild("HumanoidRootPart")
	local neck = char:FindFirstChild("Neck", true)
	local torso = char:FindFirstChild("Torso", true)

	if boolean == "camera:true" then
		neck.C0 = originalC0[1] * CFrame.Angles(-math.asin(camY), 0, 0)
		torso["Right Shoulder"].C0 = originalC0[2] * CFrame.Angles(0, 0, math.asin(camY))
		torso["Left Shoulder"].C0 = originalC0[3] * CFrame.Angles(0, 0, -math.asin(camY))
	elseif boolean == "camera:false" then
		if neck == nil then
			return
		end
		neck.C0 = originalC0[1] * CFrame.Angles(0, 0, 0)
		torso["Left Shoulder"].C0 = originalC0[3] * CFrame.Angles(0, 0, 0)
		torso["Right Shoulder"].C0 = originalC0[2] * CFrame.Angles(0, 0, 0)
	end
end
FireSystem_Event_Camera.OnClientEvent:Connect(function(plr, boolean, camX, camY, originalC0)
	if tostring(plr.Name) == tostring(player.Name) then
		return
	end
	fixCam(plr, boolean, camX, camY, originalC0)
end)
local playerGUI_Device_Type = game.Players.LocalPlayer.PlayerGui.Camera_Settings.DeviceType
runService.Heartbeat:Connect(function()
	local cf_cam = camera.CFrame
	if playerGUI_Device_Type.Value == "PC" then
		cf_cam = CFrame.lookAt(cf_cam.Position, mouse.Hit.Position)
	elseif (playerGUI_Device_Type.Value == "N/A") then
		if user_input_service.TouchEnabled and not user_input_service.KeyboardEnabled and not user_input_service.MouseEnabled then

		elseif not user_input_service.TouchEnabled and user_input_service.KeyboardEnabled and user_input_service.MouseEnabled then

			cf_cam = CFrame.lookAt(cf_cam.Position, mouse.Hit.Position)
		end
	end
	
	
	local cameraAngle = hum.CFrame:toObjectSpace(cf_cam).lookVector
	local camX = cameraAngle.x
	local camY = cameraAngle.y

	
	if ((math.abs(lastCamX-camX)) < increments and (math.abs(lastCamY-camY)) < increments) then
		
		return
	else
		lastCamX = camX
		lastCamY = camY
	end
	
	if player.Character.Humanoid ~= nil then
		if player.Character.Humanoid.Health <= 0 then
			FireSystem_Event_Camera:FireServer("camera:false", camX, camY, {ySet, waistYSet, otherWaistYSet})
			fixCam(player, "camera:false", camX, camY, {ySet, waistYSet, otherWaistYSet})
		else
			
			FireSystem_Event_Camera:FireServer("camera:true", camX, camY, {ySet, waistYSet, otherWaistYSet})
			fixCam(player, "camera:true", camX, camY, {ySet, waistYSet, otherWaistYSet})
		end
	end

	
end)
