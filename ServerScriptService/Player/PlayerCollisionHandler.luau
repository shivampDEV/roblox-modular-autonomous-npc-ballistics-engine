local physics_service = game:GetService("PhysicsService")
game.Players.PlayerAdded:Connect(function(player)
	player.CharacterAdded:Connect(function(character)
		for i, child in pairs(character:GetChildren()) do
			if child:IsA("BasePart") then
				child.CollisionGroup = "Player"
			end
		end
	end)
end)
