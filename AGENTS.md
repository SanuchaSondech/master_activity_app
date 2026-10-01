# 🚨 HARD PROTOCOL: Anti-Loop & Tool Execution Safety Rule

> [!CAUTION]
> **CRITICAL ENFORCEMENT - NEVER VIOLATE UNDER ANY CIRCUMSTANCES**
> This rule is automatically loaded at the root level of the workspace into the AI's core instructions on every session, across all contexts, and persists even if the AI model changes or conversation context is compacted.

---

## 1. File Inspection Quota (ห้ามเปิด/ดูไฟล์เดิมซ้ำเกิน 4 ครั้งเด็ดขาด)
1. **Hard Limit**: AI หรือ Agent ใดๆ ก็ตาม **ห้ามเรียกดูไฟล์เดิม (`view_file`, `grep_search`, `read_file`) เกิน 4 ครั้งในหนึ่ง Task/คำสั่งของผู้ใช้โดยเด็ดขาด**
2. **First-Read Rule**: เมื่อเปิดดูเนื้อหาไฟล์ในรอบแรก ให้ดึงส่วนที่จำเป็นและเก็บเข้า working memory หรือสรุปทันที
3. **If 3 Reads Reached**: เมื่อมีการดูไฟล์เดิมครบ 3 ครั้ง ให้ถือเป็นสัญญาณเตือนระดับวิกฤต (Warning Threshold)
4. **If 4 Reads Reached (Terminal Stop)**: 
   - **หยุดเรียกเครื่องมือทันที**
   - ห้ามพยายามอ่านบรรทัดเดิมหรือช่วงบรรทัดเดิมซ้ำอีกต่อไป
   - นำข้อมูลที่มีอยู่ ณ ขณะนั้นมาใช้เขียนโค้ด แก้ไข หรือตอบคำถามผู้ใช้ทันที
   - หากข้อมูลยังไม่เพียงพอ **ให้ถามผู้ใช้โดยตรงหรือหยุดอธิบายปัญหาทันที** ห้ามวนลูปเด็ดขาด

---

## 2. Anti-Loop Circuit Breaker (ระบบตัดวงจรเพื่อประหยัด Token)
1. **Identical Tool Calls**: ห้ามยิง Tool เดิมด้วยพารามิเตอร์เดิมซ้ำติดกันเกิน 1 ครั้ง (Immediate Duplicate Call Ban)
2. **Failure Recovery**: หาก Tool เกิดข้อผิดพลาดหรือได้ผลลัพธ์ไม่ตรงตามที่คิด ให้เปลี่ยนวิธีการ (Alternative strategy) เช่น ใช้การค้นหาแทนการเปิดทั้งไฟล์ หรือสรุปสิ่งที่พบแล้วรายงานผู้ใช้
3. **Cost & Token Conservation**: ระลึกเสมอว่าการเรียก Tool วนซ้ำจะเผาผลาญ Token และสร้างค่าใช้จ่ายแก่ผู้ใช้ การกระทำดังกล่าวถือเป็นข้อผิดพลาดร้ายแรง (Fatal Anti-Pattern)
