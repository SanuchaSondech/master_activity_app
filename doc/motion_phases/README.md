# 🎬 Master Activity — Motion Design Implementation Plan (Phases Index)

> **คู่มือและแผนการดำเนินงานพัฒนาระบบ Motion Design System (v2.0 Production Ready)**  
> แผนงานนี้แบ่งออกเป็น 6 เฟสย่อยอย่างชัดเจนตามสถาปัตยกรรม Clean Architecture และมาตรฐานวิศวกรรมซอฟต์แวร์ของโปรเจกต์

---

## 🤖 คำแนะนำสำหรับ AI Developer Agent (MANDATORY INSTRUCTIONS)

เมื่อเริ่มทำงานในแต่ละเฟส **AI Agent จะต้องอ่านไฟล์ต่อไปนี้เป็นอันดับแรกก่อนลงมือเขียนโค้ดเสมอ**:
1. 📘 **[doc/agent/04-dev.md](file:///c:/MyGame/MasterActivityApp/doc/agent/04-dev.md)** — กฎเหล็กเชิงเทคนิค, Clean Architecture, ข้อตกลงการทดสอบ และมาตรฐานการเขียนโค้ดของ Developer
2. 🎬 **[doc/MOTION_DESIGN_SYSTEM.md](file:///c:/MyGame/MasterActivityApp/doc/MOTION_DESIGN_SYSTEM.md)** — คลังสเปกหลัก, ฟิสิกส์การเคลื่อนไหว, โทเค็นสี และโค้ดแม่แบบตั้งต้น
3. 🌐 **[doc/ai_space_shared.md](file:///c:/MyGame/MasterActivityApp/doc/ai_space_shared.md)** — Shared Memory กลางสำหรับอัปเดตสถานะสถาปัตยกรรมและ Providers
4. 📄 **ไฟล์สเปกของเฟสที่กำลังทำ** ในโฟลเดอร์นี้ (`phase_X_*.md`)

---

## 🗺️ แผนผังภาพรวมทั้ง 6 เฟส (Execution Roadmap)

```mermaid
flowchart LR
    P1["Phase 1: Core Motion Foundation<br>(Mixin, Route, DelightButton)"] --> P2["Phase 2: Origin-Aware Modals<br>(Morphing All Modals)"]
    P2 --> P3["Phase 3: Focus Canvas Physics<br>(Z-Index Fix & Lift/Drop)"]
    P3 --> P4["Phase 4: Animated Trash Bin<br>(Lid Physics & Dust Burst)"]
    P4 --> P5["Phase 5: Ambient Loops<br>(Cat, Ivy, AppBar & Ticker Pausing)"]
    P5 --> P6["Phase 6: Auth & Gateway<br>(Jelly Tabs, Castle Gate, Mail Fly)"]
```

---

## 📑 รายละเอียดแต่ละเฟส

| เฟส | เอกสารกำกับงาน | ขอบเขตงานหลัก | ไฟล์เป้าหมายที่เกี่ยวข้อง |
| :--- | :--- | :--- | :--- |
| **Phase 1** | [phase_1_core_motion_foundation.md](file:///c:/MyGame/MasterActivityApp/doc/motion_phases/phase_1_core_motion_foundation.md) | สร้าง Core Components กลาง: `AutoPauseAnimationMixin`, `CozyMorphModalRoute`, `CozyDelightButton` พร้อม `_SparkleBurstPainter` | `lib/core/widgets/motion/` |
| **Phase 2** | [phase_2_origin_aware_modals.md](file:///c:/MyGame/MasterActivityApp/doc/motion_phases/phase_2_origin_aware_modals.md) | เชื่อมต่อ Origin-Aware Morphing เข้ากับโมดอลจริงทั้ง 4 ตัว จับพิกัด `sourceRect` พุ่งบานและหดกลับ | `event_detail_card_modal.dart`, `create_todo_modal.dart`, `diary_postit_modal.dart`, `edit_calendar_modal.dart` |
| **Phase 3** | [phase_3_focus_canvas_physics_and_zindex.md](file:///c:/MyGame/MasterActivityApp/doc/motion_phases/phase_3_focus_canvas_physics_and_zindex.md) | แก้ไข Z-Index ห้าม `_bringToFront` ตอนแตะพิมพ์, ใส่ฟิสิกส์ยกชิ้นส่วนลอย (Lift to Drag), ปักหมุด Ripple | `calendar_diary_focus_view.dart`, `focus_canvas_element_item.dart`, `focus_toolbox_palette.dart` |
| **Phase 4** | [phase_4_animated_trash_bin_and_drop_tray.md](file:///c:/MyGame/MasterActivityApp/doc/motion_phases/phase_4_animated_trash_bin_and_drop_tray.md) | ถังขยะลบชิ้นส่วนมีชีวิต: ฝาเปิดอ้า 28° เมื่อลากเข้าใกล้, ฝากระแทกปิดพร้อมควันระเบิด Dust Puff เมื่อปล่อยทิ้ง | `focus_toolbox_drop_tray.dart` |
| **Phase 5** | [phase_5_ambient_loops_and_energy_saving.md](file:///c:/MyGame/MasterActivityApp/doc/motion_phases/phase_5_ambient_loops_and_energy_saving.md) | แอนิเมชันบรรยากาศ: แมวหายใจ/กระดิกหู, เถาไอวี่ไหวตามลม, ระบบหยุด Ticker ประหยัดแบตเตอรี่อัตโนมัติ | `rustic_log_appbar.dart`, `castle_roof_painter.dart` |
| **Phase 6** | [phase_6_auth_and_gateway_transitions.md](file:///c:/MyGame/MasterActivityApp/doc/motion_phases/phase_6_auth_and_gateway_transitions.md) | แอนิเมชันหน้า Login/Reset: สลับแท็บสไตล์เยลลี่, ประตูปราสาทเปิดซูมก้าวข้ามสู่ห้องปฏิทิน, ซองจดหมายบิน | `login_view.dart`, `reset_password_view.dart`, `routes.dart` |

---

## 🛡️ กฎเหล็กการตรวจสอบคุณภาพ (Quality Gates)
1. **Zero Hardcoded Colors**: ทุกสีต้องอ้างอิงผ่าน `context.colors` (`AppThemeColors`) เท่านั้น ห้าม Hardcode สีเด็ดขาด
2. **Zero Emojis in Code**: ใช้องค์ประกอบ Vector Path, IconData หรือ SvgPicture เท่านั้น
3. **No Frame Drops (60/120 FPS)**: แอนิเมชันทุกตัวต้องเรนเดอร์ผ่าน GPU ด้วย `Transform`, `Opacity` หรือ `CustomPainter`
4. **Test Pragmatism**: รัน `flutter test` และ `flutter analyze` ตรวจสอบความสมบูรณ์หลังจบทุกเฟส
