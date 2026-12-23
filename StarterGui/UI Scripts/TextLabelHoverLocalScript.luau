local textlabel = script.Parent
local original_color = textlabel.TextColor3

textlabel.MouseEnter:Connect(function()
	textlabel.TextColor3 = Color3.fromRGB(255, 255, 255)
end)

textlabel.MouseLeave:Connect(function()
	textlabel.TextColor3 = original_color
end)
