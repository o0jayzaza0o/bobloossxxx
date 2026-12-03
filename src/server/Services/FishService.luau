--!strict
-- Spawns fish and treasure chests by depth zone

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Config = require(ReplicatedStorage.Shared.Config)
local Build = require(script.Parent.Build)
local PlayerDataService = require(script.Parent.PlayerDataService)
local PlayerStateService = require(script.Parent.PlayerStateService)
local WorldService = require(script.Parent.WorldService)

local random = Random.new()

local FishService = {}

local function isAlive(player: Player): boolean
	local character = player.Character
	if character == nil then
		return false
	end
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	return humanoid ~= nil and humanoid.Health > 0
end

local function randomPoint(zone: Config.Zone): Vector3
	local limit = Config.SEA_HALF - 40
	return Vector3.new(
		random:NextNumber(-limit, limit),
		Config.SURFACE_Y - random:NextNumber(zone.minDepth, zone.maxDepth),
		random:NextNumber(-80, limit)
	)
end

-- Builds a fish: body + tail + eyes (reused for aquarium display)
function FishService.BuildFish(parent: Instance, id: string, cframe: CFrame, scale: number): Part
	local info = Config.FISH[id]
	local s = info.size * scale
	local body = Build.part(parent, id, Vector3.new(s * 0.6, s * 0.8, s * 1.5), cframe, info.color)
	local mesh = Instance.new("SpecialMesh")
	mesh.MeshType = Enum.MeshType.Sphere
	mesh.Parent = body
	body.CanCollide = false

	local function attach(piece: BasePart, size: Vector3, offset: CFrame, color: Color3)
		piece.Size = size
		piece.CFrame = cframe * offset
		piece.Color = color
		piece.CanCollide = false
		piece.Massless = true
		local weld = Instance.new("WeldConstraint")
		weld.Part0 = body
		weld.Part1 = piece
		weld.Parent = piece
		piece.Parent = body
	end

	local tail = Vector3.new(s * 0.1, s * 0.4, s * 0.5)
	local turn = CFrame.Angles(0, math.pi, 0)
	attach(Instance.new("WedgePart"), tail, CFrame.new(0, s * 0.2, s * 0.9) * turn, info.color)
	attach(
		Instance.new("WedgePart"),
		tail,
		CFrame.new(0, -s * 0.2, s * 0.9) * turn * CFrame.Angles(0, 0, math.pi),
		info.color
	)
	local eye = Vector3.one * s * 0.14
	for _, side in { -1, 1 } do
		attach(
			Instance.new("Part"),
			eye,
			CFrame.new(side * s * 0.26, s * 0.12, -s * 0.5),
			Color3.new()
		)
	end
	return body
end

local function spawnFish(zone: Config.Zone)
	local id = zone.fish[random:NextInteger(1, #zone.fish)]
	local info = Config.FISH[id]
	local from = randomPoint(zone)
	local angle = random:NextNumber(0, math.pi * 2)
	local to = from + Vector3.new(math.cos(angle), 0, math.sin(angle)) * 25
	local facing = CFrame.lookAt(from, to)
	local body = FishService.BuildFish(WorldService.Folder, id, facing, 1)
	if zone.minDepth > 100 then
		local light = Instance.new("PointLight")
		light.Color = info.color
		light.Range = 14
		light.Parent = body
	end
	local tween = TweenService:Create(
		body,
		TweenInfo.new(
			random:NextNumber(5, 9),
			Enum.EasingStyle.Sine,
			Enum.EasingDirection.InOut,
			-1,
			true
		),
		{ CFrame = facing + (to - from) }
	)
	tween:Play()

	local prompt = Build.prompt(body, "Catch", info.name, Config.CATCH_SECONDS)
	local taken = false
	prompt.Triggered:Connect(function(player)
		if taken or not isAlive(player) or PlayerDataService.GetData(player) == nil then
			return
		end
		local list = PlayerStateService.GetCarried(player)
		if #list >= PlayerStateService.UpgradeValue(player, "Bag") then
			PlayerStateService.Notify(player, "Bag full! Return to your aquarium")
			return
		end
		taken = true
		table.insert(list, id)
		PlayerStateService.Notify(player, `Caught a {info.name}!`)
		tween:Cancel()
		body:Destroy()
		task.delay(Config.FISH_RESPAWN_SECONDS, spawnFish, zone)
	end)
end

local function spawnChest(zone: Config.Zone)
	local position = randomPoint(zone)
	local chest = Build.part(
		WorldService.Folder,
		"Chest",
		Vector3.new(4, 2.5, 3),
		CFrame.new(position),
		Color3.fromRGB(120, 75, 35),
		Enum.Material.Wood
	)
	local band = Build.part(
		chest,
		"Band",
		Vector3.new(4.2, 0.5, 3.2),
		CFrame.new(position + Vector3.new(0, 0.5, 0)),
		Color3.fromRGB(255, 205, 50),
		Enum.Material.Neon
	)
	band.CanCollide = false
	local light = Instance.new("PointLight")
	light.Color = band.Color
	light.Range = 18
	light.Parent = chest

	local prompt = Build.prompt(chest, "Open", "Treasure chest", 2)
	local opened = false
	prompt.Triggered:Connect(function(player)
		local data = PlayerDataService.GetData(player)
		if opened or data == nil or not isAlive(player) then
			return
		end
		opened = true
		data.Coins += zone.chestCoins
		PlayerStateService.Notify(player, `Found {zone.chestCoins} coins!`)
		chest:Destroy()
		task.delay(Config.CHEST_RESPAWN_SECONDS, spawnChest, zone)
	end)
end

function FishService.Start()
	for _, zone in Config.ZONES do
		for _ = 1, Config.FISH_PER_ZONE do
			spawnFish(zone)
		end
		for _ = 1, Config.CHESTS_PER_ZONE do
			spawnChest(zone)
		end
		task.wait()
	end
end

return FishService
