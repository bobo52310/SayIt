import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sayit_mobile/app.dart';
import 'package:sayit_mobile/core/database/app_database.dart';
import 'package:sayit_mobile/core/storage/settings_storage.dart';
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
  testWidgets('App renders with bottom navigation', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final db = AppDatabase.forTesting(NativeDatabase.memory());

    await tester.pumpWidget(_buildTestApp(prefs, db));
    await tester.pumpAndSettle();

    expect(find.text('Record'), findsOneWidget);
    expect(find.text('History'), findsOneWidget);
    expect(find.text('Dictionary'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);

    await db.close();
  });

  testWidgets('Navigate to History shows empty state', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final db = AppDatabase.forTesting(NativeDatabase.memory());

    await tester.pumpWidget(_buildTestApp(prefs, db));
    await tester.pumpAndSettle();

    await tester.tap(find.text('History'));
    await tester.pumpAndSettle();

    expect(find.text('No transcriptions yet'), findsOneWidget);

    await db.close();
  });

  testWidgets('Navigate to Settings shows API key field', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final db = AppDatabase.forTesting(NativeDatabase.memory());

    await tester.pumpWidget(_buildTestApp(prefs, db));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();

    expect(find.text('Groq API Key'), findsOneWidget);
    expect(find.text('Whisper Model'), findsOneWidget);

    await db.close();
  });

  testWidgets('Navigate to Dictionary shows empty state', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final db = AppDatabase.forTesting(NativeDatabase.memory());

    await tester.pumpWidget(_buildTestApp(prefs, db));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Dictionary'));
    await tester.pumpAndSettle();

    expect(find.textContaining('No vocabulary entries'), findsOneWidget);

    await db.close();
  });
}
