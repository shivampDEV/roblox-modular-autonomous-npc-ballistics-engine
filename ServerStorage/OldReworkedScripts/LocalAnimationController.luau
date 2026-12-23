

local player = game.Players.LocalPlayer
repeat task.wait(.1) until player.Character ~= nil
repeat task.wait(.1) until player.Character.Humanoid ~= nil
local motor6d = nil

local right_arm = player.Character:FindFirstChild("Right Arm")

player.Character.ChildAdded:Connect(function(child)
	if child:IsA("Tool") then
		local RightGrip = right_arm:WaitForChild("RightGrip", 2)
		if RightGrip then
			RightGrip:Destroy()
		end
		motor6d = Instance.new("Motor6D")
		motor6d.Name = "ToolGripMotor"
		motor6d.Part0 = right_arm
		motor6d.Part1 = child.Handle
		motor6d.C0 = CFrame.new(0,-1,0)*CFrame.Angles(math.rad(90),math.rad(180),math.rad(180))
		motor6d.Parent = right_arm
	end
end)
player.Character.ChildRemoved:Connect(function(child)
	if child:IsA("Tool") then
		if motor6d ~= nil then
			motor6d:Destroy()
		end
	end
end)
