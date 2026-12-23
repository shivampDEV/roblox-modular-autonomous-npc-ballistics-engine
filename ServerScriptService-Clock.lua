local gm = require(game.ServerScriptService.Game_Module)

local clock_task = task.spawn(function()
	local switch = "Night"
	while task.wait(10) do
		gm.Lighting_Service.ClockTime += 0.1
		if (gm.Lighting_Service.Day_Start_Time.Value < gm.Lighting_Service.ClockTime and gm.Lighting_Service.Night_Start_Time.Value > gm.Lighting_Service.ClockTime) then
			
			if switch == "Night" then
				for i, child in pairs(game.Workspace.Maps:GetDescendants()) do
					if tostring(child.Name) == "LightD" then
						child.Enabled = false
					end
				end
				switch = "Day"
			end
		elseif (switch == "Day") then
			for i, child in pairs(game.Workspace.Maps:GetDescendants()) do
				if tostring(child.Name) == "LightD" then
					child.Enabled = true
				end
			end
			switch = "Night"
		end		
	end
end)




