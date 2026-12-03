--!strict
-- Builds the sea, seabed, dock and decorations from code at server start

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Build = require(script.Parent.Build)

local SURFACE = Config.SURFACE_Y
local HALF = Config.SEA_HALF
local FLOOR = SURFACE - Config.SEA_DEPTH
local DOCK_TOP = SURFACE + 1
local WOOD = Color3.fromRGB(150, 105, 65)

local folder = Instance.new("Folder")
folder.Name = "DiveWorld"

local WorldService = {}

WorldService.Folder = folder
WorldService.SpawnCFrame = CFrame.new(0, DOCK_TOP + 5, -135)

local function buildSea()
	local terrain = workspace.Terrain
	local chunk = HALF / 2
	for ix = -2, 1 do
		for iz = -2, 1 do
			local x = (ix + 0.5) * chunk
			local z = (iz + 0.5) * chunk
			terrain:FillBlock(
				CFrame.new(x, SURFACE - Config.SEA_DEPTH / 2, z),
				Vector3.new(chunk, Config.SEA_DEPTH, chunk),
				Enum.Material.Water
			)
			terrain:FillBlock(
				CFrame.new(x, FLOOR - 6, z),
				Vector3.new(chunk, 12, chunk),
				Enum.Material.Sand
			)
		end
		task.wait()
	end
	-- Rock walls around the sea so players cannot swim out of the world
	local height = Config.SEA_DEPTH + 12
	local y = SURFACE - height / 2
	for _, side in { -1, 1 } do
		terrain:FillBlock(
			CFrame.new(side * (HALF + 6), y, 0),
			Vector3.new(12, height, HALF * 2 + 24),
			Enum.Material.Rock
		)
		terrain:FillBlock(
			CFrame.new(0, y, side * (HALF + 6)),
			Vector3.new(HALF * 2 + 24, height, 12),
			Enum.Material.Rock
		)
		task.wait()
	end
	terrain.WaterTransparency = 0.85
	terrain.WaterColor = Color3.fromRGB(20, 110, 140)
end

local function buildDock()
	Build.part(
		folder,
		"Dock",
		Vector3.new(240, 3, 80),
		CFrame.new(0, DOCK_TOP - 1.5, -160),
		WOOD,
		Enum.Material.WoodPlanks
	)
	-- Ramps into the water for climbing back onto the dock
	for _, x in { -80, 0, 80 } do
		Build.part(
			folder,
			"Ramp",
			Vector3.new(16, 1, 26),
			CFrame.new(x, DOCK_TOP - 5, -108) * CFrame.Angles(math.rad(20), 0, 0),
			WOOD,
			Enum.Material.WoodPlanks
		)
	end
	local spawnPad = Instance.new("SpawnLocation")
	spawnPad.Name = "DiveSpawn"
	spawnPad.Size = Vector3.new(10, 1, 10)
	spawnPad.CFrame = CFrame.new(0, DOCK_TOP + 0.5, -135)
	spawnPad.Anchored = true
	spawnPad.Neutral = true
	spawnPad.Color = Color3.fromRGB(80, 200, 220)
	spawnPad.Parent = folder
end

local function decorate()
	local random = Random.new(7)
	local colors = {
		Color3.fromRGB(255, 100, 130),
		Color3.fromRGB(255, 160, 60),
		Color3.fromRGB(170, 90, 255),
	}
	for _ = 1, 90 do
		local x = random:NextNumber(-HALF + 10, HALF - 10)
		local z = random:NextNumber(-HALF + 10, HALF - 10)
		local h = random:NextNumber(4, 18)
		local weed = Build.part(
			folder,
			"Seaweed",
			Vector3.new(1, h, 1),
			CFrame.new(x, FLOOR + h / 2, z) * CFrame.Angles(0, random:NextNumber(0, 6), 0.12),
			Color3.fromRGB(40, 150, 80),
			Enum.Material.Grass
		)
		weed.CanCollide = false
	end
	for i = 1, 40 do
		local x = random:NextNumber(-HALF + 10, HALF - 10)
		local z = random:NextNumber(-HALF + 10, HALF - 10)
		local s = random:NextNumber(2, 5)
		local coral = Build.part(
			folder,
			"Coral",
			Vector3.new(s, s, s),
			CFrame.new(x, FLOOR + s / 3, z),
			colors[i % #colors + 1],
			Enum.Material.Neon
		)
		coral.Shape = Enum.PartType.Ball
		if i <= 12 then
			local light = Instance.new("PointLight")
			light.Color = coral.Color
			light.Range = 30
			light.Parent = coral
		end
	end
	-- Depth zone markers on the wall
	for _, zone in Config.ZONES do
		local marker = Build.part(
			folder,
			"DepthMarker",
			Vector3.new(HALF * 2, 0.6, 0.6),
			CFrame.new(0, SURFACE - zone.maxDepth, HALF - 1),
			Color3.fromRGB(120, 230, 255),
			Enum.Material.Neon
		)
		marker.CanCollide = false
		Build.label(marker, `{zone.name} ({zone.minDepth}-{zone.maxDepth} m)`, 3)
	end
end

function WorldService.Start()
	folder.Parent = workspace
	buildDock()
	buildSea()
	decorate()
end

return WorldService
