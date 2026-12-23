
local Pool = {}
Pool.__index = Pool

function Pool.new()
	local self = setmetatable({}, Pool)
	
	self.Pools = {}
	
	return self
end

function Pool:RegisterType(typeName: string, template: Instance, initialSize: number?)
	initialSize = initialSize or 10
	
	self.Pools[typeName] = {
		Template = template,
		Available = {},
		InUse = {},
	}
	
	local pool = self.Pools[typeName]
	
	for i = 1, initialSize do
		local clone = template:Clone()
		clone.Parent = nil
		table.insert(pool.Available, clone)
	end
end

function Pool:Get(typeName: string): Instance?
	local pool = self.Pools[typeName]
	
	if not pool then
		warn(`Pool type "{typeName}" does not exist`)
		return nil
	end
	
	local object
	
	if #pool.Available > 0 then
		object = table.remove(pool.Available)
	else
		object = pool.Template:Clone()
	end
	
	pool.InUse[object] = true
	object:SetAttribute("PoolType", typeName)
	
	return object
end

function Pool:Release(object: Instance)
	local typeName = object:GetAttribute("PoolType")
	if not typeName then
		return
	end
	local pool = self.Pools[typeName]
	
	if not pool or not pool.InUse[object] then
		return
	end
	pool.InUse[object] = nil
	object.Parent = nil
	if object:IsA("BasePart") then
		object.AssemblyLinearVelocity = Vector3.zero
		object.AssemblyAngularVelocity = Vector3.zero
	end
	table.insert(pool.Available, object)
end

function Pool:GetAvailableCount(typeName: string)
	local pool = self.Pools[typeName]
	return pool and #pool.Available or 0
end

function Pool:GetPool(typeName: string)
	return self.Pools[typeName]
end

return Pool
