--!strict
-- เซฟข้อมูลผู้เล่นด้วย ProfileStore (มี session lock กันข้อมูลหายหรือ item ซ้ำ)
-- เอกสาร: https://madstudioroblox.github.io/ProfileStore/api

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ServerScriptService = game:GetService("ServerScriptService")

local ProfileStore = require(ServerScriptService.ServerPackages.ProfileStore)

-- true = ตอนเทสใน Studio จะใช้ Mock (ข้อมูลไม่ถูกเซฟจริง)
-- ถ้าอยากเทสการเซฟจริงใน dev game ให้เปลี่ยนเป็น false
-- (และต้องเปิด Game Settings → Security → Enable Studio Access to API Services)
local USE_MOCK_IN_STUDIO = true

-- ข้อมูลตั้งต้นของผู้เล่นใหม่
-- เพิ่มช่องใหม่ได้เลย Reconcile() จะเติมให้ผู้เล่นเก่าอัตโนมัติ
local PROFILE_TEMPLATE = {
	Coins = 0,
	Level = 1,
}

export type PlayerData = typeof(PROFILE_TEMPLATE)

local baseStore = ProfileStore.New("PlayerData_v1", PROFILE_TEMPLATE)
local PlayerStore = if USE_MOCK_IN_STUDIO and RunService:IsStudio()
	then baseStore.Mock
	else baseStore

local profiles: { [Player]: any } = {}

local PlayerDataService = {}

local function onPlayerAdded(player: Player)
	local profile = PlayerStore:StartSessionAsync(`{player.UserId}`, {
		-- หยุดรอถ้าผู้เล่นออกไปก่อนโหลดเสร็จ
		Cancel = function()
			return player.Parent ~= Players
		end,
	})

	if profile == nil then
		player:Kick(
			"โหลดข้อมูลไม่สำเร็จ กรุณาเข้าเกมใหม่อีกครั้ง"
		)
		return
	end

	profile:AddUserId(player.UserId) -- ใช้กับคำขอลบข้อมูลตาม GDPR
	profile:Reconcile() -- เติมช่องที่เพิ่มใหม่ใน PROFILE_TEMPLATE

	-- ถ้า session หลุด (เช่น ผู้เล่นเข้าเซิร์ฟเวอร์อื่น) ต้องเตะออก กันข้อมูลซ้ำ
	profile.OnSessionEnd:Connect(function()
		profiles[player] = nil
		player:Kick(
			"ข้อมูลของคุณถูกเปิดจากที่อื่น กรุณาเข้าเกมใหม่อีกครั้ง"
		)
	end)

	if player.Parent == Players then
		profiles[player] = profile
		print(
			`[PlayerData] โหลดข้อมูล {player.Name} แล้ว`,
			profile.Data
		)
	else
		-- ผู้เล่นออกไประหว่างโหลด
		profile:EndSession()
	end
end

local function onPlayerRemoving(player: Player)
	local profile = profiles[player]
	if profile ~= nil then
		profile:EndSession()
	end
end

-- อ่านข้อมูลผู้เล่น (คืนค่า nil ถ้ายังโหลดไม่เสร็จ)
-- ใช้ได้เฉพาะฝั่ง server เท่านั้น ห้ามเชื่อค่าที่ client ส่งมา
function PlayerDataService.GetData(player: Player): PlayerData?
	local profile = profiles[player]
	return if profile ~= nil then profile.Data else nil
end

function PlayerDataService.Start()
	-- รองรับผู้เล่นที่เข้ามาก่อนสคริปต์นี้เริ่มทำงาน
	for _, player in Players:GetPlayers() do
		task.spawn(onPlayerAdded, player)
	end
	Players.PlayerAdded:Connect(onPlayerAdded)
	Players.PlayerRemoving:Connect(onPlayerRemoving)
end

return PlayerDataService
