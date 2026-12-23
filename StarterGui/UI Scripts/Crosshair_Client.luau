local player = game.Players.LocalPlayer

if not game:IsLoaded() then
	game.Loaded:Wait()
end

local crosshair = game.Workspace.PlayerAssets.Crosshair.Crosshair_Model
repeat task.wait(.1) until crosshair.PrimaryPart ~= nil
local crosshair_primary_part = crosshair.PrimaryPart

local crosshair_tracking_event = nil

local tool = nil
if game.Workspace:FindFirstChild("Screen") ~= nil then
	game.Workspace.Screen:Destroy()
end
local runservice = game:GetService("RunService")

local original_crosshair_cframe = crosshair_primary_part.CFrame

local aim_gui = script.Parent.Parent.Crosshair_ScreenGUI.Aim

crosshair_primary_part.Transparency = 1
local mouse = game.Players.LocalPlayer:GetMouse()
game.UserInputService.MouseIconEnabled = true
player.Character.DescendantAdded:Connect(function(desc)
	if desc:IsA("Tool") then
		if desc:FindFirstChild("Barrel") ~= nil then
			game.UserInputService.MouseIconEnabled = false
			tool = desc
			aim_gui.Visible = true
			crosshair_tracking_event = runservice.Heartbeat:Connect(function()
				local raycast_parameters = RaycastParams.new()
				raycast_parameters.FilterType = Enum.RaycastFilterType.Exclude
				raycast_parameters.FilterDescendantsInstances = {player.Character, tool, game.Workspace.Bullets}
				raycast_parameters.IgnoreWater = true
				local ray = workspace:Raycast(tool.Barrel.Position, ((tool.Barrel.CFrame.LookVector).Unit)*200, raycast_parameters)
				
				if ray == nil then
					crosshair_primary_part.CFrame = original_crosshair_cframe
					return
				end
				
				crosshair_primary_part.CFrame = CFrame.new(ray.Position, ray.Position + ray.Normal)
				local screenPosition: Vector3, inView: boolean = workspace.CurrentCamera:WorldToScreenPoint(crosshair_primary_part.Position)
				aim_gui.Position = UDim2.fromOffset(screenPosition.X, screenPosition.Y)
				return
			end)
		end
	end
end)
player.Character.DescendantRemoving:Connect(function(desc)
	if desc:IsA("Tool") then
		if desc:FindFirstChild("Barrel") ~= nil then
			game.UserInputService.MouseIconEnabled = true
			tool = nil
			aim_gui.Visible = false
			local s,e=pcall(function()
				crosshair_tracking_event:Disconnect()
				crosshair_tracking_event = nil
			end)
		end
	end
end)
