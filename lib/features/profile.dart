import 'package:flutter/material.dart';

import '../core/ui.dart';
import '../core/workfit_state.dart';
import '../data/catalog.dart';
import 'home.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  int _selected = 1;

  @override
  Widget build(BuildContext context) {
    final state = context.workFit;
    final favourites = [
      ...classes,
      ...newWorkouts,
      ...liveWorkouts,
    ].where((workout) => state.favourites.contains(workout.id));
    return PageShell(
      title: 'Profile',
      tab: Screen.profile,
      back: false,
      trailing: IconButton(
        tooltip: 'Settings',
        onPressed: () => context.open(Screen.settings),
        icon: const Icon(Icons.settings_outlined),
      ),
      body: ListView(
        padding: const EdgeInsets.only(top: 24, bottom: 18),
        children: [
          Center(
            child: Semantics(
              button: true,
              label: 'Edit profile',
              child: InkWell(
                onTap: () => context.open(Screen.editProfile),
                borderRadius: BorderRadius.circular(60),
                child: const Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Avatar('profile', size: 102),
                    Positioned(
                      right: 0,
                      bottom: 0,
                      child: CircleAvatar(
                        radius: 15,
                        backgroundColor: coral,
                        child: Icon(Icons.edit_rounded, color: ink, size: 15),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 13),
          Text(
            state.name,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 25, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 5),
          Text(
            'Member since June 2020',
            textAlign: TextAlign.center,
            style: TextStyle(color: context.muted, fontSize: 13),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(24, 16, 24, 5),
            child: Divider(),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(24, 8, 24, 11),
            child: SectionTitle('Body Measurement'),
          ),
          ColoredBox(
            color: context.blush,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 15),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _measurement(
                    context,
                    Icons.accessibility_new_rounded,
                    '30”',
                    'Abs',
                  ),
                  _measurement(
                    context,
                    Icons.fitness_center_rounded,
                    '14”',
                    'Arms',
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 19, 24, 14),
            child: SegmentBar(
              const ['Past', 'Favourites'],
              _selected,
              (index) => setState(() => _selected = index),
            ),
          ),
          if (_selected == 1)
            if (favourites.isEmpty)
              const Padding(
                padding: EdgeInsets.all(24),
                child: Center(child: Text('Bookmarked workouts appear here.')),
              )
            else
              for (final workout in favourites)
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 12),
                  child: SizedBox(
                    height: 166,
                    child: TrainingCard(
                      workout.image,
                      workout.title,
                      workout.trainer,
                      cornerText: '32:15',
                      onTap: () => context.open(
                        liveWorkouts.contains(workout)
                            ? Screen.liveDetail
                            : Screen.classDetail,
                        arguments: workout,
                      ),
                      trailing: IconButton(
                        tooltip: 'Remove favourite',
                        color: Colors.white,
                        onPressed: () => state.toggleFavourite(workout.id),
                        icon: const Icon(Icons.bookmark_rounded),
                      ),
                    ),
                  ),
                ),
          if (_selected == 0)
            for (final title in ['Gym 101', ...state.bookings])
              Padding(
                padding: gutter,
                child: ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.event_available_outlined),
                  title: Text(title),
                  subtitle: Text(
                    title == 'Gym 101' ? 'Past class' : 'Demo reservation',
                  ),
                ),
              ),
        ],
      ),
    );
  }

  Widget _measurement(
    BuildContext context,
    IconData icon,
    String value,
    String label,
  ) => Row(
    children: [
      Icon(icon, color: context.accent, size: 28),
      const SizedBox(width: 10),
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w600),
          ),
          Text(label, style: TextStyle(color: context.muted, fontSize: 12)),
        ],
      ),
    ],
  );
}

class EditProfilePage extends StatefulWidget {
  const EditProfilePage({super.key});

  @override
  State<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends State<EditProfilePage> {
  final _form = GlobalKey<FormState>();
  List<TextEditingController>? _fields;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final state = context.workFit;
    _fields ??= [
      state.name,
      state.email,
      state.phone,
      state.birthday,
      state.address,
    ].map((value) => TextEditingController(text: value)).toList();
  }

