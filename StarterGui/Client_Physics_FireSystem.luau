--[[]
local render = game.ReplicatedStorage:FindFirstChild("FireSystem_Client_AI", true)
local registered_ai = {}


render.OnClientEvent:Connect(function(waypoints, ai, order)
	if order=="render" then
		local client_ai = ai:Clone()
		client_ai.Parent = game.Workspace.Client_AI
		client_ai:SetAttribute("Blocked", false)
		registered_ai[ai.Identification.Value] = client_ai
		for i, part in pairs(client_ai:GetDescendants()) do
			if part:IsA("BasePart") then
				part.CanQuery=false
			end
		end
		for i, part in pairs(ai:GetDescendants()) do
			
			if part:IsA("BasePart") then
				part.Transparency = 1
			end
			if tostring(part.Name)=="Head" then
				part:FindFirstChildWhichIsA("Decal"):Destroy()
			end
		end
		return
	end
	if order=="UpdatePOS" then
		
		repeat task.wait(0.01) until registered_ai[ai.Identification.Value] ~= nil
		local client_ai = registered_ai[ai.Identification.Value]
		
		client_ai.POS.Value = Vector3.new(ai.HumanoidRootPart.Position)
		client_ai:PivotTo(ai.HumanoidRootPart.CFrame)
		return
	end
end)
render.OnClientEvent:Connect(function(waypoints, ai, order)
	
	if order~=nil then return end
	local client_ai = registered_ai[ai.Identification.Value]
	local blocked = false
	local e
	
	e = ai:GetAttributeChangedSignal("Blocked"):Connect(function()
		blocked = true
		e:Disconnect()
	end)
	
	for i, waypoint in pairs(waypoints) do
		
		if blocked==true then
			ai:SetAttribute("Blocked", false)
			return
		end
		
		client_ai.Humanoid:MoveTo(waypoint.Position)
		client_ai.Humanoid.MoveToFinished:Wait()
	end
	
	e:Disconnect()
	return
end)]]
