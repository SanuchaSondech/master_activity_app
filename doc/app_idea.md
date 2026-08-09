# สรุปไอเดียและแนวคิดผลิตภัณฑ์ (App Concept & UX Strategy)

แอพพลิเคชั่น Flutter (Android, Web → iOS) รวมระบบจัดการเวลาส่วนตัว ไดอารี่โพสต์อิท และระบบช่วยเหลือในการทำกิจกรรมกลุ่ม (โหวตสถานที่ & หารค่าใช้จ่าย) เพื่อสร้างรายได้ระหว่างเรียนด้วยโมเดล Freemium

---

## 1. กลุ่มเป้าหมาย (Target Audience)

- นักเรียน นักศึกษา และวัยทำงาน ที่ต้องการจัดการเวลาส่วนตัวและตารางงาน
- คู่รัก ครอบครัว และเพื่อนสนิท ที่ต้องการเก็บโมเม้นต์และนัดหมายร่วมกัน
- ผู้ที่ชอบจัดทริป ไปเที่ยว หรือทำกิจกรรมร่วมกับกลุ่มเพื่อน

---

## 2. กลยุทธ์ Viral Loop & User Acquisition

### 🔁 Organic Viral Loop (ไม่มีค่าโฆษณา)
แกนกลางของการเติบโตคือ **Master Calendar** ที่ดึงคนรอบข้างมาใช้งานตามกันเองโดยธรรมชาติ:
- **คู่รัก**: ต้องการให้แฟนมาใช้ด้วยเพื่อซิงค์ตารางและเก็บโมเม้นต์ร่วมกัน
- **ครอบครัว**: ปักหมุดวันสำคัญ วันเกิด วันครอบครัวให้ทุกคนเห็นพร้อมกัน
- **กลุ่มเพื่อน**: จัดทริปผ่าน Vote Space & Expense Splitter แล้วดึงกันเข้ามาเอง

### 📲 Build in Public Strategy
ระหว่าง Dev จะถ่าย Dev Log ลงโซเชียลมีเดีย (TikTok / Instagram / YouTube Shorts) เพื่อสร้าง Awareness และ Waitlist ก่อน Launch จริง

### 🔗 Shareable Web Link (แก้ Cold Start Problem)
ผู้ใช้สร้าง Vote Room / Expense Room → แชร์ลิ้งก์ให้เพื่อน → เพื่อนเปิดผ่าน **Web ได้ทันทีโดยไม่ต้องสมัครก่อน** → เห็นคุณค่าแล้วค่อย Download App

---

## 3. ฟีเจอร์หลักและกิมมิกสร้างความต่าง (Core Features & Killer UX)

### 📅 3.1 Master Calendar — หัวใจหลักของแอพ (Core Viral Feature)
> **เหตุผลที่ต้องอยู่ใน V1.0**: Calendar คือ Viral Engine หลัก เพราะเมื่อใครใช้แล้วจะดึงคนรอบข้างมาใช้ตามเองโดยอัตโนมัติ และสร้าง Switching Cost สูงเมื่อ user เก็บโมเม้นต์ไว้แล้ว
- **Multi-Calendar Overlay View**: สร้างปฏิทินแยกหลายอัน (เช่น ปฏิทินงาน, ปฏิทินเที่ยว) แล้วสลับดูแยกกัน หรือซ้อนทับกันเพื่อเช็กเวลาว่างได้ในมุมเดียว
- **Home Screen Widget** _(V2.0 — Android ก่อน, iOS ตามมา)_: แสดงนัดหมายประจำวันบนหน้าจอหลักของโทรศัพท์

### 📝 3.2 My Index Diary & Social Post-it
- **Post-it ประจำวัน**: เขียนโน้ตบอกเล่าเรื่องราว/ระบายความรู้สึกบนปฏิทินในแต่ละวัน
- **Mood Tracker**: เลือกไอคอนบอกอารมณ์ประจำวัน (😊 😴 😡 🥳) สรุปเป็นภาพรวมทั้งเดือน
- **Friend Sticky Note — Social Hook** _(V2.0)_:
  - ส่งคำขอแปะ Post-it หรือคำอวยพรบนหน้าปฏิทินของเพื่อน
  - เมื่อเพื่อนกดยอมรับ โน้ตจะแสดงบนปฏิทิน (และเด้งขึ้น Home Screen Widget ของเพื่อน)

### 🤝 3.3 การแชร์ปฏิทินและเช็ควันว่างกลุ่ม (Friend Calendar Sharing)
- **Schedule Overlap Finder**: ระบบเปรียบเทียบตารางเพื่อนในกลุ่ม เพื่อหา "วันว่างที่ตรงกันทุกคน" โดยอัตโนมัติ

### 🗳️ 3.4 ระบบโหวตสถานที่แบบประชาธิปไตย (Democratic Vote Space)
- **Submission**: แต่ละคนเสนอไอเดียได้ N สถานที่ พร้อมใส่ **Support Evidence** (รูป/ลิ้งก์/เหตุผล)
- **Auto-Deduplication**: รวมรายการที่ซ้ำกันอัตโนมัติ + แสดงจำนวนคนเสนอซ้ำ + รวบรวม Evidence ของทุกคนไว้ด้วยกัน
- **Rank Voting (Borda Count)**: จัดลำดับสถานที่ 1 ถึง K ด้วยระบบ Drag & Drop คำนวณผลด้วย Borda Count เพื่อความยุติธรรม
- **Wheel of Fortune (กิมมิกเสริม)**: หากผลโหวตคะแนนเท่ากัน ใช้ "วงล้อสุ่มตัดสิน" เพิ่มความสนุก

