--!strict
-- Player aquariums: deposit fish, display them, pay income every second

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local Build = require(script.Parent.Build)
local FishService = require(script.Parent.FishService)
local PlayerDataService = require(script.Parent.PlayerDataService)
local PlayerStateService = require(script.Parent.PlayerStateService)
local WorldService = require(script.Parent.WorldService)

local PLOT_COUNT = 8
local DOCK_TOP = Config.SURFACE_Y + 1

type Plot = {
	owner: Player?,
	center: Vector3,
	contents: Folder,
	label: TextLabel,
	shown: boolean,
}

local plots: { Plot } = {}

local AquariumService = {}

local function redraw(plot: Plot)
	plot.contents:ClearAllChildren()
	local owner = plot.owner
	if owner == nil then
		return
	end
	local data = PlayerDataService.GetData(owner)
	if data == nil then
		return
	end
	for index, id in data.Aquarium do
		if Config.FISH[id] then
			local i = index - 1
			local offset = Vector3.new(
				(i % 5) * 3.4 - 6.8,
				2.2 + math.floor(i / 10) * 2.4,
				(math.floor(i / 5) % 2) * 3 - 1.5
			)
			local turn = CFrame.Angles(0, math.rad(if i % 2 == 0 then 90 else -90), 0)
			FishService.BuildFish(plot.contents, id, CFrame.new(plot.center + offset) * turn, 0.45)
		end
	end
	plot.shown = true
end

local function deposit(player: Player, plot: Plot)
	local data = PlayerDataService.GetData(player)
	if data == nil then
		return
	end
	if plot.owner ~= player then
		PlayerStateService.Notify(player, "This is not your aquarium")
		return
	end
	local list = PlayerStateService.GetCarried(player)
	if #list == 0 then
		PlayerStateService.Notify(player, "Your bag has no fish")
		return
	end
	local count = #list
	for _, id in list do
		table.insert(data.Aquarium, id)
	end
	table.clear(list)
	-- Tank full: keep the best earners, sell the rest
	table.sort(data.Aquarium, function(a, b)
		return Config.FISH[a].income > Config.FISH[b].income
	end)
	local sold = 0
	while #data.Aquarium > Config.AQUARIUM_CAPACITY do
		local id = table.remove(data.Aquarium) :: string
		sold += Config.FISH[id].value
	end
	data.Coins += sold
	PlayerStateService.Notify(
		player,
		if sold > 0
			then `Deposited {count} fish. Tank full, sold extras for {sold}`
			else `Deposited {count} fish`
	)
	redraw(plot)
end

local function buildPlot(index: number)
	local x = (index - (PLOT_COUNT + 1) / 2) * 28
	local center = Vector3.new(x, DOCK_TOP, -180)
	local folder = Instance.new("Folder")
	folder.Name = `Aquarium{index}`
	folder.Parent = WorldService.Folder
	local frame = Color3.fromRGB(40, 50, 70)
	Build.part(
		folder,
		"Base",
		Vector3.new(19, 1, 8),
		CFrame.new(center + Vector3.new(0, 0.5, 0)),
		frame
	)
	local glass = Build.part(
		folder,
		"Glass",
		Vector3.new(18, 8, 7),
		CFrame.new(center + Vector3.new(0, 5, 0)),
		Color3.fromRGB(120, 210, 255),
		Enum.Material.Glass
	)
	glass.Transparency = 0.75
	local contents = Instance.new("Folder")
	contents.Name = "Fish"
	contents.Parent = folder
	local pad = Build.part(
		folder,
		"DepositPad",
		Vector3.new(6, 0.4, 5),
		CFrame.new(center + Vector3.new(0, 0.2, 8)),
		Color3.fromRGB(80, 230, 140),
		Enum.Material.Neon
	)
	local plot: Plot = {
		owner = nil,
		center = center,
		contents = contents,
		label = Build.label(pad, "Empty aquarium", 11),
		shown = false,
	}
	table.insert(plots, plot)
	Build.prompt(pad, "Deposit fish", "Aquarium", 0.3).Triggered:Connect(function(player)
		deposit(player, plot)
	end)
end

local function assign(player: Player)
	for _, plot in plots do
		if plot.owner == nil then
			plot.owner = player
			plot.shown = false
			plot.label.Text = `{player.DisplayName}'s aquarium`
			return
		end
	end
	PlayerStateService.Notify(player, "All aquarium plots are taken")
end

local function release(player: Player)
	for _, plot in plots do
		if plot.owner == player then
			plot.owner = nil
			plot.label.Text = "Empty aquarium"
			plot.contents:ClearAllChildren()
		end
	end
end

local function payIncome()
	for _, plot in plots do
		local owner = plot.owner
		if owner == nil then
			continue
		end
		local data = PlayerDataService.GetData(owner)
		if data == nil then
			continue
		end
		if not plot.shown then
			redraw(plot)
		end
		for _, id in data.Aquarium do
			local info = Config.FISH[id]
			if info then
				data.Coins += info.income
			end
		end
	end
end

function AquariumService.Start()
	for index = 1, PLOT_COUNT do
		buildPlot(index)
	end
	Players.PlayerAdded:Connect(assign)
	Players.PlayerRemoving:Connect(release)
	for _, player in Players:GetPlayers() do
		assign(player)
	end
	task.spawn(function()
		while true do
			task.wait(1)
			payIncome()
		end
	end)
end

return AquariumService
