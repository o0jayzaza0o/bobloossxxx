--!strict
-- Upgrade shop on the dock

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Build = require(script.Parent.Build)
local PlayerDataService = require(script.Parent.PlayerDataService)
local PlayerStateService = require(script.Parent.PlayerStateService)
local WorldService = require(script.Parent.WorldService)

local ShopService = {}

local function buy(player: Player, kind: Config.UpgradeKind)
	local data = PlayerDataService.GetData(player)
	if data == nil then
		return
	end
	local upgrade = Config.UPGRADES[kind]
	local level = data.Upgrades[kind]
	local price = upgrade.prices[level]
	if price == nil then
		PlayerStateService.Notify(player, `{upgrade.label} is already maxed`)
	elseif data.Coins < price then
		PlayerStateService.Notify(player, `Not enough coins, need {price}`)
	else
		data.Coins -= price
		data.Upgrades[kind] = level + 1
		PlayerStateService.Notify(player, `Upgraded {upgrade.label} to level {level + 1}`)
		PlayerStateService.Sync(player)
	end
end

local function buildStand(kind: Config.UpgradeKind, x: number, color: Color3)
	local label = Config.UPGRADES[kind].label
	local stand = Build.part(
		WorldService.Folder,
		`Shop{kind}`,
		Vector3.new(6, 4, 4),
		CFrame.new(x, Config.SURFACE_Y + 3, -135),
		color
	)
	Build.label(stand, label, 4)
	Build.prompt(stand, "Upgrade", label, 0.6).Triggered:Connect(function(player)
		buy(player, kind)
	end)
end

function ShopService.Start()
	buildStand("Oxygen", -50, Color3.fromRGB(70, 190, 255))
	buildStand("Suit", -30, Color3.fromRGB(255, 150, 60))
	buildStand("Bag", 30, Color3.fromRGB(180, 120, 255))
end

return ShopService
