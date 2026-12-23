if not game:IsLoaded() then
	game.Loaded:Wait()
end

local player = game.Players.LocalPlayer

local mouse = player:GetMouse()
local frame = script.Parent.Frame
local function updateName(name:string)
	frame.NameLabel.Text=name
end
local function updateHealth(model:Model)
	local humanoid = model:FindFirstChildWhichIsA("Humanoid")
	if humanoid then
		frame.HealthLabel.Text=tostring(math.floor(humanoid.Health)).."/"..tostring(math.floor(humanoid.MaxHealth))
		return
	end
	local healthValue = model:FindFirstChild("Health", true)
	local maxHealthValue = model:FindFirstChild("MaxHealth", true)
	if healthValue and maxHealthValue then
		frame.HealthLabel.Text=tostring(math.floor(healthValue.Value)).."/"..tostring(math.floor(maxHealthValue.Value))
		return
	end
	frame.HealthLabel.Text="0/0"
	
end
local head = player.Character:WaitForChild("Head")

game:GetService("RunService").Heartbeat:Connect(function()
	
	local raycast_params = RaycastParams.new()
	raycast_params.FilterDescendantsInstances = {player.Character, game.Workspace.Bullets, game.Workspace.Camera_Angles, game.Workspace.Maps.Node}
	local ray = workspace:Blockcast(head.CFrame, Vector3.new(4,4,1),head.CFrame.LookVector*Vector3.new(250,250,250), raycast_params)
	if not ray then
		frame.Visible = false
		frame.NameLabel.Text=""
		return
	end
	local target = ray.Instance
	if not target then
		frame.Visible = false
		frame.NameLabel.Text=""
		return
	end
	local clientNPCs = game.Workspace.Client_AI:GetChildren()
	for i, clientNPC in pairs(clientNPCs) do
		if target:IsDescendantOf(clientNPC) then

			if clientNPC:FindFirstChild("Unique") ~= nil then
				updateName(clientNPC.Unique.Value)
			else
				updateName("Soldier")
			end
			updateHealth(clientNPC)
			frame.Visible=true
			return
		end
	end
	frame.Visible = false
	frame.NameLabel.Text=""
end)
--[[mouse.Move:Connect(function()
	local target = mouse.Target
	if not target then
		frame.Visible = false
		frame.NameLabel.Text=""
		return
	end
	local clientNPCs = game.Workspace.Client_AI:GetChildren()
	for i, clientNPC in pairs(clientNPCs) do
		if target:IsDescendantOf(clientNPC) then
		
			if clientNPC:FindFirstChild("Unique") ~= nil then
				updateName(clientNPC.Unique.Value)
			else
				updateName("Soldier")
			end
			updateHealth(clientNPC)
			frame.Visible=true
			return
		end
	end
	frame.Visible = false
	frame.NameLabel.Text=""
end)]]
