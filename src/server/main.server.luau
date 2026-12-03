--!strict
-- จุดเริ่มต้นของฝั่ง server: เรียก Start() ของแต่ละ service ตามลำดับ

local Services = script.Parent.Services

local PlayerDataService = require(Services.PlayerDataService)

PlayerDataService.Start()

print("[Server] เริ่มทำงานแล้ว")
