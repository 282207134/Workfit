import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/ui.dart';
import '../core/workfit_state.dart';
import '../data/catalog.dart';
import 'account.dart';
import 'home.dart';
import 'search.dart';

class ClassSelection {
  const ClassSelection(this.workout, this.venue);
  final Workout workout;
  final Venue venue;
}

class ClassesPage extends StatefulWidget {
  const ClassesPage({super.key, required this.venue});
  final Venue venue;

  @override
  State<ClassesPage> createState() => _ClassesPageState();
}

class _ClassesPageState extends State<ClassesPage> {
  bool? _online;

  @override
  Widget build(BuildContext context) {
    final state = context.workFit;
    final online = _online ?? widget.venue.online;
    final available = online ? liveWorkouts : classes;
    return PageShell(
      title: widget.venue.name,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(24, 19, 24, 24),
        children: [
          WeekPicker(
            selected: state.selectedDate,
            onSelect: (day) => state.updateSearch(date: day),
          ),
          const SizedBox(height: 18),
          SegmentBar(
            const ['Gym', 'Online'],
            online ? 1 : 0,
            (index) => setState(() => _online = index == 1),
          ),
          const SizedBox(height: 24),
          for (final workout in available) ...[
            _ClassTile(workout, widget.venue, online: online),
            const SizedBox(height: 11),
          ],
        ],
      ),
    );
  }
}

class _ClassTile extends StatelessWidget {
  const _ClassTile(this.workout, this.venue, {required this.online});
  final Workout workout;
  final Venue venue;
  final bool online;

