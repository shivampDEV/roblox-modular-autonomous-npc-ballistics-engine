local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Remote = ReplicatedStorage:WaitForChild("PollEvent")

local Poll = {}
Poll.__index = Poll

local ActivePolls = {}
local ClockEvent = game.ReplicatedStorage.Misc.ClockEvent


function Poll.newTimer(seconds, players)
	for i, plr in players do
		ClockEvent:FireClient(plr, seconds)
	end
end
function Poll.new(title:string, options:{string}, timeLimit:number)
	local self = setmetatable({}, Poll)
	
	self.Id = tostring(os.clock())
	self.Title = title
	self.Options = options
	self.TimeLimit = timeLimit
	
	self.Votes = {}
	self.PlayerVotes = {}
	
	for _, option in ipairs(options) do
		self.Votes[option] = 0
	end
	
	return self
end

function Poll:GetResults()
	return self.Votes
end

function Poll:GetWinner()
	local winner
	local highest = -1
	
	for option, votes in pairs(self.Votes) do
		if votes > highest then
			highest = votes
			winner = option
		end
	end
	
	return winner, highest
end

function Poll:Vote(player, option)
	-- Only invited players can vote
	if not self.AllowedPlayers[player.UserId] then
		return false
	end
	
	-- Already voted
	if self.PlayerVotes[player.UserId] then
		return false
	end
	
	if self.Votes[option] == nil then
		return false
	end
	
	self.PlayerVotes[player.UserId] = option
	self.Votes[option] += 1
	
	return true
end

function Poll:End()
	ActivePolls[self.Id] = nil
	
	local winner, votes = self:GetWinner()
	
	print("Poll Ended")
	print("Winner:", winner)
	print("Votes:", votes)
	
	Remote:FireAllClients("PollEnded", {
		Winner = winner,
		Votes = self.Votes
	})
end

function Poll:Push(players)
	ActivePolls[self.Id] = self
	
	-- Store who can vote
	self.AllowedPlayers = {}
	
	for _, player in ipairs(players) do
		self.AllowedPlayers[player.UserId] = true
		
		Remote:FireClient(player, "CreatePoll", {
			Id = self.Id,
			Title = self.Title,
			Options = self.Options,
			TimeLimit = self.TimeLimit
		})
	end
	
	task.delay(self.TimeLimit, function()
		if ActivePolls[self.Id] then
			self:End()
		end
	end)
end

Remote.OnServerEvent:Connect(function(player, action, pollId, option)
	if action ~= "Vote" then
		return
	end
	
	local poll = ActivePolls[pollId]
	
	if not poll then
		return
	end
	
	poll:Vote(player, option)
end)

return Poll
