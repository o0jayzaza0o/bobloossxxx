# TeamGame: repo ตั้งต้นของทีม (Rojo + Git)

repo นี้ล็อกเวอร์ชันเครื่องมือและไลบรารีไว้ให้ทุกคนในทีมใช้ตรงกัน
ทดสอบแล้ววันที่ 2026-12-03: StyLua ผ่าน, type check `--!strict` ไม่มี error, `rojo build` สำเร็จ

**เพิ่งเข้าทีม?** ติดตั้งตามหน้านี้ให้เสร็จ แล้วอ่าน [คู่มือทำงานร่วมกัน](CONTRIBUTING.md) ก่อนเริ่มแก้งาน

## เวอร์ชันที่ล็อกไว้

| เครื่องมือ | เวอร์ชัน | ใช้ทำอะไร |
|---|---|---|
| Rokit | 1.2.0 | ติดตั้งเครื่องมือด้านล่างทั้งหมดให้เวอร์ชันตรงกัน |
| Rojo | 7.7.1 | ซิงก์โค้ดจาก VS Code เข้า Studio |
| Wally | 0.3.2 | ลงไลบรารี |
| Selene | 0.33.0 | ตรวจหาโค้ดที่น่าจะผิด |
| StyLua | 2.6.0 | จัดรูปแบบโค้ด |
| Lune | 0.11.2 | รันสคริปต์ Luau นอก Roblox (เผื่อใช้ทีหลัง) |

| ไลบรารี | เวอร์ชัน | อยู่ที่ | ใช้ทำอะไร |
|---|---|---|---|
| ProfileStore (loleris) | 1.0.3 | `ServerScriptService.ServerPackages` | เซฟข้อมูลผู้เล่น มี session lock |
| Trove (sleitnick) | 1.8.0 | `ReplicatedStorage.Packages` | รวม connection ไว้ล้างทีเดียว กัน memory leak |
| Signal (sleitnick) | 2.0.3 | `ReplicatedStorage.Packages` | สร้าง event ของเราเอง |

---

## ติดตั้ง (ทำครั้งเดียวต่อเครื่อง)