  @override
  void dispose() {
    for (final field in _fields ?? <TextEditingController>[]) {
      field.dispose();
    }
    super.dispose();
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    final values = _fields!.map((field) => field.text.trim()).toList();
    context.workFit.editProfile(
      name: values[0],
      email: values[1],
      phone: values[2],
      birthday: values[3],
      address: values[4],
    );
    Navigator.maybePop(context);
  }

  @override
  Widget build(BuildContext context) => PageShell(
    title: 'Personal Data',
    background: context.panel,
    body: Form(
      key: _form,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(24, 21, 24, 20),
        children: [
          const Center(child: Avatar('profile', size: 110)),
          const SizedBox(height: 22),
          for (final (index, label, type) in [
            (0, 'Name', TextInputType.name),
            (1, 'Email', TextInputType.emailAddress),
            (2, 'Phone', TextInputType.phone),
            (3, 'Date of birth', TextInputType.datetime),
            (4, 'Address', TextInputType.streetAddress),
          ]) ...[
            WorkFitField(
              label,
              _fields![index],
              keyboardType: type,
              hint: index == 4
                  ? 'Street address, P.O. box, company name'
                  : null,
              validator: index == 0
                  ? (value) => value?.trim().isEmpty != false
                        ? 'Enter your name'
                        : null
                  : null,
            ),
            const SizedBox(height: 15),
          ],
        ],
      ),
    ),
    footer: Padding(
      padding: const EdgeInsets.fromLTRB(24, 10, 24, 8),
      child: ActionButton('Save changes', _save),
    ),
  );
}

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.workFit;
    return PageShell(
      title: 'Setting',
      background: context.panel,
      body: ListView(
        padding: const EdgeInsets.only(top: 4, bottom: 16),
        children: [
          const _SettingsHeading('Preferences'),
          _setting(
            context,
            'Country',
            value: state.country,
            onTap: () => _choose(context, 'Country', 'country', state.country, [
              'USA',
              'Indonesia',
              'Japan',
            ]),
          ),
          _setting(
            context,
            'Currency',
            value: state.currency,
            onTap: () => _choose(
              context,
              'Currency',
              'currency',
              state.currency,
              ['IDR', 'USD', 'JPY'],
            ),
          ),
          _setting(
            context,
            'Language',
            value: state.language,
            onTap: () => context.open(Screen.language),
          ),
          const _SettingsHeading('Application Settings'),
          SwitchListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 24),
            tileColor: context.canvas,
            title: const Text('Notification', style: TextStyle(fontSize: 14)),
            value: state.notificationsEnabled,
            onChanged: state.setNotifications,
          ),
          SwitchListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 24),
            tileColor: context.canvas,
            title: const Text('Dark Mode', style: TextStyle(fontSize: 14)),
            value: state.darkMode,
            onChanged: state.setDarkMode,
          ),
          const _SettingsHeading('Support'),
          _setting(
            context,
            'Help center',
            onTap: () => context.open(Screen.faq),
          ),
          _setting(
            context,
            'Terms and conditions',
            onTap: () => context.open(Screen.faq, arguments: true),
          ),
          const SizedBox(height: 15),
          Padding(
            padding: gutter,
            child: TextButton(
              onPressed: () {
                state.setRemembered(false);
                Navigator.of(context).pushNamedAndRemoveUntil(
                  Screen.welcome.name,
                  (route) => false,
                );
              },
              child: Text('Log out', style: TextStyle(color: context.accent)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _setting(
    BuildContext context,
    String label, {
    String? value,
    required VoidCallback onTap,
  }) => ListTile(
    tileColor: context.canvas,
    title: Text(label, style: const TextStyle(fontSize: 14)),
    contentPadding: const EdgeInsets.symmetric(horizontal: 24),
    trailing: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (value != null)
          Text(value, style: TextStyle(color: context.muted, fontSize: 12)),
        Icon(Icons.chevron_right_rounded, color: context.accent, size: 20),
      ],
    ),
    onTap: onTap,
  );

  void _choose(
    BuildContext context,
    String label,
    String field,
    String current,
    List<String> values,
  ) {
    showWorkFitSheet<void>(
      context,
      Builder(
        builder: (sheetContext) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionTitle(label),
            const SizedBox(height: 8),
            for (final value in values)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(value),
                trailing: value == current
                    ? const Icon(Icons.check_rounded)
                    : null,
                onTap: () {
                  context.workFit.setPreference(field, value);
                  Navigator.pop(sheetContext);
                },
              ),
          ],
        ),
      ),
    );
  }
}

