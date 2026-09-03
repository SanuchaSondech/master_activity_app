---
name: data-storage-and-memory-architecture
description: High-performance 4-tier storage architecture guidelines (RAM, Cache, Local Storage, Server) for offline-first Flutter apps. Use to ensure memory efficiency, prevent memory leaks/bloat, and enforce zero-lag UI response.
---

# 🧠 สถาปัตยกรรมการจัดเก็บข้อมูล 4 ระดับ (4-Tier Storage & Memory Architecture)

คู่มือและกฎเหล็กการจัดเก็บและบริหารข้อมูลสำหรับทีม Dev และ Data-Eng เพื่อป้องกันปัญหา Memory Leak, RAM บวม, จอดำกระตุก และข้อมูลสูญหาย

---

## 📊 ตารางเปรียบเทียบคุณสมบัติ 4 ระดับ

| ประเภท | Hardware Location | ความเร็ว (Latency) | Persistence (ความคงทน) | Use Case ที่เหมาะสม | ข้อห้ามเด็ดขาด (Anti-Patterns) |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **1. RAM (State)** | ชิป RAM ของมือถือ | **เร็วที่สุด** (~0.0001 ms) | 💥 **หายทันทีเมื่อปิดแอป** | State หน้าจอปัจจุบัน, วาด Matrix ปฏิทิน, ค่า Animation, Focus Canvas | ❌ **ห้าม** เก็บก้อนข้อมูลประวัติย้อนหลังหลายๆ ปีใน RAM |
| **2. Cache (Temporary)** | RAM หรือไฟล์ชั่วคราว | **เร็วมาก** (~0.01 ms) | ⏳ **หายเมื่อหมดอายุ/เมมเต็ม** | ข้อมูลแปลงผลยากๆ (SVG, รูปภาพ, รายชื่อวันหยุดประจำปี) | ❌ **ห้าม** ใช้ Cache เป็นที่เก็บข้อมูลจริง (ห้ามไม่มี Fallback) |
| **3. Local Storage (SQLite)** | ชิป Flash ROM ในเครื่อง | **เร็ว** (~1-5 ms) | 🔒 **อยู่ถาวร (Offline-First)** | ข้อมูลปฏิทิน, กิจกรรม, ไดอารี่, ตาราง `local_pending_changes` | ❌ **ห้าม** รัน Query หนักๆ หรือทำ Full-Table Scan บน Main Thread |
| **4. Server (Supabase)** | Cloud PostgreSQL | **ช้าสุด** (~100-800 ms) | 🌐 **อยู่ถาวรข้ามเครื่อง** | ข้อมูลแบ็กอัป, ซิงค์ข้ามอุปกรณ์, สิทธิ์บัญชีและการชำระเงิน | ❌ **ห้าม** ยิงเรียก Server ตรงๆ จาก UI โดยไม่ผ่าน Local First |

---

## 🛡️ กฎเหล็กการทำงาน (Execution Principles)

### 1. กฎการเขียน (Write Pipeline)
```text
[ผู้ใช้สั่งกระทำ] 
  ➔ 1. อัปเดต RAM Cache ทันที (เพื่อให้ UI ตอบสนอง 0ms ไม่กระตุก)
  ➔ 2. บันทึกลง Local SQLite พร้อมหยอด Log ลงตาราง `local_pending_changes`
  ➔ 3. ถ้ามีเน็ต (_networkInfo.isConnected) ➔ ค่อยทยอยส่ง Log ขึ้น Cloud
```

### 2. กฎการลบ (Delete Payload Optimization)
เมื่อสั่ง `DELETE` ข้อมูลในตาราง `local_pending_changes`:
* **ให้เก็บเฉพาะ `table_name` และ `record_id` เท่านั้น**
* **ห้ามเก็บ `payload_json` ก้อนใหญ่** เพราะ Server ต้องการแค่ไอดีในการสั่ง `.delete().eq('id', record_id)` ประหยัดเนื้อที่ในเครื่องและลดภาระ Bandwidth

### 3. นโยบายเคลียร์ Cache (Eviction Policy)
* ข้อมูลใน Cache ทุกตัวต้องมี **TTL (Time-To-Live)** หรือการจำกัดขนาด
* เมื่อได้รับสัญญาณ Memory Warning จากระบบปฏิบัติการ หรือเมื่อ Logout ต้องสามารถล้าง Cache ได้โดยแอปไม่ Crash
