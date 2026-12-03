--!strict
-- ค่าคงที่ที่ใช้ร่วมกันทั้ง server และ client
-- (อยู่ใน ReplicatedStorage → client มองเห็นได้ ห้ามใส่ความลับตรงนี้)

local Config = {
	GAME_NAME = "TeamGame",
	VERSION = "0.1.0",
}

return table.freeze(Config)
