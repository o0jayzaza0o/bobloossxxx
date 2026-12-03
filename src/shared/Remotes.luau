--!strict
-- RemoteEvent the server uses to send notifications to clients

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local NAME = "NotifyEvent"

local Remotes = {}

function Remotes.Notify(): RemoteEvent
	local existing = ReplicatedStorage:FindFirstChild(NAME)
	if existing then
		return existing :: RemoteEvent
	end
	if RunService:IsServer() then
		local remote = Instance.new("RemoteEvent")
		remote.Name = NAME
		remote.Parent = ReplicatedStorage
		return remote
	end
	return ReplicatedStorage:WaitForChild(NAME) :: RemoteEvent
end

return Remotes
