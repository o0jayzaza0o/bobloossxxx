--!strict
-- Player saves with ProfileStore (session lock prevents data loss and item duplication)
-- Docs: https://madstudioroblox.github.io/ProfileStore/api

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ServerScriptService = game:GetService("ServerScriptService")

local ProfileStore = require(ServerScriptService.ServerPackages.ProfileStore)

-- true = Studio tests use the Mock store (nothing is really saved)
-- Set to false to test real saving in the dev game
-- (also enable Game Settings → Security → Enable Studio Access to API Services)
local USE_MOCK_IN_STUDIO = true

-- Default data for new players
-- New fields are fine: Reconcile() fills them in for existing players
local PROFILE_TEMPLATE = {
	Coins = 0,
	Level = 1,
	Aquarium = {} :: { string }, -- ids of fish in the aquarium
	Upgrades = { Oxygen = 1, Suit = 1, Bag = 1 },
}

export type PlayerData = typeof(PROFILE_TEMPLATE)

local baseStore = ProfileStore.New("PlayerData_v1", PROFILE_TEMPLATE)
local PlayerStore = if USE_MOCK_IN_STUDIO and RunService:IsStudio()
	then baseStore.Mock
	else baseStore

local profiles: { [Player]: any } = {}

local PlayerDataService = {}

local function onPlayerAdded(player: Player)
	local profile = PlayerStore:StartSessionAsync(`{player.UserId}`, {
		-- Stop waiting if the player leaves before loading finishes
		Cancel = function()
			return player.Parent ~= Players
		end,
	})

	if profile == nil then
		player:Kick("Failed to load your data. Please rejoin.")
		return
	end

	profile:AddUserId(player.UserId) -- for GDPR data deletion requests
	profile:Reconcile() -- fill in fields newly added to PROFILE_TEMPLATE

	-- If the session ends (e.g. player joined another server), kick to avoid duplicate data
	profile.OnSessionEnd:Connect(function()
		profiles[player] = nil
		player:Kick("Your data was opened elsewhere. Please rejoin.")
	end)

	if player.Parent == Players then
		profiles[player] = profile
		print(`[PlayerData] Loaded data for {player.Name}`, profile.Data)
	else
		-- Player left while loading
		profile:EndSession()
	end
end

local function onPlayerRemoving(player: Player)
	local profile = profiles[player]
	if profile ~= nil then
		profile:EndSession()
	end
end

-- Read player data (returns nil until loaded)
-- Server only. Never trust values sent by the client
function PlayerDataService.GetData(player: Player): PlayerData?
	local profile = profiles[player]
	return if profile ~= nil then profile.Data else nil
end

function PlayerDataService.Start()
	-- Handle players who joined before this script started
	for _, player in Players:GetPlayers() do
		task.spawn(onPlayerAdded, player)
	end
	Players.PlayerAdded:Connect(onPlayerAdded)
	Players.PlayerRemoving:Connect(onPlayerRemoving)
end

return PlayerDataService
