# 🎬 Master Activity — Motion Design Implementation Plan (Phases Index)

> **คู่มือและแผนการดำเนินงานพัฒนาระบบ Motion Design System (v2.0 Production Ready)**  
> โครงสร้างแบ่งออกเป็น **3 เฟสใหญ่** โดยแต่ละเฟสมีความสมบูรณ์ในตัวเองตามหลัก **1 เฟส = 1 Git Commit**

---

## 🤖 คำแนะนำสำหรับ AI Developer Agent (MANDATORY INSTRUCTIONS)

เมื่อเริ่มทำงานในแต่ละเฟส **AI Agent จะต้องอ่านไฟล์ต่อไปนี้เป็นอันดับแรกก่อนลงมือเขียนโค้ดเสมอ**:
1. 📘 **[doc/agent/04-dev.md](file:///c:/MyGame/MasterActivityApp/doc/agent/04-dev.md)** — กฎเหล็กเชิงเทคนิค, Clean Architecture, ข้อตกลงการทดสอบ และมาตรฐานการเขียนโค้ดของ Developer
2. 🎬 **[doc/MOTION_DESIGN_SYSTEM.md](file:///c:/MyGame/MasterActivityApp/doc/MOTION_DESIGN_SYSTEM.md)** — คลังสเปกหลัก, ฟิสิกส์การเคลื่อนไหว, โทเค็นสี และโค้ดแม่แบบตั้งต้น
3. 🌐 **[doc/ai_space_shared.md](file:///c:/MyGame/MasterActivityApp/doc/ai_space_shared.md)** — Shared Memory กลางสำหรับอัปเดตสถานะสถาปัตยกรรมและ Providers
4. 📄 **ไฟล์สเปกของเฟสที่กำลังทำ** ในโฟลเดอร์นี้ (`phase_X_*.md`)

---

## 🗺️ แผนผังภาพรวม 3 เฟส (1 Phase = 1 Commit)

```mermaid
flowchart TD
    Phase1["Phase 1: Modal & Action Delight System<br>• Core Components (CozyMorphModalRoute, CozyDelightButton, Sparkle)<br>• เชื่อมต่อโมดอลจริงทั้ง 4 ตัว (Event, Todo, Postit, Calendar)<br>• 1 Commit: feat(motion): implement origin-aware modal morphing and delight button"]
    
    Phase2["Phase 2: Focus Canvas & Toolbox Tactile Motion<br>• แก้ไข Z-Index ไม่ให้โน้ตเด้งทับหมุด/สติกเกอร์<br>• ฟิสิกส์กดค้างยกชิ้นส่วนลอย (Lift 1.08x, Tilt 3.5°) + ปักหมุด Ripple<br>• ถังขยะมีชีวิต (ฝาเปิดอ้า 28° + ฝากระแทกปิดพร้อมควันระเบิด)<br>• 1 Commit: feat(motion): implement focus canvas tactile physics and animated trash bin"]
    
    Phase3["Phase 3: Atmosphere, Ambient Loops & Gate Transitions<br>• น้องแมวหายใจ/กระดิกหู + เถาไอวี่ไหวตามลมใน AppBar<br>• ระบบ Auto-Pause หยุดแอนิเมชันเมื่อพับจอ (ประหยัดแบตเตอรี่)<br>• สลับแท็บ Login สไตล์เยลลี่ + ซองจดหมายบิน + ประตูปราสาทเปิดซูมเข้าปฏิทิน<br>• 1 Commit: feat(motion): implement ambient atmosphere loops and gateway transitions"]

    Phase1 --> Phase2 --> Phase3
```

---

## 📑 รายละเอียดแต่ละเฟส

| เฟส | เอกสารกำกับงาน | ขอบเขตงานหลัก | อ้างอิงใน MOTION_DESIGN_SYSTEM.md | แนะนำ Commit Message |
| :--- | :--- | :--- | :--- | :--- |
| **Phase 1** | [phase_1_modal_and_action_delight_system.md](file:///c:/MyGame/MasterActivityApp/doc/motion_phases/phase_1_modal_and_action_delight_system.md) | โมดอลพุ่งบานจากจุดกดจริง (`CozyMorphModalRoute`), ปุ่ม Done ดูดข้อความระเบิดดาวทอง (`CozyDelightButton`), เชื่อมต่อโมดอลจริง 4 ตัว | • **หัวข้อ 2** (บรรทัด 19: Theme Tokens)<br>• **หัวข้อ 4** (บรรทัด 93: Origin Morphing)<br>• **หัวข้อ 5** (บรรทัด 187: Delight Button)<br>• **หัวข้อ 9** (บรรทัด 622: Inventory) | `feat(motion): implement origin-aware modal morphing and delight button` |
| **Phase 2** | [phase_2_focus_canvas_and_toolbox_tactile_motion.md](file:///c:/MyGame/MasterActivityApp/doc/motion_phases/phase_2_focus_canvas_and_toolbox_tactile_motion.md) | แก้ไข Z-Index แตะพิมพ์ไม่ทับหมุด, ฟิสิกส์ยกวางชิ้นส่วน (Lift & Drop), ถังขยะเปิดฝาอ้า 28° และกระแทกปิดพร้อมควันฝุ่นระเบิด | • **หัวข้อ 8** (บรรทัด 490: Drag-to-Trash & Canvas)<br>&nbsp;&nbsp;↳ **8.1** (บรรทัด 494: Trash Bin)<br>&nbsp;&nbsp;↳ **8.2** (บรรทัด 602: Z-Index Rule)<br>• **หัวข้อ 10** (บรรทัด 642: Cheat Sheet) | `feat(motion): implement focus canvas tactile physics and animated trash bin` |
| **Phase 3** | [phase_3_ambient_atmosphere_and_gateway_transitions.md](file:///c:/MyGame/MasterActivityApp/doc/motion_phases/phase_3_ambient_atmosphere_and_gateway_transitions.md) | บรรยากาศมีชีวิตใน AppBar (แมวหายใจ, เถาวัลย์ไหว), ระบบ Auto-Pause หยุดลูปประหยัดแบต, สลับแท็บเยลลี่, ซองจดหมายบิน, ประตูปราสาทเปิดสู่ห้องปฏิทิน | • **หัวข้อ 3** (บรรทัด 35: Auto-Pause)<br>• **หัวข้อ 6** (บรรทัด 421: Auth Transitions)<br>• **หัวข้อ 7** (บรรทัด 477: Main AppBar)<br>• **หัวข้อ 10** (บรรทัด 642: Cheat Sheet) | `feat(motion): implement ambient atmosphere loops and gateway transitions` |

---

## 🛡️ กฎเหล็กการตรวจสอบคุณภาพ (Quality Gates)
1. **Zero Hardcoded Colors**: ทุกสีต้องอ้างอิงผ่าน `context.colors` (`AppThemeColors`) เท่านั้น ห้าม Hardcode สีเด็ดขาด
2. **Zero Emojis in Code**: ใช้องค์ประกอบ Vector Path, IconData หรือ SvgPicture เท่านั้น
3. **No Frame Drops (60/120 FPS)**: แอนิเมชันทุกตัวต้องเรนเดอร์ผ่าน GPU ด้วย `Transform`, `Opacity` หรือ `CustomPainter`
4. **Test Pragmatism**: รัน `flutter test` และ `flutter analyze` ตรวจสอบความสมบูรณ์หลังจบทุกเฟส
