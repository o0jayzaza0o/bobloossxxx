--!strict
-- Carried fish, and syncing values to the HUD via attributes

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Remotes = require(ReplicatedStorage.Shared.Remotes)
local PlayerDataService = require(script.Parent.PlayerDataService)

local carried: { [Player]: { string } } = {}
local notifyRemote: RemoteEvent

local PlayerStateService = {}

function PlayerStateService.Notify(player: Player, message: string)
	notifyRemote:FireClient(player, message)
end

function PlayerStateService.GetCarried(player: Player): { string }
	local list = carried[player]
	if list == nil then
		list = {}
		carried[player] = list
	end
	return list
end

function PlayerStateService.UpgradeValue(player: Player, kind: Config.UpgradeKind): number
	local data = PlayerDataService.GetData(player)
	local level = if data then data.Upgrades[kind] else 1
	local values = Config.UPGRADES[kind].values
	return values[math.clamp(level, 1, #values)]
end

function PlayerStateService.Sync(player: Player)
	local data = PlayerDataService.GetData(player)
	if data == nil then
		return
	end
	local income = 0
	for _, id in data.Aquarium do
		local info = Config.FISH[id]
		if info then
			income += info.income
		end
	end
	player:SetAttribute("Coins", data.Coins)
	player:SetAttribute("Income", income)
	player:SetAttribute("AquariumCount", #data.Aquarium)
	player:SetAttribute("Carried", #PlayerStateService.GetCarried(player))
	player:SetAttribute("BagSize", PlayerStateService.UpgradeValue(player, "Bag"))
	player:SetAttribute("MaxDepth", PlayerStateService.UpgradeValue(player, "Suit"))
	player:SetAttribute("OxygenLevel", data.Upgrades.Oxygen)
	player:SetAttribute("SuitLevel", data.Upgrades.Suit)
	player:SetAttribute("BagLevel", data.Upgrades.Bag)
end

function PlayerStateService.Start()
	notifyRemote = Remotes.Notify()
	Players.PlayerRemoving:Connect(function(player)
		carried[player] = nil
	end)
end

return PlayerStateService
