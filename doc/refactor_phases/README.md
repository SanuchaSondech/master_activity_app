# 🚀 MasterActivityApp — Refactoring Action Guide (4 Phases)

โฟลเดอร์นี้รวบรวม **คู่มือการลงมือทำ Refactoring แบบละเอียดทีละสเต็ป (Step-by-Step Action Guide)** แบ่งออกเป็น 4 Phase ชัดเจน เพื่อให้ Developer Agent (โมเดล 3.8 Low / Flash) สามารถเปิดอ่านและปฏิบัติตามลำดับได้อย่างปลอดภัย แม่นยำ และไม่มี Regression

---

## 📑 สารบัญ Phase และลิงก์คู่มือฉบับเต็ม

| Phase | เอกสารคู่มือ | เป้าหมายหลัก | ผลลัพธ์ที่ได้ |
|---|---|---|---|
| **Phase 1** | [phase_1_architecture_foundation.md](file:///c:/MyGame/MasterActivityApp/doc/refactor_phases/phase_1_architecture_foundation.md) | **Architecture Foundation & Clean Repositories** | แก้ Dependency ผิดทิศทาง, แยก `CalendarRepository` เป็น 3 repositories, แยก Interface ของ Auth, แก้บั๊ก Holiday serialization |
| **Phase 2** | [phase_2_god_class_deconstruction.md](file:///c:/MyGame/MasterActivityApp/doc/refactor_phases/phase_2_god_class_deconstruction.md) | **God Class Deconstruction** | สลาย 4 ไฟล์ยักษ์ (>500 บรรทัด) เป็น Focused Composable Widgets (UI Matrix, Event Details, Castle Auth) |
| **Phase 3** | [phase_3_state_and_database_hardening.md](file:///c:/MyGame/MasterActivityApp/doc/refactor_phases/phase_3_state_and_database_hardening.md) | **State Management & Database Hardening** | จัดระเบียบ Riverpod แยกตาม Concern, ปลด Singleton `HolidayService`, เพิ่ม Database Migration `onUpgrade`, ป้องกัน Silent Error |
| **Phase 4** | [phase_4_dynamic_theme_system.md](file:///c:/MyGame/MasterActivityApp/doc/refactor_phases/phase_4_dynamic_theme_system.md) | **Dynamic Theme System & Multi-Theme Engine** | พลิกโฉม Theme สู่ Reactive `AppThemeColors`, รองรับ Light/Dark, โหลด Theme จาก JSON, ล้าง Hardcoded Colors ทั้งแอป |

---

## 🛡️ กฎเหล็กที่ Agent ทุกตัวต้องปฏิบัติตามอย่างเคร่งครัด
1. **ทำทีละ Task ตามลำดับ**: ห้ามข้ามขั้นตอน หรือทำหลาย Task พร้อมกันจนเทสต์ไม่ผ่าน
2. **Quality Gate ตรวจสอบเสมอ**:
   - `flutter analyze` : ต้องได้ **0 issues**
   - `flutter test` : ต้องผ่าน **100% ทุกเทสต์**
3. **รักษา UI/UX เดิม**: พฤติกรรมเดิม, Micro-interactions (Bounce, Squish, Haptic), Animation Curves ห้ามเพี้ยน
4. **Commit งานสม่ำเสมอ**: เมื่อจบแต่ละ Phase ให้ทำ Conventional Commit ตามที่ระบุไว้ในเอกสารของ Phase นั้นๆ