### 1. ลงโปรแกรมพื้นฐาน
- [Git](https://git-scm.com/downloads)
- [VS Code](https://code.visualstudio.com/)
- Roblox Studio

### 2. ลง Rokit

**Windows** เปิด PowerShell แล้ววาง:
```powershell
Invoke-RestMethod https://raw.githubusercontent.com/rojo-rbx/rokit/main/scripts/install.ps1 | Invoke-Expression
```

**macOS** เปิด Terminal แล้ววาง:
```sh
curl -sSf https://raw.githubusercontent.com/rojo-rbx/rokit/main/scripts/install.sh | bash
```

ลงเสร็จแล้ว **ปิด terminal แล้วเปิดใหม่** จากนั้นพิมพ์ `rokit --version` ต้องขึ้น `rokit 1.2.0`

### 3. ลงเครื่องมือและไลบรารีของโปรเจกต์
เปิด terminal ในโฟลเดอร์ repo นี้ แล้วรันทีละบรรทัด:
```sh
rokit install          # ถ้าถามว่า trust tool ไหม ให้ตอบ y
wally install          # จะได้โฟลเดอร์ Packages/ กับ ServerPackages/
rojo plugin install    # ลง Rojo plugin เข้า Studio
```

### 4. เปิดใน VS Code
- File → Open Folder → เลือกโฟลเดอร์ repo นี้
- VS Code จะเด้งถามว่า "Install recommended extensions?" ให้กด **Install** จะได้ Rojo, Luau LSP, Selene และ StyLua

---

## ทดสอบว่าลงถูกไหม (ทำตามนี้ได้เลย)

1. **ใน Studio:** สร้าง Baseplate ใหม่ (ใช้เทสเท่านั้น ยังไม่ต้องใช้เกมจริง)
2. **ใน terminal:** `rojo serve`
3. **ใน Studio:** แท็บ Plugins → Rojo → **Connect**
4. **กด F5 (Play) แล้วดูในหน้าต่าง Output:**

ต้องเห็น 3 บรรทัดนี้:
```
[Server] เริ่มทำงานแล้ว
[PlayerData] โหลดข้อมูล <ชื่อคุณ> แล้ว  { Coins = 0, Level = 1 }
[Client] TeamGame v0.1.0 พร้อมแล้ว (<ชื่อคุณ>)
```
ถ้าเห็นครบ = **ติดตั้งสำเร็จ** ✅

5. ลองแก้ `src/shared/Config.luau` เปลี่ยน `VERSION = "0.1.0"` เป็น `"0.1.1"` → Ctrl+S → กด Stop แล้วกด Play ใหม่ ข้อความใน Output ต้องเปลี่ยนตาม

> ตอนเทสใน Studio ระบบเซฟข้อมูลจะใช้ **Mock** (ไม่เซฟจริง) ไว้ก่อน เพื่อกันข้อมูลทดสอบไปปนกับข้อมูลจริง
> ตั้งค่าได้ที่ `USE_MOCK_IN_STUDIO` ใน `src/server/Services/PlayerDataService.luau`

---

## โครงสร้างโฟลเดอร์

```
src/
  server/          → ServerScriptService.Server        (โค้ดฝั่ง server)
    main.server.luau
    Services/
      PlayerDataService.luau
  client/          → StarterPlayerScripts.Client       (โค้ดฝั่ง client)
    main.client.luau
  shared/          → ReplicatedStorage.Shared          (ใช้ร่วมกัน; client มองเห็นได้)
    Config.luau
```

**กฎตั้งชื่อไฟล์:**
| ชื่อไฟล์ | กลายเป็น |
|---|---|
| `ชื่อ.server.luau` | Script |
| `ชื่อ.client.luau` | LocalScript |
| `ชื่อ.luau` | ModuleScript |

Rojo จะซิงก์โค้ด **เข้าโฟลเดอร์ย่อยชื่อ `Server`, `Client`, `Shared`, `Packages`, `ServerPackages` เท่านั้น**
ของอื่นที่อยู่ใน service เดียวกันจะไม่ถูกแตะ ทำให้ย้ายเกมเดิมเข้ามาได้อย่างปลอดภัย

---

## คำสั่งที่ใช้บ่อย

| คำสั่ง | ใช้ตอนไหน |
|---|---|
| `rojo serve` | เริ่มงานทุกวัน |
| `wally install` | หลัง pull แล้วมีคนเพิ่มไลบรารีใหม่ |
| `rokit install` | หลัง pull แล้วมีคนเปลี่ยนเวอร์ชันเครื่องมือ |
| `stylua src` | จัดรูปแบบโค้ด (ถ้าเปิด format on save ไว้แล้วไม่ต้องรันเอง) |
| `selene src` | ตรวจโค้ดก่อนเปิด PR |

## กฎของทีม
1. **ห้ามแก้สคริปต์ที่ซิงก์อยู่ใน Studio โดยตรง** แก้ใน VS Code เท่านั้น (Rojo จะเขียนทับของที่แก้ใน Studio)
2. ทำงานใหม่ทุกครั้งให้แตก branch ก่อน เช่น `git checkout -b feature/shop`
3. ห้าม push เข้า `main` ตรง ๆ ทุกอย่างต้องผ่าน Pull Request และต้องให้เพื่อน 1 คนกด Approve
4. ถ้า CI ขึ้นกากบาทแดง ห้าม merge
5. จะเปลี่ยนเวอร์ชันเครื่องมือหรือไลบรารี ให้แก้ `rokit.toml` / `wally.toml` ผ่าน PR และ commit `wally.lock` ไปด้วยเสมอ

## แก้ปัญหาที่พบบ่อย
- **พิมพ์ `rokit` แล้วขึ้น not found:** ให้ปิด terminal (หรือ VS Code) แล้วเปิดใหม่
- **รัน `selene` ครั้งแรกแล้วช้า หรือ error เรื่อง API dump:** ครั้งแรก Selene ต้องโหลดข้อมูล API ของ Roblox ต้องต่ออินเทอร์เน็ต
- **Rojo Connect ไม่ติด:** เช็กว่า `rojo serve` ยังรันอยู่ และเวอร์ชันของ plugin ตรงกับ CLI (ให้รัน `rojo plugin install` ซ้ำ)
- **Output ขึ้นว่า `Packages is not a valid member`:** ยังไม่ได้รัน `wally install`
