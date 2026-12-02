import 'package:flutter/material.dart';

import 'core/ui.dart';
import 'core/workfit_state.dart';
import 'data/catalog.dart';
import 'features/account.dart';
import 'features/booking.dart';
import 'features/details.dart';
import 'features/home.dart';
import 'features/inbox.dart';
import 'features/profile.dart';
import 'features/search.dart';

class WorkFitApp extends StatelessWidget {
  const WorkFitApp({
    super.key,
    required this.state,
    this.initialScreen = Screen.splash,
    this.animateSplash = true,
  });
  final WorkFitState state;
  final Screen initialScreen;
  final bool animateSplash;

  @override
  Widget build(BuildContext context) => WorkFitScope(
    state: state,
    child: ListenableBuilder(
      listenable: state,
      builder: (context, child) => MaterialApp(
        title: 'WorkFit',
        debugShowCheckedModeBanner: false,
        theme: workFitTheme(Brightness.light),
        darkTheme: workFitTheme(Brightness.dark),
        themeMode: state.darkMode ? ThemeMode.dark : ThemeMode.light,
        initialRoute: initialScreen.name,
        onGenerateRoute: _route,
      ),
    ),
  );

  Route<void> _route(RouteSettings settings) {
    final screen = settings.name == Navigator.defaultRouteName
        ? Screen.splash
        : Screen.values.byName(settings.name!);
    final argument = settings.arguments;
    final venue = argument is Venue ? argument : davina;
    final selection = switch (argument) {
      ClassSelection value => value,
      Workout value => ClassSelection(value, davina),
      _ => const ClassSelection(bootcamp, davina),
    };
    final page = switch (screen) {
      Screen.splash => SplashPage(animate: animateSplash),
      Screen.intro => const IntroPage(),
      Screen.welcome => const IntroPage(welcome: true),
      Screen.login => const AuthPage(signUp: false),
      Screen.signUp => const AuthPage(signUp: true),
      Screen.verify => VerificationPage(
        request: argument is VerificationRequest
            ? argument
            : const VerificationRequest('(+1) 202-555-0138'),
      ),
      Screen.forgot => const RecoveryPage(),
      Screen.newPassword => const RecoveryPage(newPassword: true),
      Screen.home => const HomePage(),
      Screen.discover => const DiscoverPage(),
      Screen.liveDetail => DetailPage.workout(
        argument is Workout ? argument : rhythmic,
        venue,
        live: true,
      ),
      Screen.search => const SearchPage(),
      Screen.calendar => const SearchPage(calendar: true),
      Screen.studio => DetailPage.studio(venue),
      Screen.classes => ClassesPage(venue: venue),
      Screen.classDetail => DetailPage.workout(
        selection.workout,
        selection.venue,
      ),
      Screen.checkout => CheckoutPage(selection: selection),
      Screen.profile => const ProfilePage(),
      Screen.editProfile => const EditProfilePage(),
      Screen.settings => const SettingsPage(),
      Screen.language => const LanguagePage(),
      Screen.faq => FaqPage(terms: argument == true),
      Screen.notifications => const InboxPage(messages: false),
      Screen.messages => const InboxPage(messages: true),
    };
    return MaterialPageRoute<void>(
      settings: settings,
      builder: (context) => page,
    );
  }
}
