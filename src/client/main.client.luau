--!strict
-- Client entry point

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)

local modules = script.Parent
local Hud = require(modules:WaitForChild("Hud"))
local Underwater = require(modules:WaitForChild("Underwater"))

Hud.Start()
Underwater.Start()

print(`[Client] {Config.GAME_NAME} v{Config.VERSION} ready ({Players.LocalPlayer.Name})`)
