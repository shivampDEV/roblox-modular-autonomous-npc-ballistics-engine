local names = {
	"Pistol",
	"Minigun",
	"Radio",
	"Flashlight",
	"Admin Weapon",
	"SMG",
	"Axe"
}

local c = false
local delay_task = nil
local function initAnimation(char1)
	
	local currentGun
	local char = char1
	local hum = char:WaitForChild("Humanoid")
	local animator = hum:WaitForChild("Animator")
	hum.Died:Once(function()
		for y, animation in pairs(animator:GetPlayingAnimationTracks()) do
			animation:Stop()
		end
		for i, child in pairs(char:GetChildren()) do
			if child:IsA("Tool") then
				hum:UnequipTools()
				child:Destroy()
			end
		end
	end)
	char.DescendantAdded:Connect(function(descendant)
		if descendant:IsA("Tool") and descendant:FindFirstChild("Tool_Settings") ~= nil then
			if c == true then
				c = false
				local found = false
				for i, animation in pairs(animator:GetPlayingAnimationTracks()) do
					if tostring(animation.Name) == "Reload_Animation" then
						found = true
					end
				end

				local anim = char1.Humanoid.Animator:LoadAnimation(game.ServerStorage.Animations["Gun Animation"]:FindFirstChild(tostring(descendant.Name), true).Reload_Animation)
				anim.Priority = Enum.AnimationPriority.Action2
				anim:Play()

				for i, animation in pairs(animator:GetPlayingAnimationTracks()) do
					if tostring(animation.Name) == "Holding_Animation" then
						animation:Stop()
					end
				end
				local animation = animator:LoadAnimation(game.ServerStorage.Animations["Gun Animation"]:WaitForChild(currentGun):FindFirstChild("Holding_Animation"))
				animation.Looped = true
				animation.Priority = Enum.AnimationPriority.Action
				wait(0.1)
				animation:Play()
			else
				local found = false
				for i, animation in pairs(animator:GetPlayingAnimationTracks()) do
					if tostring(animation.Name) == "Reload_Animation" then
						found = true
					end
				end
				if found == true then
					return
				end
				for y, animation in pairs(animator:GetPlayingAnimationTracks()) do
					if not (tostring(animation.Name) == "Dash_Animation") then
						animation:Stop()
					end
				end
				local found = false
				local currentTool
				for i, child in pairs(names) do
					if tostring(child) == tostring(descendant.Name) then
						currentTool = tostring(child)
						found = true
					end
				end
				if found == true then
					for y, animation in pairs(animator:GetPlayingAnimationTracks()) do
						if not (tostring(animation.Name) == "Dash_Animation") then
							animation:Stop()

						end
					end
					if game.ServerStorage.Animations["Tool_Animations"]:WaitForChild(currentTool):FindFirstChild("Settings").Pausing.Value == true then
						local animation = animator:LoadAnimation(game.ServerStorage.Animations["Tool_Animations"]:WaitForChild(currentTool):FindFirstChild("Pausing"))
						animation.Looped = false
						animation.Priority = Enum.AnimationPriority.Action
						wait(0.1)
						animation:Play()
						if delay_task ~= nil then
							task.cancel(delay_task)
						end
						delay_task = task.delay(game.ServerStorage.Animations["Tool_Animations"]:WaitForChild(currentTool):FindFirstChild("Pausing"):FindFirstChild("Wait_Time").Value, function()
							animation:AdjustSpeed(0)
							delay_task = nil
						end)

					else
						local animation = animator:LoadAnimation(game.ServerStorage.Animations["Tool_Animations"]:WaitForChild(currentTool):FindFirstChild("Holding"))
						animation.Looped = false
						animation.Priority = Enum.AnimationPriority.Action3
						wait(0.1)
						animation:Play()

					end
				end
			end
		end
		if descendant:IsA("Tool") and descendant:FindFirstChild("Settings") ~= nil then
			if c == true then
				c = false
				local found = false
				for i, animation in pairs(animator:GetPlayingAnimationTracks()) do
					if tostring(animation.Name) == "Reload_Animation" then
						found = true
					end
				end

				local anim = char1.Humanoid.Animator:LoadAnimation(game.ServerStorage.Animations["Gun Animation"]:FindFirstChild(tostring(descendant.Name), true).Reload_Animation)
				anim.Priority = Enum.AnimationPriority.Action2
				anim:Play()

				for i, animation in pairs(animator:GetPlayingAnimationTracks()) do
					if tostring(animation.Name) == "Holding_Animation" then
						animation:Stop()
					end
				end
				local animation = animator:LoadAnimation(game.ServerStorage.Animations["Gun Animation"]:WaitForChild(currentGun):FindFirstChild("Holding_Animation"))
				animation.Looped = true
				animation.Priority = Enum.AnimationPriority.Action
				wait(0.1)
				animation:Play()
			else
				local found = false
				for i, animation in pairs(animator:GetPlayingAnimationTracks()) do
					if tostring(animation.Name) == "Reload_Animation" then
						found = true
					end
				end
				if found == true then
					return
				end
				local found = false
				for i, child in pairs(names) do
					if tostring(child) == tostring(descendant.Name) then
						currentGun = tostring(child)
						found = true
					end
				end
				if found == true then
					for y, animation in pairs(animator:GetPlayingAnimationTracks()) do
						if not (tostring(animation.Name) == "Dash_Animation") then
							animation:Stop()

						end
					end
					local animation = animator:LoadAnimation(game.ServerStorage.Animations["Gun Animation"]:WaitForChild(currentGun):FindFirstChild("Holding_Animation"))
					animation.Looped = true
					animation.Priority = Enum.AnimationPriority.Action
					wait(0.1)
					animation:Play()
				end
			end
		end

	end)
	char.DescendantRemoving:Connect(function(descandent)
		if descandent:IsA("Tool") and descandent:FindFirstChild("Settings") ~= nil then
			if descandent.SystemValues.Reloading.Value == "Reloading" then
				char1.Humanoid:EquipTool(descandent)
				c = true
			else
				if tostring(descandent.Name) == currentGun then
					for y, animation in pairs(animator:GetPlayingAnimationTracks()) do
						if not (tostring(animation.Name) == "Dash_Animation") then
							animation:Stop()
						end
					end
				end
			end
		end
		if descandent:IsA("Tool") and descandent:FindFirstChild("Tool_Settings") ~= nil then
			for y, animation in pairs(animator:GetPlayingAnimationTracks()) do
				if not (tostring(animation.Name) == "Dash_Animation") or not tostring(animation.Name) == "Reload_Animation" then
					animation:Stop()
				end
			end

		end
	end)

end
game.Players.PlayerAdded:Connect(function(player)
	player.CharacterAdded:Connect(function(character)
		initAnimation(character)
		local backpack_items = {}
		character.Humanoid:GetPropertyChangedSignal("SeatPart"):Connect(function()
			if character.Humanoid.SeatPart ~= nil then
				for i, child in pairs(character:GetChildren()) do
					if child:IsA("Tool") then
						table.insert(backpack_items, child)
						child.Parent = game.ServerStorage
					end
				end
				for i, child in pairs(player.Backpack:GetChildren()) do
					table.insert(backpack_items, child)
					child.Parent = game.ServerStorage
				end
			else
				for i, child in pairs(backpack_items) do
					if child ~= nil then
						child.Parent = player.Backpack
					end
				end
			end
		end)
		character.Humanoid.Died:Connect(function()
			for i, child in pairs(backpack_items) do
				if child ~= nil then
					child:Destroy()
				end
			end
		end)
	end)--
	
end)
--[[
game.Workspace.Rigs.ChildAdded:Connect(function(child)
	initAnimation(child)
end)]]
