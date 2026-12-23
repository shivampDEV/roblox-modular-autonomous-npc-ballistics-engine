if not game:IsLoaded() then
	game.Loaded:Wait()
end

local music_event = game.ReplicatedStorage.Music

music_event.OnClientEvent:Connect(function(music)
	for i, track:Sound in pairs(script:GetChildren()) do
		if track.Name == music and track.Playing==true then
			continue
		end
		track.Playing=false
		track.TimePosition=0
	end
	if not music then
		return
	end
	if script[music] then
		script[music].Playing=true
	end
end)