### 💸 3.5 ตารางการหารเงินในทริป (Smart Expense Splitter)
- **Matrix Table**: ตาราง `คนในทริป × รายการจ่าย` แต่ละคนกดเลือกรายการที่ตนเองร่วมหาร
- **Advance Paid**: กรอกยอดเงินที่ใครจ่ายออกไปก่อน
- **Min-Cash-Flow Debt Simplification**: คำนวณหักลบกลบหนี้อัตโนมัติ เพื่อให้เกิดการโอนเงินน้อยครั้งที่สุด
- **PromptPay QR Code / Easy Copy**: ปุ่มสร้าง QR Code พร้อมเพย์ หรือก๊อปปี้เลขบัญชีสำหรับโอนได้ทันที

---

## 4. กลยุทธ์การสร้างรายได้ (Monetization Strategy — Freemium Model)

### 🆓 สายใช้งานฟรี (Free Tier)
- สร้าง/ซ้อนปฏิทินได้สูงสุด **2 อัน**
- ไดอารี่ Post-it จำกัด **200 ตัวอักษร + 1 รูปต่อวัน** + Mood Tracker
- แชร์ปฏิทินต่อเนื่องได้สูงสุด **3–7 วันต่อทริป** (จำกัดจำนวนทริปฟรีต่อเดือน)
- ใช้งานระบบ **Vote Space** และ **Expense Splitter** ได้ครบถ้วน

### 💎 สายสมาชิกรายเดือน (Monthly VIP Subscription)
- **ราคาแนะนำ**: 39–49 บาท / เดือน
- ปลดล็อกสร้างปฏิทินไม่จำกัดจำนวน
- เขียนไดอารี่ไม่จำกัดตัวอักษร + ใส่ได้หลายรูปต่อวัน
- แชร์ปฏิทินกับเพื่อนแบบต่อเนื่องตลอดไป (Continuous Sharing)
- ปลดล็อกกรอบ Post-it, สติ๊กเกอร์ตกแต่ง, และธีมปฏิทินพรีเมียม

### 🎟️ สายจ่ายตามการใช้งาน (Micro-Transactions / Trip Pass)
- **Trip Pass**: ปลดล็อกการแชร์ปฏิทินยาวพิเศษเฉพาะทริปนี้ (**15 บาท/ทริป**) สำหรับคนที่ไม่อยากสมัครรายเดือน
- **Theme & Sticker Packs**: ซื้อชุดตกแต่ง Post-it ถาวร (**9–19 บาท/ชุด**)

---

## 5. กลยุทธ์แพลตฟอร์ม (Platform Strategy)

### แผนการ Launch แบบ Phased

| Phase | แพลตฟอร์ม | เหตุผล |
|---|---|---|
| **Phase 1 (Launch)** | 🤖 Android + 🌐 Web | ค่าใช้จ่ายต่ำ (~1,400 บาทครั้งแรก), ตลาดไทย Android 70%+ |
| **Phase 2 (ถ้า Viral)** | 🍎 iOS เพิ่ม | ดูตัวเลข Downloads & Revenue ก่อน ค่าใช้จ่าย $99/ปี + ต้องมี Mac |

### เกณฑ์การตัดสินใจเพิ่ม iOS
ประเมินเมื่อครบ 3 เดือนหลัง Launch:
- Downloads Android > 500
- Active Users > 200 คน/เดือน
- มีคน request iOS > 20–30 คน
- รายได้ Subscription > 3,600 บาท/เดือน (คุ้มค่า Apple Developer ปีแรก)

### ข้อจำกัดของแต่ละแพลตฟอร์ม
- **Android**: ฟังก์ชันครบ 100%, Home Widget รองรับ
- **Web App**: สำหรับเปิดลิ้งก์ที่เพื่อนแชร์มา (ไม่มี Native Widget, ไม่มี Push Notification)
- **iOS (ในอนาคต)**: โค้ดใน `lib/` เหมือน Android 100%, เพิ่มแค่ค่า $99/ปี และ Mac สำหรับ Build

---

## 6. แผนการพัฒนา (Development Roadmap)

### V1.0 — Core MVP (เป้าหมาย: 2–3 เดือน)
> เน้น Viral Engine หลัก — สิ่งที่ทำให้คนบอกต่อ
- [ ] Authentication (Google Sign-In)
- [ ] Master Calendar (Multi-Calendar + Overlay View)
- [ ] My Index Diary (Post-it ประจำวัน + Mood Tracker)
- [ ] Shareable Web Link (เปิดดูได้โดยไม่ต้องสมัคร)

### V1.5 — Group Utility (เป้าหมาย: เดือน 4–5)
> เพิ่ม utility สำหรับกลุ่ม — ดึง user ใหม่จากกลุ่มเพื่อน
- [ ] Friend Calendar Sharing (Schedule Overlap Finder)
- [ ] Democratic Vote Space
- [ ] Smart Expense Splitter (Min-Cash-Flow + PromptPay QR)

### V2.0 — Social & Premium (เป้าหมาย: เดือน 6+)
> เพิ่ม Social Hook และ Monetization เต็มรูปแบบ
- [ ] Friend Sticky Note (ส่ง Post-it ให้เพื่อน)
- [ ] Home Screen Widget (Android ก่อน)
- [ ] Premium Themes & Sticker Packs
- [ ] Freemium Paywall & Subscription System
- [ ] iOS Support (ถ้าถึงเกณฑ์)

