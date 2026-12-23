local database = {}
local firesystem_db = game.ReplicatedStorage.FireSystemNPC_DB
function database.doesNpcExist(serial_number)
	if database[serial_number] == nil then
		return false
	end
	return true
end
function database.setNpc(serial_number:number, specialRig: boolean, typeOfSpecialRig: string)
	
	
	if specialRig == true then
		database[serial_number] = {
			["Tool_"] = "",
			["Health"] = 0,
			["Reloading"] = false,
			["SpecialRig"] = typeOfSpecialRig,
			
		}
		local folder = Instance.new("Folder")
		folder.Name = tostring(serial_number)
		local tool_value = Instance.new("StringValue")
		tool_value.Parent = folder
		tool_value.Value = ""
		tool_value.Name = "Tool_"
		local health_value = Instance.new("NumberValue")
		health_value.Parent = folder
		health_value.Value = 0
		health_value.Name = "Health"
		local reloading_value = Instance.new("BoolValue")
		reloading_value.Parent = folder
		reloading_value.Value = false
		reloading_value.Name = "Reloading"
		local specialrig_value = Instance.new("StringValue")
		specialrig_value.Parent = folder
		specialrig_value.Value = typeOfSpecialRig
		specialrig_value.Name = "SpecialRig"
		folder.Parent = firesystem_db
		
	else
		database[serial_number] = {
			["Tool_"] = "",
			["Health"] = 0,
			["Reloading"] = false
		}
		local folder = Instance.new("Folder")
		folder.Name = tostring(serial_number)
		local tool_value = Instance.new("StringValue")
		tool_value.Parent = folder
		tool_value.Value = ""
		tool_value.Name = "Tool_"
		local health_value = Instance.new("NumberValue")
		health_value.Parent = folder
		health_value.Value = 0
		health_value.Name = "Health"
		local reloading_value = Instance.new("BoolValue")
		reloading_value.Parent = folder
		reloading_value.Value = false
		reloading_value.Name = "Reloading"
		
		folder.Parent = firesystem_db
	end
end
function database.removeNpc(serial_number:number)
	firesystem_db:FindFirstChild(tostring(serial_number)):Destroy()
	table.remove(database, serial_number)
	
end
function database.getNpcSettings(serial_number:number)
	return database[serial_number]
end
function database.giveNpcTool(serial_number:number, name_of_tool:string)

	firesystem_db:FindFirstChild(tostring(serial_number)):FindFirstChild("Tool_").Value = name_of_tool
	database[serial_number].Tool_ = name_of_tool
end
function database.setNpcHealth(serial_number:number, health:number)
	firesystem_db:FindFirstChild(tostring(serial_number)):FindFirstChild("Health").Value = health
	database[serial_number].Health = health
end
return database
