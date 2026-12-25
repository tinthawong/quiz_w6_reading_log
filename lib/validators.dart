import 'config.dart';

String? validateTitle(String? v) {
  final title = (v ?? '').trim();
  if (title.length < minTitle) {
    return 'ชื่อต้องยาวอย่างน้อย $minTitle ตัวอักษร';
  }
  return null;
}

String? validatePages(String? v) {
  final pages = int.tryParse((v ?? '').trim(), radix: 10);
  if (pages == null || pages < 1 || pages > maxPages) {
    return 'จำนวนหน้าต้องอยู่ระหว่าง 1–$maxPages';
  }
  return null;
}
