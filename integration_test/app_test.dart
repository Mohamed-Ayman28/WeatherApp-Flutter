import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'package:weather_app/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  Future<void> typeInSearchBar(WidgetTester tester, String text) async {
    final searchField = find.byType(TextField).first;
    await tester.tap(searchField);
    await tester.pumpAndSettle();
    await tester.enterText(searchField, text);
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle(const Duration(seconds: 10));
  }

  group('Weather App E2E', () {
    testWidgets('TC-01: App launches and navigates past splash screen',
        (tester) async {
      app.main();
      await tester.pumpAndSettle(const Duration(seconds: 5));
      expect(find.byType(TextField), findsOneWidget);
    });

    testWidgets('TC-02: Empty state is visible before any search',
        (tester) async {
      app.main();
      await tester.pumpAndSettle(const Duration(seconds: 5));
      expect(find.textContaining('Search for a city'), findsOneWidget);
    });

    testWidgets('TC-03: Single character input shows no dropdown',
        (tester) async {
      app.main();
      await tester.pumpAndSettle(const Duration(seconds: 5));
      final searchField = find.byType(TextField).first;
      await tester.tap(searchField);
      await tester.enterText(searchField, 'C');
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(find.byIcon(Icons.location_on_outlined), findsNothing);
    });

    testWidgets('TC-04: Typing "Cairo" shows city suggestions', (tester) async {
      app.main();
      await tester.pumpAndSettle(const Duration(seconds: 5));
      await typeInSearchBar(tester, 'Cairo');
      expect(find.byIcon(Icons.location_on_outlined), findsWidgets);
      expect(find.textContaining('Cairo'), findsWidgets);
    });

    testWidgets('TC-05: Selecting a city displays weather data', (tester) async {
      app.main();
      await tester.pumpAndSettle(const Duration(seconds: 5));
      await typeInSearchBar(tester, 'Cairo');
      await tester.tap(find.byIcon(Icons.location_on_outlined).first);
      await tester.pump();
      expect(find.textContaining('Fetching live weather'), findsOneWidget);
      await tester.pumpAndSettle(const Duration(seconds: 15));
      expect(find.textContaining('Cairo'), findsWidgets);
    });

    testWidgets('TC-06: Weather card shows temperature and stats chips',
        (tester) async {
      app.main();
      await tester.pumpAndSettle(const Duration(seconds: 5));
      await typeInSearchBar(tester, 'London');
      await tester.tap(find.byIcon(Icons.location_on_outlined).first);
      await tester.pumpAndSettle(const Duration(seconds: 15));
      expect(find.textContaining('°'), findsWidgets);
      expect(find.textContaining('km/h'), findsOneWidget);
      expect(find.textContaining('%'), findsWidgets);
      expect(find.textContaining('hPa'), findsOneWidget);
      expect(find.textContaining('Updated'), findsOneWidget);
    });

    testWidgets('TC-07: Hourly forecast section is rendered', (tester) async {
      app.main();
      await tester.pumpAndSettle(const Duration(seconds: 5));
      await typeInSearchBar(tester, 'Paris');
      await tester.tap(find.byIcon(Icons.location_on_outlined).first);
      await tester.pumpAndSettle(const Duration(seconds: 15));
      expect(find.text('Hourly forecast'), findsOneWidget);
    });

    testWidgets('TC-08: 7-day forecast section is rendered', (tester) async {
      app.main();
      await tester.pumpAndSettle(const Duration(seconds: 5));
      await typeInSearchBar(tester, 'Paris');
      await tester.tap(find.byIcon(Icons.location_on_outlined).first);
      await tester.pumpAndSettle(const Duration(seconds: 15));
      expect(find.text('7-day forecast'), findsOneWidget);
      expect(find.text('Today'), findsOneWidget);
    });

    testWidgets('TC-09: Clear button resets search bar and dropdown',
        (tester) async {
      app.main();
      await tester.pumpAndSettle(const Duration(seconds: 5));
      await typeInSearchBar(tester, 'Berlin');
      expect(find.byIcon(Icons.location_on_outlined), findsWidgets);
      await tester.tap(find.byIcon(Icons.close_rounded));
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.location_on_outlined), findsNothing);
      final tf = tester.widget<TextField>(find.byType(TextField).first);
      expect(tf.controller?.text ?? '', isEmpty);
    });

    testWidgets('TC-10: App background gradient updates with weather condition',
        (tester) async {
      app.main();
      await tester.pumpAndSettle(const Duration(seconds: 5));
      await typeInSearchBar(tester, 'Dubai');
      await tester.tap(find.byIcon(Icons.location_on_outlined).first);
      await tester.pumpAndSettle(const Duration(seconds: 15));
      final updatedContainer =
          tester.widget<AnimatedContainer>(find.byType(AnimatedContainer).first);
      final updatedDecoration = updatedContainer.decoration as BoxDecoration?;
      expect(updatedDecoration?.gradient, isNotNull);
    });
  });
}
