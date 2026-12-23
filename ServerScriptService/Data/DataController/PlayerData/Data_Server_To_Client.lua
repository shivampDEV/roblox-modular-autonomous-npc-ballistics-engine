script.Parent.ChildAdded:Connect(function(child)
	if child:IsA("Folder") then
		local clone = child:Clone()
		clone.Parent = game.Workspace.Misc
		child.ChildAdded:Connect(function(c)
			local cloneC = c:Clone()
			cloneC.Parent = clone
			if c:IsA("StringValue") or c:IsA("NumberValue") then
				c.Changed:Connect(function()
					cloneC.Value = c.Value
				end)
			end
		end)
	end
	
end)
game.Players.PlayerRemoving:Connect(function(player)
	if game.Workspace.Misc:FindFirstChild(tostring(player.Name)) == nil then
		return
	else
		local misc = game.Workspace.Misc:FindFirstChild(tostring(player.Name))
		misc:Destroy()
	end
end)
