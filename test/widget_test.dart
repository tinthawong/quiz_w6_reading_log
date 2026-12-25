import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_w6_reading_log/config.dart';
import 'package:quiz_w6_reading_log/main.dart';

const emptyText = 'ยังไม่มีหนังสือ กด + เพื่อเพิ่ม';
const titleError = 'ชื่อต้องยาวอย่างน้อย 4 ตัวอักษร';
const pagesError = 'จำนวนหน้าต้องอยู่ระหว่าง 1–600';

Future<void> openAdd(WidgetTester t) async {
  await t.tap(find.byType(FloatingActionButton));
  await t.pumpAndSettle();
}

Future<void> save(WidgetTester t, String title, String pages) async {
  await t.enterText(find.widgetWithText(TextFormField, 'ชื่อหนังสือ'), title);
  await t.enterText(find.widgetWithText(TextFormField, 'จำนวนหน้า'), pages);
  await t.tap(find.text('บันทึก'));
  await t.pumpAndSettle();
}

void main() {
  test('limits come from the student ID', () {
    expect(studentId, '67114587');
    expect(minTitle, 4);
    expect(maxPages, 600);
  });

  testWidgets('empty home', (t) async {
    await t.pumpWidget(const ReadingLogApp());
    expect(find.text('บันทึกการอ่าน · 67114587'), findsOneWidget);
    expect(find.text(emptyText), findsOneWidget);
    expect(find.text('อ่านจบ 0/0 เล่ม'), findsOneWidget);
  });

  testWidgets('title of 3 characters is rejected', (t) async {
    await t.pumpWidget(const ReadingLogApp());
    await openAdd(t);
    await save(t, ' abc ', '100');
    expect(find.text(titleError), findsOneWidget);
    expect(find.text(pagesError), findsNothing);
    expect(find.text('บันทึก'), findsOneWidget);
  });

  testWidgets('title is trimmed and accepted at 4 characters', (t) async {
    await t.pumpWidget(const ReadingLogApp());
    await openAdd(t);
    await save(t, '  Dart  ', '100');
    expect(find.text('Dart'), findsOneWidget);
    expect(find.text('อ่านจบ 0/1 เล่ม'), findsOneWidget);
    expect(find.text(emptyText), findsNothing);
  });

  for (final pages in ['0', '601', '', '1.5', 'abc', '0x10']) {
    testWidgets('pages "$pages" is rejected', (t) async {
      await t.pumpWidget(const ReadingLogApp());
      await openAdd(t);
      await save(t, 'Dart', pages);
      expect(find.text(pagesError), findsOneWidget);
      expect(find.text(titleError), findsNothing);
      expect(find.text('บันทึก'), findsOneWidget);
    });
  }

  for (final pages in ['1', '600']) {
    testWidgets('pages "$pages" is accepted', (t) async {
      await t.pumpWidget(const ReadingLogApp());
      await openAdd(t);
      await save(t, 'Dart', pages);
      expect(find.widgetWithText(CircleAvatar, pages), findsOneWidget);
    });
  }

  testWidgets('back from add changes nothing', (t) async {
    await t.pumpWidget(const ReadingLogApp());
    await openAdd(t);
    await t.enterText(find.byType(TextFormField).first, 'Dart');
    await t.pageBack();
    await t.pumpAndSettle();
    expect(find.text(emptyText), findsOneWidget);
    expect(find.text('อ่านจบ 0/0 เล่ม'), findsOneWidget);
  });

  testWidgets('long title does not overflow', (t) async {
    t.view.physicalSize = const Size(320, 640);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final title = 'หนังสือชื่อยาว' * 8;
    expect(title.length, greaterThan(60));
    await t.pumpWidget(const ReadingLogApp());
    await openAdd(t);
    await save(t, title, '600');
    expect(find.text(title), findsOneWidget);
    expect(t.takeException(), isNull);
    expect(t.getSize(find.text(title)).height, greaterThan(40));
  });

  testWidgets('finishing one book updates only that row', (t) async {
    await t.pumpWidget(const ReadingLogApp());
    await openAdd(t);
    await save(t, 'Dart', '100');
    await openAdd(t);
    await save(t, 'Flutter', '200');
    expect(find.byIcon(Icons.menu_book), findsNWidgets(2));

    await t.tap(find.text('Dart'));
    await t.pumpAndSettle();
    await t.tap(find.text('อ่านจบแล้ว'));
    await t.pumpAndSettle();

    expect(find.text('อ่านจบ 1/2 เล่ม'), findsOneWidget);
    expect(find.byIcon(Icons.check_circle), findsOneWidget);
    expect(find.byIcon(Icons.menu_book), findsOneWidget);
    TextDecoration? decoration(String s) =>
        t.widget<Text>(find.text(s)).style?.decoration;
    expect(decoration('Dart'), TextDecoration.lineThrough);
    expect(decoration('Flutter'), isNull);

    await t.tap(find.text('Dart'));
    await t.pumpAndSettle();
    expect(t.widget<FilledButton>(find.byType(FilledButton)).enabled, isFalse);
  });
}
