if not game:IsLoaded() then
	game.Loaded:Wait()
end
local toggle_button = script.Parent
local e = game.ReplicatedStorage.Gun_Events:FindFirstChild("SwitchHands", true)
toggle_button.MouseButton1Click:Connect(function()
	if toggle_button.Text == "Righthanded" then
		toggle_button.Text = "Lefthanded"
	else
		toggle_button.Text = "Righthanded"
	end
	if e then
		e:FireServer(toggle_button.Text)
	end
end)
local function SwitchToolHand(tool:Tool)
	local character = tool.Parent
	

	if not character then
		return
	end

	local rightGrip = character:FindFirstChild("Right Arm")
	local leftGrip = character:FindFirstChild("Left Arm")

	local grip = rightGrip:FindFirstChild("RightGrip")
	if grip then
		grip:Destroy()
	end
	grip = leftGrip:FindFirstChild("RightGrip")
	if grip then
		grip:Destroy()
	end

	
	
end
game.Players.LocalPlayer.Character.ChildAdded:Connect(function(child)
	if child:IsA("Tool") then
		SwitchToolHand(child)
	end
end)