  @override
  Widget build(BuildContext context) {
    final state = context.workFit;
    final favourite = state.favourites.contains(workout.id);
    return Material(
      color: context.panel,
      borderRadius: BorderRadius.circular(13),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.open(
          online ? Screen.liveDetail : Screen.classDetail,
          arguments: online ? workout : ClassSelection(workout, venue),
        ),
        child: Padding(
          padding: const EdgeInsets.all(9),
          child: Row(
            children: [
              SizedBox(
                width: 82,
                height: 79,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Photo(workout.image),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      workout.title,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      workout.trainer,
                      style: TextStyle(color: context.muted, fontSize: 12),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      [workout.time, '60 min'].join('  ·  '),
                      style: TextStyle(color: context.muted, fontSize: 11),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: favourite ? 'Remove favourite' : 'Add favourite',
                onPressed: () => state.toggleFavourite(workout.id),
                icon: Icon(
                  favourite
                      ? Icons.bookmark_rounded
                      : Icons.bookmark_border_rounded,
                  color: favourite ? context.accent : context.inkColor,
                  size: 21,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class DetailPage extends StatefulWidget {
  const DetailPage.studio(this.venue, {super.key})
    : workout = null,
      live = false;
  const DetailPage.workout(
    this.workout,
    this.venue, {
    super.key,
    this.live = false,
  });

  final Venue venue;
  final Workout? workout;
  final bool live;

  @override
  State<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage> {
  int _photoIndex = 0;

  @override
  Widget build(BuildContext context) {
    final studio = widget.workout == null;
    final live = widget.live;
    final venue = widget.venue;
    final workout = widget.workout;
    final title = workout?.title ?? venue.name;
    final image = workout?.image ?? venue.image;
    final state = context.workFit;
    final favourite = workout != null && state.favourites.contains(workout.id);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: systemBars(context, photo: true),
      child: Scaffold(
        body: ListView(
          padding: EdgeInsets.zero,
          children: [
            SizedBox(
              height: 309,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (live)
                    Photo(image, alignment: Alignment.topCenter)
                  else
                    PageView(
                      onPageChanged: (index) =>
                          setState(() => _photoIndex = index),
                      children: [
                        Photo(image, alignment: Alignment.topCenter),
                        Photo(studio ? 'strength' : 'profile_second'),
                        Photo(studio ? 'home' : 'core'),
                      ],
                    ),
                  const IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.black45,
                            Colors.transparent,
                            Colors.transparent,
                            Colors.black54,
                          ],
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: MediaQuery.paddingOf(context).top + 17,
                    left: 22,
                    right: 22,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _PhotoButton(
                          Icons.arrow_back_ios_new_rounded,
                          'Back',
                          () => Navigator.maybePop(context),
                        ),
                        _PhotoButton(
                          Icons.ios_share_rounded,
                          'Copy details',
                          () async {
                            await Clipboard.setData(
                              ClipboardData(
                                text: {title, venue.name}.join(' · '),
                              ),
                            );
                            if (context.mounted) {
                              showNotice(context, 'Details copied.');
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                  if (live)
                    Center(
                      child: _PhotoButton(
                        Icons.play_arrow_rounded,
                        'Play preview',
                        () => _livePreview(context, title, image),
                        large: true,
                      ),
                    )
                  else
                    Positioned(
                      bottom: 30,
                      left: 0,
                      right: 0,
                      child: PageDots(selected: _photoIndex),
                    ),
                  Positioned(
                    bottom: -1,
                    left: 0,
                    right: 0,
                    child: Container(
                      height: 19,
                      decoration: BoxDecoration(
                        color: context.canvas,
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(24),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 3, 24, 23),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (live) ...[
                    const PhotoBadge('●  Live Stream'),
                    const SizedBox(height: 14),
                  ],
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      if (workout != null)
                        IconButton(
                          tooltip: favourite
                              ? 'Remove favourite'
                              : 'Add favourite',
                          onPressed: () => state.toggleFavourite(workout.id),
                          icon: Icon(
                            favourite
                                ? Icons.bookmark_rounded
                                : Icons.bookmark_border_rounded,
                            color: context.accent,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _Fact(
                          studio
                              ? Icons.star_rounded
                              : live
                              ? Icons.podcasts_rounded
                              : Icons.place_rounded,
                          studio
                              ? 'Reviews'
                              : live
                              ? 'Aired on'
                              : 'Location',
                          studio
                              ? [venue.score, 'Great'].join(' ')
                              : live
                              ? 'August 22 at 8 PM'
                              : venue.name,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _Fact(
                          studio
                              ? Icons.event_available_outlined
                              : live
                              ? Icons.person_outline_rounded
                              : Icons.timer_outlined,
                          studio
                              ? 'This Week'
                              : live
                              ? 'Coached by'
                              : 'Duration',
                          studio
                              ? '10+ Bookings'
                              : live
                              ? workout!.trainer
                              : '32:15',
                        ),
                      ),
                    ],
                  ),
                  const Divider(height: 35),
                  const SectionTitle('About'),
                  const SizedBox(height: 7),
                  Text(
                    workoutAbout,
                    style: TextStyle(color: context.muted, height: 1.4),
                  ),
                ],
              ),
            ),
            if (!studio) _Metrics(category: workout!.category),
            if (studio) _Location(venue: venue),
            if (!studio && !live)
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 20, 24, 6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SectionTitle('Date and Time'),
                    const SizedBox(height: 9),
                    Row(
                      children: [
                        Expanded(
                          child: _Fact(
                            Icons.event_outlined,
                            MaterialLocalizations.of(context)
                                .formatShortDate(state.selectedDate),
                            workout!.time,
                          ),
                        ),
                        TextButton(
                          onPressed: () => showWorkFitSheet<void>(
                            context,
                            const _SchedulePicker(),
                          ),
                          child: const Text('Change'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            if (live)
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 21, 24, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SectionTitle('How to prepare'),
                    const SizedBox(height: 9),
                    for (final text in [
                      'Wear sneakers.',
                      'Clear a space around you for burpees and jumping jacks.',
                      'Make sure the device you are using is fully charged.',
                    ])
                      _Bullet(text, icon: Icons.circle_outlined),
                  ],
                ),
              ),
            const Padding(
              padding: EdgeInsets.fromLTRB(24, 21, 24, 30),
              child: _Safety(),
            ),
          ],
        ),
        bottomNavigationBar: live
            ? null
            : SafeArea(
                top: false,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: context.panel,
                    border: Border(top: BorderSide(color: context.border)),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 10, 24, 12),
                    child: studio
                        ? ActionButton(
                            'View classes',
                            () =>
                                context.open(Screen.classes, arguments: venue),
                          )
                        : Row(
                            children: [
                              Expanded(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Total',
                                      style: TextStyle(
                                        color: context.muted,
                                        fontSize: 12,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    const Text(
                                      'IDR 589,000.00',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: ActionButton(
                                  'Reserve',
                                  () => context.open(
                                    Screen.checkout,
                                    arguments: ClassSelection(workout!, venue),
                                  ),
                                ),
                              ),
                            ],
                          ),
                  ),
                ),
              ),
      ),
    );
  }

  void _livePreview(BuildContext context, String title, String image) {
    showWorkFitSheet<void>(
      context,
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionTitle(title),
          const SizedBox(height: 13),
          SizedBox(
            height: 166,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(13),
              child: Photo(image),
            ),
          ),
          const SizedBox(height: 13),
          Text(
            'Live video preview · Playback is unavailable in the demo.',
            style: TextStyle(color: context.muted),
          ),
        ],
      ),
    );
  }
}

class _PhotoButton extends StatelessWidget {
  const _PhotoButton(this.icon, this.label, this.action, {this.large = false});
  final IconData icon;
  final String label;
  final VoidCallback action;
  final bool large;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: label,
    onPressed: action,
    style: IconButton.styleFrom(
      minimumSize: Size.square(large ? 62 : 43),
      foregroundColor: Colors.white,
      backgroundColor: ink.withValues(alpha: .65),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(large ? 32 : 12),
      ),
    ),
    icon: Icon(icon, size: large ? 35 : 20),
  );
}

class _Fact extends StatelessWidget {
  const _Fact(this.icon, this.label, this.value);
  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      CircleAvatar(
        radius: 17,
        backgroundColor: context.blush,
        child: Icon(icon, size: 17, color: context.accent),
      ),
      const SizedBox(width: 8),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: TextStyle(color: context.muted, fontSize: 11)),
            Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12),
            ),
          ],
        ),
      ),
    ],
  );
}

