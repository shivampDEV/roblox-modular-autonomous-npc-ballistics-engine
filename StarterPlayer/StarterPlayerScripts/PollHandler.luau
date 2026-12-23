local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Remote = ReplicatedStorage:WaitForChild("PollEvent")

Remote.OnClientEvent:Connect(function(action, data)
	
	if action == "CreatePoll" then
		
		local gui = Instance.new("ScreenGui")
		gui.Name = "PollGui"
		gui.Parent = game.Players.LocalPlayer.PlayerGui
		
		local frame = Instance.new("Frame")
		frame.Size = UDim2.fromScale(0.3, 0.4)
		frame.Position = UDim2.fromScale(0.35, 0.3)
		frame.Parent = gui
		frame.BackgroundTransparency = 1
		local title = Instance.new("TextLabel")
		title.Size = UDim2.new(1,0,0,40)
		title.Text = data.Title
		title.Parent = frame
		title.TextColor3 = Color3.new(1, 1, 1)
		title.BackgroundTransparency = 1
		title.TextScaled = true
		for i, option in ipairs(data.Options) do
			
			local button = Instance.new("TextButton")
			
			button.Size = UDim2.new(0.9,0,0,35)
			button.Position = UDim2.new(
				0.05,
				0,
				0,
				50 + (i - 1) * 40
			)
			
			button.Text = option
			button.Parent = frame
			button.BackgroundColor3 = Color3.new(0, 0, 0)
			button.TextColor3 = Color3.new(1, 1, 1)
			button.MouseButton1Click:Connect(function()
				
				Remote:FireServer(
					"Vote",
					data.Id,
					option
				)
				
				gui:Destroy()
			end)
		end
		
	elseif action == "PollEnded" then
		
		print("Winner:", data.Winner)
		
		for option, votes in pairs(data.Votes) do
			print(option, votes)
		end
	end
end)
