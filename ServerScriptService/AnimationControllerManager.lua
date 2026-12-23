
local players = game.Players

local active_connected_functions = {}
repeat task.wait(0.1) until game.ServerStorage:FindFirstChild("Animations") ~= nil
local animation_folder = game.ServerStorage.Animations

local animationFunctions = require(script.AnimationFunctions)
local switch_hands_event = game.ReplicatedStorage.Gun_Events:FindFirstChild("SwitchHands", true)
local hands = {}
local function SwitchToolHand(tool: Tool, useLeftHand: boolean)
	local character = tool.Parent
	local handle = tool:FindFirstChild("Handle")
	
	if not character or not handle then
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
	task.wait()
	local grip = rightGrip:FindFirstChild("RightGrip")
	if grip then
		grip:Destroy()
	end
	grip = leftGrip:FindFirstChild("RightGrip")
	if grip then
		grip:Destroy()
	end
	for i, child in pairs(leftGrip:GetChildren()) do
		if child:IsA("Weld") then
			child:Destroy()
		end
	end
	for i, child in pairs(rightGrip:GetChildren()) do
		if child:IsA("Weld") then
			child:Destroy()
		end
	end
	local weld = Instance.new("Weld")
	weld.Name = "RightGrip" -- Roblox expects this name
	weld.Part0 = useLeftHand and leftGrip or rightGrip
	weld.Part1 = handle
	weld.C0 = CFrame.new(0,-1,0)*CFrame.Angles(math.rad(270), 0, 0)
	weld.C1 = tool.Grip
	weld.Parent = weld.Part0
	task.wait()
	if useLeftHand==true then
		task.wait(.5)
		local grip = rightGrip:FindFirstChild("RightGrip")
		if grip then
			grip:Destroy()
		end
	end
end

switch_hands_event.OnServerEvent:Connect(function(player, hand)
	hands[tostring(player.Name)] = tostring(hand)
	if tostring(hand) == "Lefthanded" then
		player.Character.LeftHand.Value = true
	else
		player.Character.LeftHand.Value = false
	end
end)
local function __hand__(player:Player)
	hands[tostring(player.Name)] = "Righthanded"
	player.CharacterAdded:Connect(function()
		player.Character.Humanoid.WalkSpeed = 16
	end)
end
game.Players.PlayerAdded:Connect(function(player)
	__hand__(player)
end)
local function init(player:Player)
	repeat task.wait(0.1) until player.Character ~= nil
	repeat task.wait(0.1) until player.Character:FindFirstChild("Humanoid") ~= nil
	repeat task.wait(0.1) until player.Character.Humanoid:FindFirstChild("Animator") ~= nil
	
	
	local character = player.Character
	local animator = character.Humanoid.Animator
	
	
	
	player.Character.ChildAdded:Connect(function(child)
		if child:IsA("Tool") then
			if hands[tostring(player.Name)] == "Righthanded" then
				SwitchToolHand(child, false)
				local animation = animation_folder["Gun Animation"][tostring(child.Name)].Holding_Animation
				local loadAnimation = nil
				if animationFunctions.CheckIfAnimationIsLoaded(player, animation) == true then
					loadAnimation = animationFunctions.GetLoadedAnimationFromPlayer(player, animation)
				else
					loadAnimation = animationFunctions.LoadThisAnimation(player, animation)
					loadAnimation.Priority = Enum.AnimationPriority.Action3
					loadAnimation.Looped = true
				end
				loadAnimation:Play()
			else
				SwitchToolHand(child, true)
				local animation = animation_folder["Gun Animation Left Handed"][tostring(child.Name)].Holding_Animation
				local loadAnimation = nil
				if animationFunctions.CheckIfAnimationIsLoaded(player, animation) == true then
					loadAnimation = animationFunctions.GetLoadedAnimationFromPlayer(player, animation)
				else
					loadAnimation = animationFunctions.LoadThisAnimation(player, animation)
					loadAnimation.Priority = Enum.AnimationPriority.Action3
					loadAnimation.Looped = true
				end
				loadAnimation:Play()
			end
			
		end
	end)
	player.Character.ChildRemoved:Connect(function(child)
		if child:IsA("Tool") then
			local animation = animation_folder["Gun Animation"][tostring(child.Name)].Holding_Animation
			local loadAnimation = nil
			if animationFunctions.CheckIfAnimationIsLoaded(player, animation) == true then
				loadAnimation = animationFunctions.GetLoadedAnimationFromPlayer(player, animation)
			end
			if loadAnimation ~= nil then
				loadAnimation:Stop()
			end
			if child:FindFirstChild("Melee") == nil then
				animation = animation_folder["Gun Animation"][tostring(child.Name)].Reload_Animation
				loadAnimation = nil
				if animationFunctions.CheckIfAnimationIsLoaded(player, animation) == true then
					loadAnimation = animationFunctions.GetLoadedAnimationFromPlayer(player, animation)
				end
				if loadAnimation ~= nil then
					loadAnimation:Stop()
				end

				animation = animation_folder["Gun Animation"][tostring(child.Name)].Scope_Animation
				loadAnimation = nil
				if animationFunctions.CheckIfAnimationIsLoaded(player, animation) == true then
					loadAnimation = animationFunctions.GetLoadedAnimationFromPlayer(player, animation)
				end
				if loadAnimation ~= nil then
					loadAnimation:Stop()
				end
			end
			local animation = animation_folder["Gun Animation Left Handed"][tostring(child.Name)].Holding_Animation
			local loadAnimation = nil
			if animationFunctions.CheckIfAnimationIsLoaded(player, animation) == true then
				loadAnimation = animationFunctions.GetLoadedAnimationFromPlayer(player, animation)
			end
			if loadAnimation ~= nil then
				loadAnimation:Stop()
			end
			if child:FindFirstChild("Melee") == nil then
				animation = animation_folder["Gun Animation Left Handed"][tostring(child.Name)].Reload_Animation
				loadAnimation = nil
				if animationFunctions.CheckIfAnimationIsLoaded(player, animation) == true then
					loadAnimation = animationFunctions.GetLoadedAnimationFromPlayer(player, animation)
				end
				if loadAnimation ~= nil then
					loadAnimation:Stop()
				end

				animation = animation_folder["Gun Animation Left Handed"][tostring(child.Name)].Scope_Animation
				loadAnimation = nil
				if animationFunctions.CheckIfAnimationIsLoaded(player, animation) == true then
					loadAnimation = animationFunctions.GetLoadedAnimationFromPlayer(player, animation)
				end
				if loadAnimation ~= nil then
					loadAnimation:Stop()
				end
			end
			
			
			
			
		end
	end)
end

players.PlayerAdded:Connect(function(player)
	table.insert(active_connected_functions, tostring(player.Name))
	init(player)
end)
players.PlayerRemoving:Connect(function(player)
	table.remove(active_connected_functions, table.find(active_connected_functions, tostring(player.Name)))
end)
while task.wait(5) do
	local s,e=pcall(function()
		for i, plr in pairs(players:GetChildren()) do
			if table.find(active_connected_functions, plr) == nil then
				table.insert(active_connected_functions, tostring(plr.Name))
				init(plr)
			end
		end
	end)
end
