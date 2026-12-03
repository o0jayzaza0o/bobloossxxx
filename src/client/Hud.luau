--!strict
-- HUD: oxygen, depth, coins, bag and notifications

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Config = require(ReplicatedStorage.Shared.Config)
local Remotes = require(ReplicatedStorage.Shared.Remotes)

local player = Players.LocalPlayer

local Hud = {}

local function text(parent: Instance, position: UDim2, size: UDim2): TextLabel
	local label = Instance.new("TextLabel")
	label.Position = position
	label.Size = size
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.GothamBold
	label.TextSize = 18
	label.TextColor3 = Color3.new(1, 1, 1)
	label.TextStrokeTransparency = 0.3
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.Text = ""
	label.Parent = parent
	return label
end

local function number(name: string): number
	local value = player:GetAttribute(name)
	return if type(value) == "number" then value else 0
end

local function upgradeLine(kind: Config.UpgradeKind): string
	local upgrade = Config.UPGRADES[kind]
	local level = math.max(1, number(`{kind}Level`))
	local price = upgrade.prices[level]
	local nextText = if price then `next {price}` else "MAX"
	return `{upgrade.label} Lv.{level} ({nextText})`
end

function Hud.Start()
	local gui = Instance.new("ScreenGui")
	gui.Name = "DiveHud"
	gui.ResetOnSpawn = false
	gui.Parent = player:WaitForChild("PlayerGui")

	local panel = Instance.new("Frame")
	panel.Position = UDim2.new(0, 12, 0.3, 0)
	panel.Size = UDim2.fromOffset(300, 170)
	panel.BackgroundColor3 = Color3.fromRGB(10, 30, 50)
	panel.BackgroundTransparency = 0.35
	panel.Parent = gui
	Instance.new("UICorner").Parent = panel

	local function row(index: number): TextLabel
		return text(panel, UDim2.fromOffset(10, 8 + index * 26), UDim2.new(1, -20, 0, 24))
	end
	local coins, bag, tank = row(0), row(1), row(2)
	local shop1, shop2, shop3 = row(3), row(4), row(5)
	for _, label in { shop1, shop2, shop3 } do
		label.TextSize = 14
	end

	local barBack = Instance.new("Frame")
	barBack.AnchorPoint = Vector2.new(0.5, 1)
	barBack.Position = UDim2.new(0.5, 0, 1, -110)
	barBack.Size = UDim2.fromOffset(320, 26)
	barBack.BackgroundColor3 = Color3.fromRGB(15, 25, 40)
	barBack.Parent = gui
	local fill = Instance.new("Frame")
	fill.BorderSizePixel = 0
	fill.Parent = barBack
	local oxygenText = text(barBack, UDim2.fromScale(0, 0), UDim2.fromScale(1, 1))
	oxygenText.TextXAlignment = Enum.TextXAlignment.Center
	oxygenText.ZIndex = 2

	local depthText = text(gui, UDim2.new(0.5, -160, 1, -166), UDim2.fromOffset(320, 24))
	depthText.TextXAlignment = Enum.TextXAlignment.Center

	local notice = text(gui, UDim2.new(0.5, -250, 0.18, 0), UDim2.fromOffset(500, 40))
	notice.TextXAlignment = Enum.TextXAlignment.Center
	notice.TextSize = 24
	local noticeId = 0
	Remotes.Notify().OnClientEvent:Connect(function(message: string)
		noticeId += 1
		local id = noticeId
		notice.Text = message
		task.delay(2.5, function()
			if id == noticeId then
				notice.Text = ""
			end
		end)
	end)

	RunService.RenderStepped:Connect(function()
		coins.Text = `Coins: {math.floor(number("Coins"))}  (+{number("Income")}/s)`
		bag.Text = `Bag: {number("Carried")}/{number("BagSize")}`
		tank.Text = `Aquarium: {number("AquariumCount")}/{Config.AQUARIUM_CAPACITY}`
		shop1.Text = upgradeLine("Oxygen")
		shop2.Text = upgradeLine("Suit")
		shop3.Text = upgradeLine("Bag")

		local maxOxygen = math.max(1, number("MaxOxygen"))
		local ratio = math.clamp(number("Oxygen") / maxOxygen, 0, 1)
		fill.Size = UDim2.fromScale(ratio, 1)
		fill.BackgroundColor3 = if ratio > 0.25
			then Color3.fromRGB(40, 170, 240)
			else Color3.fromRGB(230, 70, 70)
		oxygenText.Text = `O₂ {math.ceil(number("Oxygen"))}s`

		local depth, limit = math.floor(number("Depth")), number("MaxDepth")
		local danger = number("Depth") > limit
		depthText.Text = if danger
			then `⚠ Pressure exceeds suit limit! {depth}/{limit} m`
			else `Depth {depth}/{limit} m  (hold Q to dive)`
		depthText.TextColor3 = if danger then Color3.fromRGB(255, 90, 90) else Color3.new(1, 1, 1)
	end)
end

return Hud
