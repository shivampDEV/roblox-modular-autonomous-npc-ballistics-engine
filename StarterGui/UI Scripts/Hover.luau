local object = script.Parent

local object_transparencies = {
	["Background"]=object.BackgroundTransparency,
	["Text"]=object.TextTransparency
}

local hover_transparencies = {
	["Background"]=0.7,
	["Text"]=0.2
}

local tween_service = game:GetService("TweenService")
local tween_info = TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut)

object.MouseEnter:Connect(function()
	tween_service:Create(object, tween_info, {BackgroundTransparency=hover_transparencies["Background"]}):Play()
	tween_service:Create(object, tween_info, {TextTransparency=hover_transparencies["Text"]}):Play()
end)
object.MouseLeave:Connect(function()
	tween_service:Create(object, tween_info, {BackgroundTransparency=object_transparencies["Background"]}):Play()
	tween_service:Create(object, tween_info, {TextTransparency=object_transparencies["Text"]}):Play()
end)
