--!strict
-- Server entry point: calls Start() on each service in order

local Services = script.Parent.Services

local PlayerDataService = require(Services.PlayerDataService)
local PlayerStateService = require(Services.PlayerStateService)
local WorldService = require(Services.WorldService)
local DiveService = require(Services.DiveService)
local AquariumService = require(Services.AquariumService)
local ShopService = require(Services.ShopService)
local FishService = require(Services.FishService)

PlayerDataService.Start()
PlayerStateService.Start()
WorldService.Start()
DiveService.Start()
AquariumService.Start()
ShopService.Start()
FishService.Start()

print("[Server] started")