class _SettingsHeading extends StatelessWidget {
  const _SettingsHeading(this.label);
  final String label;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(24, 15, 24, 8),
    child: Text(
      label,
      style: TextStyle(
        color: context.muted,
        fontSize: 12,
        fontWeight: FontWeight.w600,
      ),
    ),
  );
}

class LanguagePage extends StatelessWidget {
  const LanguagePage({super.key});
  static const languages = [
    ('🇺🇸', 'English'),
    ('🇩🇪', 'Deutsch'),
    ('🇪🇸', 'Spanish'),
    ('🇫🇷', 'French'),
    ('🇮🇩', 'Bahasa Indonesia'),
  ];

  @override
  Widget build(BuildContext context) {
    final state = context.workFit;
    return PageShell(
      title: 'Language',
      background: context.panel,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
        children: [
          for (final (flag, language) in languages)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Material(
                clipBehavior: Clip.antiAlias,
                color: context.canvas,
                borderRadius: BorderRadius.circular(11),
                child: ListTile(
                  leading: Text(flag, style: const TextStyle(fontSize: 25)),
                  title: Text(
                    language,
                    style: const TextStyle(fontWeight: FontWeight.w500),
                  ),
                  trailing: language == state.language
                      ? Icon(Icons.check_circle, color: context.accent)
                      : null,
                  onTap: () => state.setPreference('language', language),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class FaqPage extends StatefulWidget {
  const FaqPage({super.key, this.terms = false});
  final bool terms;

  @override
  State<FaqPage> createState() => _FaqPageState();
}

class _FaqPageState extends State<FaqPage> {
  static const _questions = [
    (
      'How can I exclude certain exercises?',
      'When setting up your training every week, you’ll be asked if you have any limitations.',
    ),
    (
      'Is it important to follow the Coach days in the order given by the Coach?',
      'You can choose another session from the class schedule.',
    ),
    (
      "What if my data won't sync?",
      'Your demo profile and preferences are saved on this device.',
    ),
    (
      'How can I edit the details of an activity?',
      'Open a class to check the details or change your selected date.',
    ),
    (
      'Can I update my account settings from the app?',
      'Open Profile, tap the avatar to edit personal data, or use Settings for preferences.',
    ),
  ];
  int? _open = 0;

  @override
  Widget build(BuildContext context) => PageShell(
    title: widget.terms ? 'Terms and conditions' : 'FAQ',
    background: context.panel,
    body: ListView(
      padding: const EdgeInsets.fromLTRB(24, 19, 24, 24),
      children: [
        if (widget.terms) ...[
          const SectionTitle('WorkFit demo'),
          const SizedBox(height: 9),
          const Text(
            'Classes, account verification and payment options are for demonstration. Reservations are local to this session.',
          ),
        ] else ...[
          const SectionTitle('Top Questions'),
          const SizedBox(height: 11),
          for (var index = 0; index < _questions.length; index++)
            Padding(
              padding: const EdgeInsets.only(bottom: 9),
              child: Material(
                color: context.canvas,
                borderRadius: BorderRadius.circular(11),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () =>
                      setState(() => _open = _open == index ? null : index),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                _questions[index].$1,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            const SizedBox(width: 7),
                            Icon(
                              _open == index
                                  ? Icons.remove_rounded
                                  : Icons.add_rounded,
                              color: context.accent,
                              size: 19,
                            ),
                          ],
                        ),
                        if (_open == index) ...[
                          const SizedBox(height: 7),
                          Text(
                            _questions[index].$2,
                            style: TextStyle(
                              color: context.muted,
                              height: 1.35,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ],
    ),
  );
}
