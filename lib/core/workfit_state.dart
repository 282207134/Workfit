import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum Screen {
  splash,
  intro,
  welcome,
  login,
  signUp,
  verify,
  forgot,
  newPassword,
  home,
  discover,
  liveDetail,
  search,
  calendar,
  studio,
  classes,
  classDetail,
  checkout,
  profile,
  editProfile,
  settings,
  language,
  faq,
  notifications,
  messages,
}

extension WorkFitNavigation on BuildContext {
  Future<T?> open<T>(Screen screen, {Object? arguments}) =>
      Navigator.of(this).pushNamed<T>(screen.name, arguments: arguments);

  void selectTab(Screen screen) {
    if (ModalRoute.of(this)?.settings.name == screen.name) return;
    Navigator.of(this).pushNamedAndRemoveUntil(
      screen.name,
      (route) =>
          screen != Screen.home && route.settings.name == Screen.home.name,
    );
  }

  void enterWorkFit() =>
      Navigator.of(this)
          .pushNamedAndRemoveUntil(Screen.home.name, (route) => false);

  WorkFitState get workFit => WorkFitScope.of(this);
}

class WorkFitState extends ChangeNotifier {
  WorkFitState({SharedPreferences? preferences, bool? dark})
    : _preferences = preferences,
      darkMode = dark ?? preferences?.getBool('darkMode') ?? false,
      notificationsEnabled = preferences?.getBool('notifications') ?? true,
      language = preferences?.getString('language') ?? 'English',
      country = preferences?.getString('country') ?? 'USA',
      currency = preferences?.getString('currency') ?? 'IDR',
      name = preferences?.getString('name') ?? 'Kevin Julio',
      email = preferences?.getString('email') ?? 'kevinjulio@gmail.com',
      phone = preferences?.getString('phone') ?? '+1 202-555-0138',
      birthday = preferences?.getString('birthday') ?? 'September 13th, 1996',
      address = preferences?.getString('address') ?? '',
      favourites =
          (preferences?.getStringList('favourites') ?? ['bootcamp', 'core'])
              .toSet();

  final SharedPreferences? _preferences;
  bool darkMode;
  bool notificationsEnabled;
  String language;
  String country;
  String currency;
  String name;
  String email;
  String phone;
  String birthday;
  String address;
  final Set<String> favourites;
  bool get remembered => _preferences?.getBool('remembered') ?? false;

  String category = '';
  String location = 'Malang';
  DateTime selectedDate = DateTime(2021, 7, 2);
  bool online = false;
  RangeValues hours = const RangeValues(10.5, 21.5);
  RangeValues credits = const RangeValues(6, 10);
  String distance = 'Auto';
  bool filtersApplied = false;
  bool todayCleared = false;
  bool historyCleared = false;
  final List<String> bookings = [];
  final Map<String, List<String>> replies = {};

  void setDarkMode(bool value) {
    darkMode = value;
    _preferences?.setBool('darkMode', value);
    notifyListeners();
  }

  void setNotifications(bool value) {
    notificationsEnabled = value;
    _preferences?.setBool('notifications', value);
    notifyListeners();
  }

  void setRemembered(bool value) => _preferences?.setBool('remembered', value);

  void setPreference(String key, String value) {
    switch (key) {
      case 'language':
        language = value;
      case 'country':
        country = value;
      case 'currency':
        currency = value;
    }
    _preferences?.setString(key, value);
    notifyListeners();
  }

  void editProfile({
    required String name,
    required String email,
    required String phone,
    required String birthday,
    required String address,
  }) {
    this.name = name;
    this.email = email;
    this.phone = phone;
    this.birthday = birthday;
    this.address = address;
    for (final entry in {
      'name': name,
      'email': email,
      'phone': phone,
      'birthday': birthday,
      'address': address,
    }.entries) {
      _preferences?.setString(entry.key, entry.value);
    }
    notifyListeners();
  }

  void toggleFavourite(String id) {
    if (!favourites.add(id)) favourites.remove(id);
    _preferences?.setStringList('favourites', favourites.toList());
    notifyListeners();
  }

  void updateSearch({
    String? activity,
    String? city,
    DateTime? date,
    bool? remote,
  }) {
    category = activity ?? category;
    location = city ?? location;
    selectedDate = date ?? selectedDate;
    online = remote ?? online;
    notifyListeners();
  }

  void applyFilters(RangeValues time, RangeValues price, String radius) {
    hours = time;
    credits = price;
    distance = radius;
    filtersApplied = true;
    notifyListeners();
  }

  void book(String title) {
    if (!bookings.contains(title)) bookings.add(title);
    notifyListeners();
  }

  void clearNotifications({required bool today}) {
    if (today) {
      todayCleared = true;
    } else {
      historyCleared = true;
    }
    notifyListeners();
  }

  void reply(String contact, String message) {
    (replies[contact] ??= []).add(message);
    notifyListeners();
  }
}

class WorkFitScope extends InheritedNotifier<WorkFitState> {
  const WorkFitScope({
    required WorkFitState state,
    required super.child,
    super.key,
  }) : super(notifier: state);

  static WorkFitState of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<WorkFitScope>()!.notifier!;
}
