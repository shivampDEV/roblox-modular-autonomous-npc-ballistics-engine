if not game:IsLoaded() then
	game.Loaded:Wait()
end

local regular_fog_settings = {
	FogEnd=500,
	FogStart=30,
	FogColor=Color3.fromRGB(192, 192, 192)
}
local fog={}
fog.Lighting = game:GetService("Lighting")
function fog.set(fog_settings:{Object})
	fog.Lighting.FogStart=fog_settings.FogStart
	fog.Lighting.FogEnd=fog_settings.FogEnd
	fog.Lighting.FogColor=fog_settings.FogColor
	return
end
function fog.default()
	fog.set(regular_fog_settings)
	return
end


function fog.gameDefault()
	fog.default()
	local ____ = {
		FogEnd=270,
		FogStart=10,
		FogColor=Color3.fromRGB(192, 192, 192)
	}
	fog.set(____)
	return
end

game.ReplicatedStorage.GameHandlingEvents.FogHandler.OnClientEvent:Connect(function(fog_settings)
	fog.set(fog_settings)
	return
end)
