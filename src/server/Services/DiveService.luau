--!strict
-- Oxygen and water pressure (all computed on the server)

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local PlayerStateService = require(script.Parent.PlayerStateService)
local WorldService = require(script.Parent.WorldService)

local TICK = 0.2

local oxygen: { [Player]: number } = {}

local DiveService = {}

local function onCharacterAdded(player: Player, character: Model)
	oxygen[player] = PlayerStateService.UpgradeValue(player, "Oxygen")
	local humanoid = character:WaitForChild("Humanoid", 10) :: Humanoid?
	if humanoid == nil then
		return
	end
	humanoid.Died:Connect(function()
		local list = PlayerStateService.GetCarried(player)
		if #list > 0 then
			PlayerStateService.Notify(player, `You passed out! Lost {#list} fish from your bag`)
			table.clear(list)
		end
	end)
	task.defer(function()
		if character.Parent then
			character:PivotTo(WorldService.SpawnCFrame)
		end
	end)
end

local function step(player: Player)
	local character = player.Character
	if character == nil then
		return
	end
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local head = character:FindFirstChild("Head")
	if humanoid == nil or head == nil or not head:IsA("BasePart") or humanoid.Health <= 0 then
		return
	end
	local depth = math.max(0, Config.SURFACE_Y - head.Position.Y)
	local maxOxygen = PlayerStateService.UpgradeValue(player, "Oxygen")
	local current = oxygen[player] or maxOxygen
	if depth > 0.5 then
		current = math.max(0, current - TICK)
	else
		current = math.min(maxOxygen, current + Config.OXYGEN_REFILL_PER_SEC * TICK)
	end
	oxygen[player] = current

	local damage = 0
	if current <= 0 then
		damage += Config.DROWN_DAMAGE_PER_SEC
	end
	local over = depth - PlayerStateService.UpgradeValue(player, "Suit")
	if over > 0 then
		damage += Config.PRESSURE_DAMAGE_PER_SEC + over * Config.PRESSURE_DAMAGE_PER_STUD
	end
	if damage > 0 then
		humanoid:TakeDamage(damage * TICK)
	end

	player:SetAttribute("Depth", depth)
	player:SetAttribute("Oxygen", current)
	player:SetAttribute("MaxOxygen", maxOxygen)
	PlayerStateService.Sync(player)
end

local function onPlayerAdded(player: Player)
	player.CharacterAdded:Connect(function(character)
		onCharacterAdded(player, character)
	end)
	if player.Character then
		task.spawn(onCharacterAdded, player, player.Character)
	end
end

function DiveService.Start()
	Players.PlayerAdded:Connect(onPlayerAdded)
	for _, player in Players:GetPlayers() do
		onPlayerAdded(player)
	end
	Players.PlayerRemoving:Connect(function(player)
		oxygen[player] = nil
	end)
	task.spawn(function()
		while true do
			task.wait(TICK)
			for _, player in Players:GetPlayers() do
				step(player)
			end
		end
	end)
end

return DiveService
