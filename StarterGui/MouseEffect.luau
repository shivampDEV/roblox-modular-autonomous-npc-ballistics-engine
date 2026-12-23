local mouse = game.Players.LocalPlayer:GetMouse()

local userInputService = game:GetService("UserInputService")
local tween_service = game:GetService("TweenService")

local tweenInfo = TweenInfo.new(.5, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, 0, false)

userInputService.InputBegan:Connect(function(input)
	if game.Players.LocalPlayer.PlayerGui.MenuGUI.Frame.Visible == false then
		return
	end
	if input.KeyCode == Enum.KeyCode.MouseLeftButton or input.KeyCode == Enum.KeyCode.Unknown then
		local effect = script.Parent.Wave:Clone()
		effect.Parent=script.Parent
		effect.Position=UDim2.new(0,mouse.X-25,0,mouse.Y-25)
		local t = tween_service:Create(effect.UIStroke, tweenInfo, {Transparency=1, Thickness=1})
		
		effect.Visible = true
		t:Play()
		task.wait(.6)
		effect:Destroy()
	end
end)