class _Metrics extends StatelessWidget {
  const _Metrics({required this.category});
  final String category;

  @override
  Widget build(BuildContext context) => Container(
    color: context.blush,
    padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
    child: Row(
      children: [
        for (final (icon, value, label) in [
          (Icons.sports_gymnastics_rounded, category, 'Activity'),
          (Icons.fitness_center_rounded, 'Barbell', 'Equipment'),
          (Icons.accessibility_new_rounded, 'Full Body', 'Body Focus'),
        ])
          Expanded(
            child: Column(
              children: [
                Icon(icon, color: context.accent, size: 25),
                const SizedBox(height: 7),
                Text(
                  value,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
                Text(
                  label,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: context.muted, fontSize: 11),
                ),
              ],
            ),
          ),
      ],
    ),
  );
}

class _Location extends StatelessWidget {
  const _Location({required this.venue});
  final Venue venue;

  @override
  Widget build(BuildContext context) => Padding(
    padding: gutter,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionTitle('Location'),
        const SizedBox(height: 8),
        Text(studioAddress, style: TextStyle(color: context.muted)),
        const SizedBox(height: 13),
        ClipRRect(
          borderRadius: BorderRadius.circular(13),
          child: SizedBox(
            height: 125,
            child: Stack(
              fit: StackFit.expand,
              children: [
                const Photo('map'),
                Center(
                  child: Icon(
                    Icons.place_rounded,
                    size: 36,
                    color: context.accent,
                  ),
                ),
              ],
            ),
          ),
        ),
        TextButton.icon(
          onPressed: () => showWorkFitSheet<void>(
            context,
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SectionTitle(venue.name),
                const SizedBox(height: 8),
                const Text(studioAddress),
                const SizedBox(height: 13),
                const SizedBox(height: 228, child: Photo('map')),
              ],
            ),
          ),
          icon: const Icon(Icons.map_outlined, size: 17),
          label: const Text('Open on maps'),
        ),
      ],
    ),
  );
}

class _SchedulePicker extends StatelessWidget {
  const _SchedulePicker();

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const SectionTitle('Class schedule'),
      const SizedBox(height: 14),
      WeekPicker(
        selected: context.workFit.selectedDate,
        onSelect: (day) {
          context.workFit.updateSearch(date: day);
          Navigator.maybePop(context);
        },
      ),
    ],
  );
}

class _Safety extends StatelessWidget {
  const _Safety();
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const SectionTitle('Safety & Cleanliness'),
      const SizedBox(height: 8),
      Text(safetyNote, style: TextStyle(color: context.muted, height: 1.35)),
      const SizedBox(height: 12),
      for (final text in [
        'Temperature checks',
        'Mask-wearing policies',
        'Extra sanitation',
        'Limited capacity',
        'Contactless check-in',
        'Social distancing',
      ])
        _Bullet(text, icon: Icons.check_circle_outline_rounded),
    ],
  );
}

class _Bullet extends StatelessWidget {
  const _Bullet(this.text, {required this.icon});
  final String text;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 7),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 15, color: context.accent),
        const SizedBox(width: 7),
        Expanded(child: Text(text, style: const TextStyle(fontSize: 13))),
      ],
    ),
  );
}
