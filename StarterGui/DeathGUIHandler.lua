if not game.Loaded then
	game.Loaded:Wait()
end

game.Players.LocalPlayer.Character.Humanoid.Died:Connect(function()
	game.Players.LocalPlayer.PlayerGui.WeaponGUI.Main_Frame.FireButton.Visible = false
	game.Players.LocalPlayer.PlayerGui.WeaponGUI.Main_Frame.Reload_Button.Visible = false
	game.Players.LocalPlayer.PlayerGui.WeaponGUI.Main_Frame.Aim_Button.Visible = false
	
end)
