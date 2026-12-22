import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:myastro_app/app.dart';
import 'package:myastro_app/models/ai_astrologer.dart';
import 'package:myastro_app/screens/admin_pricing_screen.dart';
import 'package:myastro_app/screens/ai_astrologer_directory_screen.dart';
import 'package:myastro_app/services/admin_catalog_service.dart';
import 'package:myastro_app/services/ai_service.dart';

void main() {
  setUpAll(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('MyAstro app loads onboarding screen',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MyAstroApp());

    expect(find.text('Welcome to MyAstro AI'), findsOneWidget);
    expect(find.text('Continue'), findsOneWidget);
  });

  testWidgets('dashboard opens the interactive horoscope page',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MyAstroApp());
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Login'));
    await tester.pumpAndSettle();

    expect(find.text('Your astrology tools'), findsOneWidget);
    await tester.ensureVisible(find.text('Horoscope'));
    await tester.tap(find.text('Horoscope'));
    await tester.pumpAndSettle();

    expect(find.text('Find your forecast'), findsOneWidget);
    await tester.tap(find.text('Gemini'));
    await tester.pumpAndSettle();
    expect(find.text('Gemini · Mithuna'), findsOneWidget);
  });

  testWidgets('AI navigation opens the guide directory',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: MainShell()));
    await tester.tap(find.text('AI'));
    await tester.pumpAndSettle();

    expect(find.byType(TextField), findsOneWidget);
    expect(find.text('42 guides'), findsOneWidget);
  });

  test('directory has 42 unique multilingual profile portraits', () {
    expect(aiAstrologers, hasLength(42));
    expect(aiAstrologers.map((guide) => guide.portraitSeed).toSet(),
        hasLength(42));
    expect(aiAstrologers.every((guide) => guide.languages.length >= 6), isTrue);
    expect(
      aiAstrologers.every((guide) => guide.grade.isNotEmpty),
      isTrue,
    );
    expect(
      aiAstrologers.every(
        (guide) => AstrologerDomain.values.contains(guide.domain),
      ),
      isTrue,
    );
    final domains = aiAstrologers.map((g) => g.domain).toSet();
    expect(domains.length, AstrologerDomain.values.length);
    expect(aiAstrologers.first.grade, 'A1');
    expect(aiAstrologers.first.portraitBrief, contains('white beard'));
  });

  testWidgets('directory opens chat with the selected AI astrologer',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester
        .pumpWidget(const MaterialApp(home: AIAstrologerDirectoryScreen()));
    await tester.pumpAndSettle();

    expect(find.text('42 guides'), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, 'Mira Iyer');
    await tester.pumpAndSettle();
    expect(find.text('Mira Iyer'), findsNWidgets(2));
    await tester.tap(find.text('Mira Iyer').last);
    await tester.pumpAndSettle();

    expect(find.text('Chat · Mira Iyer'), findsOneWidget);
    expect(find.text('A2 · Hellenistic Astrology Historian'), findsOneWidget);
    expect(find.text('7 languages'), findsOneWidget);
    expect(find.text('₹25/min'), findsOneWidget);
    await tester.tap(find.text('Start'));
    await tester.pump(const Duration(seconds: 1));
    expect(find.textContaining('Est. ₹0.42'), findsOneWidget);
  });

  test('tarot AI response uses the selected perspective', () async {
    final response = await const AIService().generateResponse(
      prompt: 'A 3-card reading',
      personaId: 'tarot',
    );

    expect(response, contains('reflection prompt'));
    expect(response, contains('outcomes are not guaranteed'));
  });

  testWidgets('admin can update a facility price', (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: AdminPricingScreen()));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Kundli matching'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    final editButton = find.byTooltip('Edit Kundli matching');
    await tester.tap(editButton);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(1), '299');
    await tester.tap(find.text('Save changes'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('₹299 per report'),
      200,
      scrollable: find.byType(Scrollable).first,
    );

    expect(find.text('₹299 per report'), findsOneWidget);
    await AdminCatalogService.instance.load();
    expect(
      AdminCatalogService.instance.facilities
          .firstWhere((item) => item.id == 'matching')
          .priceInr,
      299,
    );
  });
}
