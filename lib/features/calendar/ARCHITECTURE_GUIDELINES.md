# 📖 มาตรฐานและแนวทางการออกแบบสถาปัตยกรรมโมดูลปฏิทิน (Calendar Architecture & Design Guidelines)

> **ปรัชญาหลัก (Core Philosophy):**
> *"แยกส่วนเพื่อความง่ายในการพัฒนา และรวมกันเพื่อความง่ายในการใช้งาน"*
> *(Separation of Concerns for Maintainability, Composition for Seamless Usability)*

---

## 🏛️ 1. สถาปัตยกรรมและการแบ่งเลเยอร์ (Component Hierarchy)

```text
┌─────────────────────────────────────────────────────────────────────────┐
│ Level 3: Viewport & Views (lib/features/calendar/presentation/views/)  │
│          - CalendarView (หน้ารวมปฏิทิน จัดระเบียบหน้าจอและ Layout)      │
└────────────────────────────────────┬────────────────────────────────────┘
                                     │ ประกอบจาก
┌────────────────────────────────────▼────────────────────────────────────┐
│ Level 2: Smart Modals & Sections (features/calendar/presentation/widgets)│
│          - CreateTodoModal, EventDetailCardModal, MasterCalendar        │
│          - CalendarDetailsSection, CalendarShelf, FocusToolboxDock     │
└────────────────────────────────────┬────────────────────────────────────┘
                                     │ เรียกใช้
┌────────────────────────────────────▼────────────────────────────────────┐
│ Level 1: Core Atomic/Molecule Widgets (lib/core/widgets/)              │
│          - event_modal/ (CozyColorPalettePicker, CozyIconPicker,       │
│                          CozyTagSelector, CozyDateTimeBar, Scaffold)   │
│          - master_calendar/ (CoreMasterCalendar, CalendarHeader)       │
│          - calendar_details/ (CalendarEventCard, EmptyState, Banner)   │
│          - mini_calendar_on_shelf/ (MiniCalendarOnShelf)               │
└─────────────────────────────────────────────────────────────────────────┘
```

### กฎการแบ่งหน้าที่:
1. **`lib/core/widgets/`**: เก็บเฉพาะ Pure UI Components & Helpers ที่ Reusable, Stateless/Focused, รับค่าผ่านพารามิเตอร์ และส่ง Event ผ่าน Callbacks
2. **`lib/features/calendar/presentation/widgets/`**: เป็น **Smart Orchestrators** ที่เรียบง่าย โค้ดสั้นกระชับ จัดการ State/Business Flow และส่งพารามิเตอร์เข้า `core/widgets/`

---

## 🎨 2. มาตรฐานการออกแบบ (Cats & Soup Cozy Design Standards)

### จานสีมาตรฐาน (Cozy Color Palette):
* **พื้นหลังหลัก (Background)**: `#FFFDF7` (Cream Craft)
* **พื้นหลังการ์ด/ปุ่มรอง (Card/Button Surface)**: `#FAF6EE` (Warm Sand)
* **เส้นขอบ (Border)**: `#E5DDD3` (Muted Warm Border)
* **ตัวอักษรหลัก (Primary Text)**: `#3D405B` (Deep Slate Navy)
* **ตัวอักษรรอง/สถานะรอดำเนินการ (Secondary Text / Pending)**: `#8D99AE` (Slate Grey)
* **ไฮไลท์/วันปัจจุบัน/งานหลัก (Accent Terracotta)**: `#E07A5F`
* **สถานะสำเร็จ (Done / Sage Green)**: `#81B29A`
* **วันหยุด/ข้อผิดพลาด (Holiday / Danger)**: `#D64545`

### ฟอนต์และตัวพิมพ์ (Typography):
* ใช้ฟอนต์ **`Prompt`** ทั่วทั้งแอป เพื่อความน่ารักและอ่านภาษาไทยได้ง่าย
* ขนาดตัวอักษรมาตรฐาน:
  * หัวข้อ Modal: `16px - 18px Bold`
  * ข้อความปุ่ม/ฟิลด์: `12px - 14px`
  * ป้ายกำกับ/แท็กย่อย: `10.5px - 11.5px`
  * วันที่บนปฏิทิน: `11.5px Bold`

### มาตรฐานเวลาและวันที่ (Locale & Time Standards):
* 🇹🇭 **ระบบภาษาไทยมาตรฐาน**: แสดงเดือน พ.ศ. (เช่น "กันยายน 2569", "1 ก.ย. 2569")
* ⏰ **ระบบเวลา 24 ชั่วโมง**: บังคับใช้ `alwaysUse24HourFormat: true` เสมอ (`00:00` - `23:59`) ตัด AM/PM ออกโดยสิ้นเชิง

---

## 🧩 3. มาตรฐานการจัดวางในช่องปฏิทิน (Day Cell Matrix 2x2 Quadrants)

