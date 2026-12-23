local button = script.Parent
local current_color = button.TextColor3
local target_color = Color3.new(1, 1, 1)
button.MouseEnter:Connect(function()
	button.TextColor3 = target_color
end)
button.MouseLeave:Connect(function()
	button.TextColor3 = current_color
end)
