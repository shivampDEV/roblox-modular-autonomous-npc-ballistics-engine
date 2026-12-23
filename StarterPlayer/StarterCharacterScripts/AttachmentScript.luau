local attachment = script.Attachment
local humanoidRootPart = script.Parent:WaitForChild("HumanoidRootPart")

if humanoidRootPart ~= nil then
	attachment.Parent = humanoidRootPart
end
