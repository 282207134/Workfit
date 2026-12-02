import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:workfit/app.dart';
import 'package:workfit/core/workfit_state.dart';

void main() {
  testWidgets('launches into the onboarding flow', (tester) async {
    final state = WorkFitState();
    await tester.pumpWidget(WorkFitApp(state: state));
    expect(find.text('WorkFit'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 1300));
    await tester.pumpAndSettle();
    expect(find.text('Healthy mind in a healthy body'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    state.dispose();
  });

  test('restores preferences and isolates session data', () async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final state = WorkFitState(preferences: preferences)
      ..setDarkMode(true)
      ..setPreference('language', 'Deutsch')
      ..toggleFavourite('yoga')
      ..setRemembered(true)
      ..book('Yoga')
      ..reply('Floyd Miles', 'Thanks');
    final restored = WorkFitState(preferences: preferences);
    expect(restored.darkMode, isTrue);
    expect(restored.language, 'Deutsch');
    expect(restored.favourites, contains('yoga'));
    expect(restored.remembered, isTrue);
    expect(restored.bookings, isEmpty);
    expect(restored.replies, isEmpty);
    state.dispose();
    restored.dispose();
  });
}
