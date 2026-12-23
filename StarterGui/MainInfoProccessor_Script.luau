print("Active")
if not game:IsLoaded() then
	game.Loaded:Wait()
end

local event = game.ReplicatedStorage:FindFirstChild("System_Info_Gun", true)
local main_frame = script.Parent
local camera: Camera = game.Workspace.CurrentCamera

local function recoilAsync(intensity, increment, time)
	for i=0, time, increment do
		local goal = camera.CFrame*CFrame.Angles(math.rad(intensity), 0, 0)
		local newCframeValue = camera.CFrame:Lerp(goal, i)
		camera.CFrame = newCframeValue
		game["Run Service"].RenderStepped:Wait()
	end
end





local plr: Player = game.Players.LocalPlayer
repeat task.wait(.1) until plr.Character ~= nil
local character = plr.Character

repeat task.wait(.1) until character.Head ~= nil
local head = character.Head
local run_service = game:GetService("RunService")


local updateAmmo
local updateMags

plr.Character.ChildAdded:Connect(function(child)
	if child:IsA("Tool") then
		if child:FindFirstChild("SystemValues") then
			main_frame.Visible=true
			updateAmmo = child.SystemValues.CurrentAmmo.Changed:Connect(function()
				
				main_frame.CurrentAmmo.Text = tostring(child.SystemValues.CurrentAmmo.Value)
			end)
			main_frame.Weapon_Name.Text = tostring(child.Name)
			local mags = child.SystemValues.Mags.Value
			
			main_frame.Mags.Text = tostring(mags)
			updateMags = child.SystemValues.Mags.Changed:Connect(function()
				
				main_frame.Mags.Text = tostring(child.SystemValues.Mags.Value)
			end)
			
		end
	end
end)
plr.Character.ChildRemoved:Connect(function(child)
	if child:IsA("Tool") then
		if child:FindFirstChild("SystemValues") then
			main_frame.Visible=false
			updateAmmo:Disconnect()
			updateMags:Disconnect()
			
		end
	end
end)



game.Workspace.Bullets.DescendantAdded:Connect(function(descendant)
	if tostring(descendant.Name) == tostring(game.Players.LocalPlayer.Name) then
		
		local gun = game.Players.LocalPlayer.Character:FindFirstChildWhichIsA("Tool", true)
		if gun == nil then
			return
		end
		if (gun:FindFirstChild("Handler_Gun") ~= nil) then
			local intensity = gun.Settings.Intensity.Value
			task.spawn(function()
				if script.Parent.Parent.Parent.Camera_Settings.Aiming.Value == true then
					recoilAsync(intensity/2, 0.1, 0.5)
				else
					recoilAsync(intensity, 0.1, 0.5)
				end
				
			end)
		else
			return
		end
		
	end
end)
