--!strict
-- Dive button, and underwater tint that darkens with camera depth

local ContextActionService = game:GetService("ContextActionService")
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Config = require(ReplicatedStorage.Shared.Config)

local player = Players.LocalPlayer
local diving = false

local Underwater = {}

local function dive()
	local character = player.Character
	if character == nil then
		return
	end
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if humanoid == nil or humanoid:GetState() ~= Enum.HumanoidStateType.Swimming then
		return
	end
	local root = humanoid.RootPart
	if root then
		local velocity = root.AssemblyLinearVelocity
		root.AssemblyLinearVelocity = Vector3.new(velocity.X, -Config.DIVE_SPEED, velocity.Z)
	end
end

function Underwater.Start()
	ContextActionService:BindAction("Dive", function(_, state: Enum.UserInputState)
		diving = state == Enum.UserInputState.Begin
		return Enum.ContextActionResult.Pass
	end, true, Enum.KeyCode.Q, Enum.KeyCode.ButtonL2)
	ContextActionService:SetTitle("Dive", "Dive")

	RunService.Heartbeat:Connect(function()
		if diving then
			dive()
		end
	end)

	local tint = Instance.new("ColorCorrectionEffect")
	tint.Name = "DepthTint"
	tint.Parent = Lighting
	local shallow = Color3.fromRGB(190, 235, 255)
	local deep = Color3.fromRGB(60, 85, 150)
	RunService.RenderStepped:Connect(function()
		local camera = workspace.CurrentCamera
		local depth = Config.SURFACE_Y - camera.CFrame.Position.Y
		if depth <= 0 then
			tint.TintColor = Color3.new(1, 1, 1)
			tint.Brightness = 0
		else
			local ratio = math.clamp(depth / Config.SEA_DEPTH, 0, 1)
			tint.TintColor = shallow:Lerp(deep, ratio)
			tint.Brightness = -0.15 * ratio
		end
	end)
end

return Underwater
