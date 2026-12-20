# กินไรดี (Kin Rai Dee): แอปสั่งอาหารและจองโต๊ะ

แอปสั่งอาหารและจองโต๊ะสำหรับลูกค้าและร้านอาหาร รวมการสั่งอาหารและการจองโต๊ะไว้ในแอปเดียว แทนการถามทางแชทที่ตอบช้าและข้อมูลกระจัดกระจาย

![Kin Rai Dee](docs/screenshots/customer.png)

## ฟีเจอร์

**ฝั่งลูกค้า**
- สมัครสมาชิก เข้าสู่ระบบ และรีเซ็ตรหัสผ่าน
- ดูเมนู แยกหมวดหมู่ และดูรายละเอียดอาหาร
- ตะกร้า สั่งอาหาร และชำระเงิน
- ติดตามสถานะออเดอร์แบบเรียลไทม์ และดูประวัติการสั่งซื้อ
- ดูผังโต๊ะ จองโต๊ะ และดูรายการจองของตัวเอง
- รับการแจ้งเตือนเมื่อสถานะเปลี่ยน

**ฝั่งร้านค้า**
- จัดการเมนู (เพิ่ม แก้ไข ลบ พร้อมอัปโหลดรูปภาพ)
- รับและอัปเดตสถานะออเดอร์
- จัดการโต๊ะและการจอง
- ดูรายงานยอดขายและเมนูขายดี

## เทคโนโลยี

| ส่วน | เครื่องมือ |
| --- | --- |
| Framework | Flutter (Dart) |
| Backend | Firebase Authentication, Cloud Firestore |
| จัดการสถานะ | Provider |
| อัปโหลดรูปภาพ | Cloudinary |
| ออกแบบ UI | Figma |

## บทบาทของฉัน

UX/UI Designer + Flutter Developer (ทีม 2 คน): ออกแบบ UI ด้วย Figma และพัฒนาระบบฝั่งร้านค้า ทั้งการจัดการเมนู การรับและอัปเดตสถานะออเดอร์

## โครงสร้างโปรเจกต์

```
lib/
  main.dart                      -> จุดเริ่มต้นแอป
  firebase_options.dart          -> การตั้งค่า Firebase
  models/                        -> โครงสร้างข้อมูล
    user_model.dart, menu_item_model.dart, cart_item_model.dart,
    order_model.dart, table_model.dart, reservation_model.dart
  providers/                     -> จัดการสถานะด้วย Provider
    auth_provider.dart, cart_provider.dart, reservation_provider.dart
  services/                      -> ติดต่อ Firebase และบริการภายนอก
    authentication_service.dart, menu_service.dart, order_service.dart,
    reservation_service.dart, notification_service.dart, cloudinary_service.dart
  pages/
    customer/                    -> หน้าจอฝั่งลูกค้า (เมนู ตะกร้า ชำระเงิน ติดตามออเดอร์ ประวัติ โปรไฟล์)
    reservation/                 -> ผังโต๊ะและการจอง
    seller/                      -> หน้าจอฝั่งร้านค้า (ออเดอร์ เมนู โต๊ะ การจอง รายงานยอดขาย)
  widgets/                       -> คอมโพเนนต์ที่ใช้ซ้ำ (เมนูการ์ด, สถานะออเดอร์, แจ้งเตือน, responsive layout)
  assests/                       -> ฟอนต์ รูปภาพ และวิดีโอ
```

## วิธีรัน

1. ติดตั้ง Flutter SDK (https://flutter.dev)
2. ติดตั้งแพ็กเกจและรันแอป:

   ```bash
   flutter pub get
   flutter run
   ```

3. หากต้องการใช้ Firebase ของตัวเอง ให้สร้างโปรเจกต์ใน Firebase Console แล้วรัน:

   ```bash
   flutterfire configure
   ```

4. หากต้องการอัปโหลดรูปเมนู ให้ตั้งค่า `_cloudName` และ `_uploadPreset` ใน `lib/services/cloudinary_service.dart` เป็นของตัวเอง

