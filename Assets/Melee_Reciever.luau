local system_melee_event = game.ReplicatedStorage:FindFirstChild("System_Melee", true)

game.Players.PlayerAdded:Connect(function(player)
	player.CharacterAdded:Connect(function(character)
		local humanoid = character:WaitForChild("Humanoid")
		local animator = humanoid.Animator
		character.DescendantAdded:Connect(function(descendant)
			if descendant:IsA("Tool") then
				if descendant:FindFirstChild("Melee_Settings") ~= nil then
					local found = false
					for i, animation in pairs(animator:GetPlayingAnimationTracks()) do
						if tostring(animation.Name) == "Reload_Animation" then
							found = true
						end
					end
					if found == false then
						for y, animation in pairs(animator:GetPlayingAnimationTracks()) do
							if not (tostring(animation.Name) == "Dash_Animation") then
								animation:Stop()
							end
						end
						local anim = animator:LoadAnimation(game.ServerStorage.Animations["Melee Animation"]:FindFirstChild(tostring(descendant.Name)):FindFirstChild("Holding"))
						anim.Priority = Enum.AnimationPriority.Action2
						anim.Looped = true
						anim:Play()
					end
				end
			end
		end)
		character.DescendantRemoving:Connect(function(descendant)
			if descendant:IsA("Tool") and descendant:FindFirstChild("Melee_Settings") ~= nil then
				for y, animation in pairs(animator:GetPlayingAnimationTracks()) do
					if not (tostring(animation.Name) == "Dash_Animation") then
						animation:Stop()
					end
				end
			end
		end)
		system_melee_event.OnServerEvent:Connect(function(plr, SpatialInfo, toolName)
			if tostring(plr.Name) == tostring(character.Name) then
			else
				return
			end
			local found = false
			for i, animation in pairs(animator:GetPlayingAnimationTracks()) do
				if tostring(animation.Name) == "Reload_Animation" or tostring(animation.Name) == "Swing1" or tostring(animation.Name) == "Swing2" or tostring(animation.Name) == "Swing3" then
					found = true
				end
			end
			if found == false then
				local anim = animator:LoadAnimation(game.ServerStorage.Animations["Melee Animation"]:FindFirstChild(toolName):FindFirstChild("Swing".. tostring(SpatialInfo)))
				anim.Priority = Enum.AnimationPriority.Action3
				anim.Looped = false
				anim:Play()
			end
			
		end)
	end)
end)
