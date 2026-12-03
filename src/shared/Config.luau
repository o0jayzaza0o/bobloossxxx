--!strict
-- Constants shared by server and client
-- (lives in ReplicatedStorage, visible to clients: no secrets here)

export type Fish = {
	name: string,
	value: number, -- sale price when the tank is full
	income: number, -- coins per second while in the aquarium
	color: Color3,
	size: number,
}

export type Zone = {
	name: string,
	minDepth: number,
	maxDepth: number,
	fish: { string },
	chestCoins: number,
}

local fish: { [string]: Fish } = {
	Clown = {
		name = "Clownfish",
		value = 10,
		income = 1,
		color = Color3.fromRGB(255, 130, 30),
		size = 1.6,
	},
	Tang = {
		name = "Blue Tang",
		value = 15,
		income = 1,
		color = Color3.fromRGB(40, 110, 255),
		size = 1.8,
	},
	Puffer = {
		name = "Pufferfish",
		value = 40,
		income = 3,
		color = Color3.fromRGB(240, 220, 90),
		size = 2.4,
	},
	Angel = {
		name = "Angelfish",
		value = 55,
		income = 4,
		color = Color3.fromRGB(250, 250, 160),
		size = 2.2,
	},
	Sword = {
		name = "Swordfish",
		value = 150,
		income = 10,
		color = Color3.fromRGB(90, 140, 190),
		size = 3.4,
	},
	Manta = {
		name = "Manta Ray",
		value = 200,
		income = 14,
		color = Color3.fromRGB(60, 60, 90),
		size = 4,
	},
	Angler = {
		name = "Anglerfish",
		value = 500,
		income = 35,
		color = Color3.fromRGB(120, 255, 200),
		size = 3,
	},
	Dragon = {
		name = "Deep Sea Dragonfish",
		value = 900,
		income = 60,
		color = Color3.fromRGB(255, 60, 180),
		size = 4.5,
	},
}

local zones: { Zone } = {
	{
		name = "Coral Reef",
		minDepth = 8,
		maxDepth = 50,
		fish = { "Clown", "Tang" },
		chestCoins = 50,
	},
	{
		name = "Deep Water",
		minDepth = 55,
		maxDepth = 100,
		fish = { "Puffer", "Angel" },
		chestCoins = 200,
	},
	{
		name = "Twilight Zone",
		minDepth = 105,
		maxDepth = 150,
		fish = { "Sword", "Manta" },
		chestCoins = 700,
	},
	{
		name = "Abyss",
		minDepth = 155,
		maxDepth = 195,
		fish = { "Angler", "Dragon" },
		chestCoins = 2500,
	},
}

export type UpgradeKind = "Oxygen" | "Suit" | "Bag"

export type Upgrade = {
	label: string,
	values: { number }, -- value at each level
	prices: { number }, -- prices[i] = price to upgrade from level i to i+1
}

local upgrades: { [string]: Upgrade } = {
	Oxygen = {
		label = "Oxygen Tank",
		values = { 30, 60, 100, 160 },
		prices = { 150, 800, 4000 },
	},
	Suit = {
		label = "Pressure Suit",
		values = { 60, 110, 160, 220 },
		prices = { 250, 1200, 6000 },
	},
	Bag = {
		label = "Fish Bag",
		values = { 3, 5, 8, 12 },
		prices = { 100, 600, 3000 },
	},
}

local Config = {
	GAME_NAME = "TeamGame",
	VERSION = "0.2.0",

	-- World (water surface is high up to avoid the Baseplate)
	SURFACE_Y = 300,
	SEA_DEPTH = 200,
	SEA_HALF = 200,

	OXYGEN_REFILL_PER_SEC = 30,
	DROWN_DAMAGE_PER_SEC = 12,
	PRESSURE_DAMAGE_PER_SEC = 10,
	PRESSURE_DAMAGE_PER_STUD = 0.6,

	DIVE_SPEED = 20,
	AQUARIUM_CAPACITY = 30,
	FISH_PER_ZONE = 14,
	CHESTS_PER_ZONE = 3,
	CATCH_SECONDS = 1.2,
	FISH_RESPAWN_SECONDS = 10,
	CHEST_RESPAWN_SECONDS = 90,

	FISH = fish,
	ZONES = zones,
	UPGRADES = upgrades,
}

return table.freeze(Config)