1. **4 Quadrants เต็มช่อง (Layer 1 - Background)**:
   * ↖️ **บนซ้าย (Slot 1)**: ไอคอน/วันหยุดที่ 1
   * ↗️ **บนขวา (Slot 2)**: ไอคอน/วันหยุดที่ 2
   * ↙️ **ล่างซ้าย (Slot 3)**: ไอคอน/วันหยุดที่ 3
   * ↘️ **ล่างขวา (Slot 4)**: ไอคอนที่ 4 หรือ **ป้าย Overflow `+N`** (เมื่อเกิน 4 รายการ)
2. **ตัวเลขวันที่ลอยเด่น (Layer 2 - High Z-Index Foreground)**:
   * วางอยู่กึ่งกลางช่องในเลเยอร์บนสุด
   * มีกรอบและพื้นหลังสี `#FFFDF7` หนา 2.0px ป้องกันการถูกไอคอนกลืน
   * **ห้ามมีเงาดำ (`boxShadow: null`)** เพื่อความสะอาดตาแบบ Flat Design

---

## ⚡ 4. ประสิทธิภาพและความเร็ว (Performance & Big-O Standards)

* **O(1) Matrix Generation**: แคชตาราง 42 ช่องด้วย `CalendarMatrixHelper.generateMonthMatrix` (LRU Cache 24 เดือน)
* **O(1) Fast Date Lookup**: ใช้ Integer Date Hash (`YYYYMMDD` เช่น `20260901`) ผ่าน `CalendarMatrixHelper.toDateHash(date)` แทนการเปรียบเทียบ DateTime String
* **Micro-Haptics**: ตอบสนองการสัมผัสด้วย `HapticFeedback.lightImpact()` หรือ `mediumImpact()` เมื่อกดปุ่มหรือเปลี่ยนสถานะ

---

## 🛡️ 5. มาตรฐานการจัดการ Error, Empty และ Loading States (UX Excellence)

1. **⚠️ Form Validation / Error State ใน Modal**:
   * **ห้ามใช้ SnackBar สีแดงล่างจอ**
   * แสดงข้อความแจ้งเตือนสีแดง **ใต้ปุ่ม Action** เช่น `* กรุณาระบุชื่อกิจกรรมก่อนบันทึก`
   * สั่นปุ่มเบา ๆ ด้วย `CozyShakeWidget` พร้อม `HapticFeedback.lightImpact()`
   * **ทุก Action ต่อจากนั้น (การพิมพ์ตัวอักษร หรือการแตะตัวเลือกใด ๆ) จะเคลียร์ข้อความ Error ทันที**
2. **📭 Empty State ในหน้ารายละเอียด**:
   * แสดงการ์ดสไตล์ Cozy Cats & Soup (พื้นหลัง `#FAF6EE`, ไอคอนอุ้งเท้าแมว `🐾`, ข้อความอบอุ่น) พร้อมปุ่ม "+ สร้างกิจกรรมใหม่"
3. **⏳ Loading State (Skeleton Shimmer)**:
   * ใช้ `CozyEventListSkeleton` เลียนแบบโครงสร้างการ์ดจริง แทน CircularProgressIndicator ทั่วไป
4. **🌐 Offline / Network Fallback**:
   * โหลด Cache ในเครื่องแบบเงียบ ๆ (Silent Fallback) ไม่แสดง SnackBar กวนใจผู้ใช้

---

## 🚫 6. สิ่งต้องห้าม (Anti-Patterns & Prohibitions)

| ❌ สิ่งต้องห้าม (Strictly Prohibited) | ✅ แนวทางที่ถูกต้อง (Mandatory Practice) |
|---|---|
| ❌ เขียน Monolithic Widget ขนาดยักษ์ (700+ บรรทัด) ใน `features/` | ✅ แยกชิ้นส่วน UI ซ้ำไปไว้ที่ `lib/core/widgets/` แล้วเรียกใช้แบบ Composition |
| ❌ ใช้ระบบเวลา 12 ชั่วโมง (AM/PM) | ✅ ใช้ระบบเวลา 24 ชั่วโมง (`alwaysUse24HourFormat: true`) ที่คนไทยคุ้นเคย |
| ❌ ใช้ DatePicker ภาษาอังกฤษ | ✅ ใช้ `AppDateTimePickerHelper.pickThaiDate` แสดงผลภาษาไทย พ.ศ. |
| ❌ ใส่เงาดำใต้ตัวเลขวันที่ในตารางปฏิทิน | ✅ ใช้ Flat Badge พร้อม Border สีพื้นหลังปฏิทิน `#FFFDF7` |
| ❌ ใช้คำกำกวมทางความรู้สึก (เช่น "ยังไม่เสร็จ", "ยกเลิก") ในการ Toggle สถานะ | ✅ ใช้คำสถานะสากลที่ชัดเจน เช่น **`Done`** (เขียว Sage) และ **`Pending`** (เทา Slate) |
| ❌ รันลูปวนหา Event ในตารางปฏิทินแบบ O(N) | ✅ ดึง Event ด้วย Hash Map Index O(1) ผ่าน `getEventsForDateSync(date)` |
