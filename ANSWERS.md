# Quiz Q1 + Q2 · ส่วนปฏิบัติ · คำตอบ

ชื่อ-สกุล: ธนกฤต อินทวงค์
รหัสนักศึกษา: 67114587
ค่าของฉัน (จาก lib/config.dart): minTitle = 4 · maxPages = 600

## A1 · validation (Q1)
- โค้ด validateTitle ของฉัน (`lib/validators.dart:3-9`):

```dart
String? validateTitle(String? v) {
  final title = (v ?? '').trim();
  if (title.length < minTitle) {
    return 'ชื่อต้องยาวอย่างน้อย $minTitle ตัวอักษร';
  }
  return null;
}
```

- input ที่ถูกปฏิเสธ (ยาว 3 หลัง trim) คือ `"abc"` ข้อความ error ที่ขึ้น: ชื่อต้องยาวอย่างน้อย 4 ตัวอักษร → screenshots/s2_error.png
- input ที่ผ่านพอดีขอบ (ยาว 4 มีช่องว่างหน้า/หลัง) คือ `"  Dart  "`
- ทำไมช่องว่างหน้า/หลังไม่ทำให้ผลผิด: บรรทัด 4 ตัดช่องว่างด้วย trim() ก่อน แล้วบรรทัด 5 ค่อยนับความยาว "  Dart  " จึงนับได้ 4 ไม่ใช่ 8 และถ้าพิมพ์แต่ช่องว่างก็จะเหลือข้อความว่างยาว 0 ไม่ผ่านที่บรรทัด 5 เช่นกัน ตอนบันทึกก็ trim อีกครั้งที่ `lib/screens/add_screen.dart:27` ชื่อที่เก็บจึงไม่มีช่องว่างติดมา

## A2 · setState (Q1)
- บรรทัดที่เรียก setState หลังกด "อ่านจบแล้ว": `lib/screens/home_screen.dart:33`
- ถ้าลบ setState ออก (เหลือ book.finished = true): กลับมาหน้า Home แล้วแถวยังไม่ขีดฆ่า ไอคอนยังเป็นรูปหนังสือ และตัวนับไม่เพิ่ม เพราะค่าใน object เปลี่ยนแล้วแต่ Flutter ไม่รู้ว่าต้องเรียก build() ใหม่ จอจึงค้างของเดิม ถ้ามีอย่างอื่นทำให้ build ใหม่ เช่น เพิ่มหนังสืออีกเล่ม ค่าที่เปลี่ยนไว้ถึงจะแสดง

## A3 · รับผลลัพธ์จาก Add (Q2)
- โค้ดใน Home ที่รอผลจาก AddScreen (`lib/screens/home_screen.dart:18-25`):

```dart
  Future<void> _addBook() async {
    final book = await Navigator.push<Book>(
      context,
      MaterialPageRoute(builder: (_) => const AddScreen()),
    );
    if (!mounted || book == null) return;
    setState(() => _books.add(book));
  }
```

- ถ้ากด Back ที่หน้าเพิ่มหนังสือ ค่าที่ได้คือ null เพราะไม่ได้ส่งค่ากลับมา บรรทัดที่จัดการคือ `lib/screens/home_screen.dart:23` ซึ่ง return ออกก่อนถึง setState จึงไม่มีหนังสือเพิ่ม
- ทำไมต้องตรวจ mounted หลัง await: ระหว่างรอผล หน้า Home อาจถูกถอดออกไปแล้ว ถ้าเรียก setState กับ State ที่ dispose ไปแล้วจะเกิด error จึงต้องเช็กก่อนว่ายังอยู่บนจอ

## A4 · ข้อมูลระหว่างหน้า (Q2)
- Home ส่งอะไรให้ DetailScreen: ส่ง Book ของแถวที่แตะ ผ่าน constructor ที่ `lib/screens/home_screen.dart:30` และ DetailScreen รับไว้ที่ `lib/screens/detail_screen.dart:6-8`
- DetailScreen ส่งอะไรกลับ: ส่ง true ด้วย Navigator.pop ที่ `lib/screens/detail_screen.dart:26` ถ้ากด Back จะได้ null และ Home ไม่เปลี่ยนอะไร (`lib/screens/home_screen.dart:32`)
- list ของหนังสืออยู่ที่ไหน: `_books` ใน State ของ HomeScreen (`lib/screens/home_screen.dart:16`) เพราะ Home เป็นหน้าที่แสดงรายการและนับจำนวน ถ้าเก็บใน AddScreen พอหน้านั้นปิด State จะถูกทำลายและ list หายไปด้วย
- controller ถูก dispose ที่ไหน: `lib/screens/add_screen.dart:20-21` ใน dispose() ของ AddScreen

## การใช้ AI และแหล่งข้อมูล (ต้องกรอก ไม่หักคะแนนที่ใช้)
- ใช้อะไร และใช้ทำส่วนไหน:
  - Claude Code: เขียนโค้ด P1–P6 และ widget test แก้โค้ดและเลขบรรทัดใน ANSWERS.md และแคปภาพ s1–s4 จากแอปที่รันจริงด้วยสคริปต์ Playwright
  - Claude (แชต): ร่างคำตอบ A1–A4 และช่วยเขียน prompt
- ตรวจหรือแก้อะไรเองหลังได้คำตอบ: รันแอปและทดลองลบ setState ในข้อ A2
