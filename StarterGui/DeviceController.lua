local button = script.Parent

button.MouseButton1Click:Connect(function()
	script.Parent.Parent.Parent.Parent.Parent.Camera_Settings.DeviceType.Value = tostring(button.Name)
end)
