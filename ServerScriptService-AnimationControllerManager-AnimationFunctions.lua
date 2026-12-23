local controller_module = {}

function controller_module.LoadThisAnimation(player:Player, animation:Animation)
	local controller = player.Character.Humanoid.Animator:LoadAnimation(animation)
	return controller
end
function controller_module.ClearAllAnimationOfPlayer(player:Player)
	player.Character.Humanoid.Animator:ClearAllTracks()
end

function controller_module.CheckIfAnimationIsLoaded(player:Player, animation: Animation)
	for i, animation_track in pairs(player.Character.Humanoid.Animator:GetPlayingAnimationTracks()) do
		if animation_track.Animation.AnimationId == animation.AnimationId then
			return true
		end
	end
	return false
end
function controller_module.GetLoadedAnimationFromPlayer(player:Player, animation: Animation)
	for i, animation_track in pairs(player.Character.Humanoid.Animator:GetPlayingAnimationTracks()) do
		if animation_track.Animation.AnimationId == animation.AnimationId then
			return animation_track
		end
	end
	return nil
end
return controller_module
