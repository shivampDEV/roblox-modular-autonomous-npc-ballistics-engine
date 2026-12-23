local players = game.Players

players.PlayerAdded:Connect(function(player)
	player.CharacterAdded:Connect(function()
		local char = player.Character
		local humanoid = char:WaitForChild("Humanoid")
		
		wait(5)
		
		if tostring(player.Name) == "savagebaest00077" then
			
		else
			local cd = humanoid:GetAppliedDescription()
			cd.Head = 0
			cd.Torso = 0
			cd["LeftArm"] = 0
			cd["RightArm"] = 0
			cd["RightLeg"] = 0
			cd["LeftLeg"] = 0
			humanoid:ApplyDescription(cd)
		end
		
		
		
	end)
	
end)
