local module = {}

local tween_service = game:GetService("TweenService")

function module.Tween(object: Object, seconds: number, properties: {}, play:boolean)
	local tween = tween_service:Create(object, TweenInfo.new(seconds), properties)
	if play==true then
		tween:Play()
	end
	return tween
end

return module
