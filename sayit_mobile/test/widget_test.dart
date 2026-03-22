import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sayit_mobile/app.dart';
import 'package:sayit_mobile/core/database/app_database.dart';
import 'package:sayit_mobile/core/storage/settings_storage.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:drift/native.dart';

Widget _buildTestApp(SharedPreferences prefs, AppDatabase db) {
  return ProviderScope(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(prefs),
      databaseProvider.overrideWithValue(db),
    ],
    child: const SayItApp(),
  );
}

void main() {
  testWidgets('App renders with zh-TW bottom navigation by default',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final db = AppDatabase.forTesting(NativeDatabase.memory());

    await tester.pumpWidget(_buildTestApp(prefs, db));
    await tester.pumpAndSettle();

    // Default locale is zh — tabs should show Chinese text
    expect(find.text('錄音'), findsOneWidget);
    expect(find.text('歷史'), findsOneWidget);
    expect(find.text('辭典'), findsOneWidget);
    expect(find.text('設定'), findsOneWidget);

    await db.close();
  });

  testWidgets('Navigate to History shows zh-TW empty state',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final db = AppDatabase.forTesting(NativeDatabase.memory());

    await tester.pumpWidget(_buildTestApp(prefs, db));
    await tester.pumpAndSettle();

    await tester.tap(find.text('歷史'));
    await tester.pumpAndSettle();

    expect(find.text('尚無轉錄記錄'), findsOneWidget);

    await db.close();
  });

  testWidgets('Navigate to Settings shows zh-TW labels',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final db = AppDatabase.forTesting(NativeDatabase.memory());

    await tester.pumpWidget(_buildTestApp(prefs, db));
    await tester.pumpAndSettle();

    await tester.tap(find.text('設定'));
    await tester.pumpAndSettle();

    expect(find.text('Groq API Key'), findsOneWidget);
    expect(find.text('Whisper 模型'), findsOneWidget);
    expect(find.text('轉錄語言'), findsOneWidget);

    await db.close();
  });

  testWidgets('Navigate to Dictionary shows zh-TW empty state',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final db = AppDatabase.forTesting(NativeDatabase.memory());

    await tester.pumpWidget(_buildTestApp(prefs, db));
    await tester.pumpAndSettle();

    await tester.tap(find.text('辭典'));
    await tester.pumpAndSettle();

    expect(find.textContaining('尚無辭典項目'), findsOneWidget);

    await db.close();
  });

  testWidgets('Recording screen shows zh-TW idle prompt',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final db = AppDatabase.forTesting(NativeDatabase.memory());

    await tester.pumpWidget(_buildTestApp(prefs, db));
    await tester.pumpAndSettle();

    expect(find.text('點擊或長按開始錄音'), findsOneWidget);

    await db.close();
  });

  testWidgets('Default settings are optimized for zh-TW', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final db = AppDatabase.forTesting(NativeDatabase.memory());

    // Verify defaults are zh-TW optimized via SettingsStorage directly
    final storage = SettingsStorage(
        prefs, const FlutterSecureStorage());
    expect(storage.language, equals('zh'));
    expect(storage.whisperModel, equals('whisper-large-v3'));
    expect(storage.llmModel, equals('moonshotai/kimi-k2-instruct'));
    expect(storage.uiLocale, equals('zh-TW'));

    await db.close();
  });
}
