local label = script.Parent
local original_color_of_text_label = label.TextColor3
label:GetPropertyChangedSignal("Text"):Connect(function()
	if tonumber(label.Text) ~= nil  then
		label.TextColor3 = Color3.new(1, 0.12549, 0.184314)
		task.wait(0.09)
		label.TextColor3 = original_color_of_text_label
	end
end)
