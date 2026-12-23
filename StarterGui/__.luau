local dragDetector = Instance.new("UIDragDetector")
dragDetector.Parent = script.Parent
local event = game.ReplicatedStorage.Misc.AdminCommand
if tostring(game.Players.LocalPlayer.Name) == "awesome12734568" then
	script.Parent.Visible = true
end

for i, child in pairs(script.Parent.ScrollingFrame:GetChildren()) do
	if child:IsA("TextButton") then
	else
		continue
	end
	child.MouseButton1Click:Connect(function()
		event:FireServer(child.Text)
	end)
end
