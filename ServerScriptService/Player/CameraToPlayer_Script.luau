local FireSystem_Event_Camera = game.ReplicatedStorage:FindFirstChild("FireSystem_Event_Camera", true)
local FireSystem_Server_Event_Camera = game.ReplicatedStorage:FindFirstChild("FireSystem_Server_Event_Camera", true)
local plrList = {}
local increments = 0.05
FireSystem_Server_Event_Camera.Event:Connect(function(plr_name)
	local suc, err = pcall(function()
		local plr = game.Players:FindFirstChild(tostring(plr_name))
		local char = plr.Character

		local hum = char:WaitForChild("HumanoidRootPart")
		local neck = char:FindFirstChild("Neck", true)
		local torso = char:FindFirstChild("Torso", true)
		local originalC0 = plrList[tostring(plr.Name)]["originalC0"]
		local camY = plrList[tostring(plr.Name)]["camY"]
		local camX = plrList[tostring(plr.Name)]["camX"]
		
		neck.C0 = originalC0[1] * CFrame.Angles(-math.asin(camY), 0, 0)
		torso["Right Shoulder"].C0 = originalC0[2] * CFrame.Angles(0, 0, math.asin(camY))
		torso["Left Shoulder"].C0 = originalC0[3] * CFrame.Angles(0, 0, -math.asin(camY))
		
	end)
	
end)
FireSystem_Event_Camera.OnServerEvent:Connect(function(plr, boolean, camX, camY, originalC0)
	FireSystem_Event_Camera:FireAllClients(plr, boolean, camX, camY, originalC0)
	
	
	if (plrList[tostring(plr.Name)]) == nil then
		plrList[tostring(plr.Name)] = {
			["camX"] = -1000,
			["camY"] = -1000,
			["originalC0"] = originalC0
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
	--[[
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
]]
end)
