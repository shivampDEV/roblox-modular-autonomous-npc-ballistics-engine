local notification_event = game.ReplicatedStorage.GameHandlingEvents.Notification

local notification_service = require(game.ReplicatedStorage.NotificationService)


notification_event.OnClientEvent:Connect(function(msg, duration, title, radio)
	
	if radio then
		local sound = script.radio_beep:Clone()
		sound.Parent = game.Players.LocalPlayer.Character
		sound:Destroy()
		notification_service:PushRadio(msg, duration)
		return
	end
	local sound = script.notification_sound:Clone()
	sound.Parent = game.Players.LocalPlayer.Character
	sound:Destroy()
	if title then
		notification_service:Push(title, msg, duration)
	else
		notification_service:Push("NOTIFICATION", msg, duration)
	end
	
end)
