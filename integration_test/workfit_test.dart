import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:workfit/app.dart';
import 'package:workfit/core/workfit_state.dart';

const _screens = {
  'splash': Screen.splash,
  'onboarding': Screen.intro,
  'welcome': Screen.welcome,
  'login': Screen.login,
  'signup': Screen.signUp,
  'otp': Screen.verify,
  'forgot-password': Screen.forgot,
  'new-password': Screen.newPassword,
  'home': Screen.home,
  'discover': Screen.discover,
  'live-detail': Screen.liveDetail,
  'search': Screen.search,
  'calendar': Screen.calendar,
  'studio': Screen.studio,
  'classes': Screen.classes,
  'class-detail': Screen.classDetail,
  'checkout': Screen.checkout,
  'profile': Screen.profile,
  'edit-profile': Screen.editProfile,
  'settings': Screen.settings,
  'language': Screen.language,
  'faq': Screen.faq,
  'notifications': Screen.notifications,
  'messages': Screen.messages,
};

Finder _field(String name) => find.descendant(
  of: find.byKey(ValueKey(name)),
  matching: find.byType(EditableText),
);

Future<void> _show(
  WidgetTester tester,
  Screen screen, {
  required bool dark,
}) async {
  await tester.pumpWidget(
    WorkFitApp(
      key: UniqueKey(),
      state: WorkFitState(dark: dark),
      initialScreen: screen,
      animateSplash: false,
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _fill(WidgetTester tester, String key, String value) async {
  await tester.enterText(_field(key), value);
  FocusManager.instance.primaryFocus?.unfocus();
  await tester.pumpAndSettle();
}

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('demo navigation, forms, filters, booking and theme', (
    tester,
  ) async {
    await _show(tester, Screen.intro, dark: false);
    await _tap(tester, find.text('Get started'));
    await _tap(tester, find.text('Login'));
    await _tap(tester, find.text('Login'));
    expect(find.text('Enter a valid email'), findsOneWidget);
    await _fill(tester, 'auth-email', 'demo@workfit.app');
    await _fill(tester, 'auth-password', 'fitness');
    await _tap(tester, find.text('Login'));
    expect(find.text('Workout Categories'), findsOneWidget);

    await _tap(tester, find.byTooltip('Search'));
    await _tap(tester, find.byTooltip('Filters'));
    await _tap(tester, find.text('2 Kilometres'));
    await _tap(tester, find.text('Apply filters'));
    expect(find.text('Athletic Club Davina'), findsOneWidget);
    expect(find.text('Golden Gate'), findsNothing);
    await _tap(tester, find.text('Athletic Club Davina'));
    await _tap(tester, find.text('View classes'));
    await _tap(tester, find.text('Bootcamp Strength'));
    await _tap(tester, find.text('Reserve'));
    await _tap(tester, find.text('Master Card'));
    await _tap(tester, find.text('Visa Card'));
    await _tap(tester, find.text('Use Code'));
    await _tap(tester, find.text('Apply voucher'));
    expect(find.text('IDR 412,300.00'), findsOneWidget);
    await _tap(tester, find.text('Confirm reservation'));
    await _tap(tester, find.text('Confirm booking'));
    expect(find.text('Reservation confirmed'), findsOneWidget);
    await _tap(tester, find.text('View schedule'));
    expect(find.text('Calendar'), findsOneWidget);
    await _tap(tester, find.byTooltip('Profile'));
    await _tap(tester, find.text('Past'));
    expect(find.text('Bootcamp Strength'), findsOneWidget);
    await _tap(tester, find.byTooltip('Settings'));
    await _tap(tester, find.text('Dark Mode'));
    expect(
      Theme.of(tester.element(find.text('Dark Mode'))).brightness,
      Brightness.dark,
    );
  });

  testWidgets('capture 30 WorkFit screens and UI states in both themes', (
    tester,
  ) async {
    await _show(tester, Screen.home, dark: false);
    await binding.convertFlutterSurfaceToImage();
    await tester.pumpAndSettle();

    for (final dark in [false, true]) {
      final theme = dark ? 'dark' : 'light';
      Future<void> capture(String name) async {
        await tester.pumpAndSettle();
        await tester.pump(const Duration(milliseconds: 100));
        expect(tester.takeException(), isNull, reason: '$theme/$name');
        await binding.takeScreenshot('$theme/$name');
      }

      for (final entry in _screens.entries) {
        await _show(tester, entry.value, dark: dark);
        if (entry.value == Screen.verify) {
          await _tap(tester, find.byKey(const ValueKey('otp-2')));
          await _tap(tester, find.byKey(const ValueKey('otp-1')));
        }
        await capture(entry.key);
      }
      await _show(tester, Screen.login, dark: dark);
      await _fill(tester, 'auth-email', 'kevinjulio@gmail.com');
      await _fill(tester, 'auth-password', 'fitness');
      await capture('login-filled');
      await _show(tester, Screen.signUp, dark: dark);
      await _fill(tester, 'auth-phone', '+1 111-222-3344');
      await _fill(tester, 'auth-email', 'kevinjulio@gmail.com');
      await _fill(tester, 'auth-password', 'fitness');
      await capture('signup-filled');
      await _show(tester, Screen.search, dark: dark);
      await _tap(tester, find.byTooltip('Filters'));
      await capture('search-filters');
      await _show(tester, Screen.search, dark: dark);
      await _fill(tester, 'venue-query', 'Strength');
      await capture('search-results');
      await _show(tester, Screen.checkout, dark: dark);
      await _tap(tester, find.text('Master Card'));
      await capture('checkout-payment');
      await _show(tester, Screen.checkout, dark: dark);
      await _tap(tester, find.text('Use Code'));
      await capture('checkout-voucher');
    }
  }, timeout: const Timeout(Duration(minutes: 15)));
}
