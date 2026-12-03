--!strict
-- จุดเริ่มต้นของฝั่ง client

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Trove = require(ReplicatedStorage.Packages.Trove)
local Config = require(ReplicatedStorage.Shared.Config)

local player = Players.LocalPlayer

print(`[Client] {Config.GAME_NAME} v{Config.VERSION} พร้อมแล้ว ({player.Name})`)

-- ตัวอย่างการใช้ Trove: รวม connection ไว้ที่เดียว แล้วล้างทีเดียวตอนตัวละครตาย
-- กัน connection ค้างสะสมทุกครั้งที่เกิดใหม่ (memory leak)
local function onCharacterAdded(character: Model)
	local humanoid = character:WaitForChild("Humanoid") :: Humanoid
	local trove = Trove.new()

	trove:Connect(humanoid.HealthChanged, function(health: number)
		print(`[Client] HP: {math.floor(health)}`)
	end)

	trove:Connect(humanoid.Died, function()
		trove:Destroy()
	end)
end

if player.Character then
	task.spawn(onCharacterAdded, player.Character)
end
player.CharacterAdded:Connect(onCharacterAdded)
