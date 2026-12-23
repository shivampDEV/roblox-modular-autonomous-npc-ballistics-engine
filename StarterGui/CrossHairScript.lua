local event = game.ReplicatedStorage.Gun_Events:FindFirstChild("System_Client_Hit", true)
task.wait(0.1)
script.Parent.Visible = false
local ui_hit = script.Parent.Parent.UI_Hit

game.Players.LocalPlayer.PlayerGui.MenuGUI.Frame:GetPropertyChangedSignal("Visible"):Connect(function()
	if game.Players.LocalPlayer.PlayerGui.MenuGUI.Frame.Visible == false then
		script.Parent.Visible = true
	end
end)

event.OnClientEvent:Connect(function()
	local clone = ui_hit:Clone()
	clone.Parent = script.Parent.Parent
	for i, child in pairs(clone:GetChildren()) do
		child.Visible = true
	end
	task.wait(0.25)
	clone:Destroy()
end)

