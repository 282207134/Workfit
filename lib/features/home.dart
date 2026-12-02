import 'package:flutter/material.dart';

import '../core/ui.dart';
import '../core/workfit_state.dart';
import '../data/catalog.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.workFit;
    void search([String category = '']) {
      state.updateSearch(activity: category, remote: false);
      context.selectTab(Screen.search);
    }

    return PageShell(
      tab: Screen.home,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(24, 19, 24, 20),
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Welcome',
                      style: TextStyle(color: context.muted, fontSize: 15),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      state.name,
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Notifications',
                style: IconButton.styleFrom(backgroundColor: context.panel),
                onPressed: () => context.open(Screen.notifications),
                icon: const Badge(
                  smallSize: 7,
                  backgroundColor: coral,
                  child: Icon(Icons.notifications_rounded),
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          InkWell(
            onTap: () => context.open(Screen.classDetail, arguments: bootcamp),
            borderRadius: BorderRadius.circular(17),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(17),
              child: SizedBox(
                height: 169,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    const Photo('home', alignment: Alignment(.43, -.1)),
                    const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Colors.black87,
                            Colors.black38,
                            Colors.transparent,
                          ],
                          stops: [0, .5, 1],
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const PhotoBadge(
                            'Last Class',
                            background: Colors.white,
                          ),
                          const Spacer(),
                          const Text(
                            'Gym 101',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 26,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 7),
                          Row(
                            children: [
                              const Avatar('trainer_jan', size: 27),
                              const SizedBox(width: 9),
                              const Expanded(
                                child: Text(
                                  'Jan Coper',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                              Stack(
                                alignment: Alignment.center,
                                children: [
                                  SizedBox(
                                    width: 35,
                                    height: 35,
                                    child: CircularProgressIndicator(
                                      value: .5,
                                      strokeWidth: 2,
                                      backgroundColor: Colors.white38,
                                      color: Colors.white,
                                    ),
                                  ),
                                  const Text(
                                    '50%',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 10,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 25),
          const SectionTitle('Workout Categories'),
          const SizedBox(height: 11),
          Row(
            children: [
              for (final (label, asset, color) in _categories)
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(right: label == 'More' ? 0 : 8),
                    child: _CategoryTile(
                      label,
                      asset,
                      color,
                      () => search(label == 'More' ? '' : label),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 25),
          SectionTitle('Most Popular', onMore: search),
          const SizedBox(height: 9),
          SizedBox(
            height: 226,
            child: ListView(
              scrollDirection: Axis.horizontal,
              clipBehavior: Clip.none,
              children: [
                TrainingCard(
                  'strength',
                  'Strength Training',
                  'Golden Gate',
                  badge: '★  4.9',
                  onTap: () => context.open(Screen.studio, arguments: gate),
                ),
                const SizedBox(width: 15),
                TrainingCard(
                  'bootcamp',
                  'Bootcamp Training',
                  'Athletic Club',
                  badge: '★  4.9',
                  onTap: () =>
                      context.open(Screen.classDetail, arguments: bootcamp),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

const _categories = [
  ('Strength', 'category_strength', Color(0xffffe5df)),
  ('Cycling', 'category_cycling', Color(0xffe7ebf6)),
  ('Stretching', 'category_stretch', Color(0xffffe8d5)),
  ('More', '', Color(0xffe7ebf6)),
];

class _CategoryTile extends StatelessWidget {
  const _CategoryTile(this.label, this.asset, this.color, this.onTap);
  final String label;
  final String asset;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: context.isDark ? context.panel : color,
    borderRadius: BorderRadius.circular(12),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: SizedBox(
        height: 87,
        child: Column(
          children: [
            Expanded(
              child: asset.isEmpty
                  ? const Icon(Icons.grid_view_rounded, size: 23)
                  : Padding(
                      padding: const EdgeInsets.only(top: 7),
                      child: Photo(asset, fit: BoxFit.contain),
                    ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(2, 2, 2, 8),
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class DiscoverPage extends StatelessWidget {
  const DiscoverPage({super.key});

  @override
  Widget build(BuildContext context) => PageShell(
    title: 'Discover',
    tab: Screen.discover,
    body: ListView(
      padding: const EdgeInsets.fromLTRB(24, 19, 24, 24),
      children: [
        SectionTitle(
          'Live Video',
          onMore: () {
            context.workFit.updateSearch(activity: '', remote: true);
            context.selectTab(Screen.search);
          },
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 204,
          child: ListView(
            scrollDirection: Axis.horizontal,
            clipBehavior: Clip.none,
            children: [
              for (var index = 0; index < liveWorkouts.length; index++) ...[
                TrainingCard(
                  liveWorkouts[index].image,
                  liveWorkouts[index].title,
                  liveWorkouts[index].trainer,
                  badge: '●  Live',
                  cornerText: const [
                    '1.2k watching',
                    '473 watching',
                    '325 watching',
                  ][index],
                  onTap: () => context.open(
                    Screen.liveDetail,
                    arguments: liveWorkouts[index],
                  ),
                ),
                const SizedBox(width: 14),
              ],
            ],
          ),
        ),
        const SizedBox(height: 21),
        SectionTitle('Featured Trainers', onMore: () => _showTrainers(context)),
        const SizedBox(height: 11),
        Row(
          children: [
            for (final (trainer, asset) in _trainers)
              Expanded(
                child: InkWell(
                  onTap: () => _showTrainers(context, selected: trainer),
                  borderRadius: BorderRadius.circular(12),
                  child: Column(
                    children: [
                      Avatar(asset, size: 53),
                      const SizedBox(height: 7),
                      Text(
                        trainer,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          children: [
            for (final category in ['Strength', 'HIIT', 'Yoga', 'Barre'])
              ActionChip(
                label: Text(category),
                visualDensity: VisualDensity.compact,
                labelStyle: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
                padding: const EdgeInsets.symmetric(horizontal: 1),
                backgroundColor: context.panel,
                side: BorderSide.none,
                onPressed: () {
                  context.workFit.updateSearch(
                    activity: category,
                    remote: false,
                  );
                  context.selectTab(Screen.search);
                },
              ),
          ],
        ),
        const SizedBox(height: 20),
        SectionTitle(
          'New Workouts',
          onMore: () => context.open(Screen.classes),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 184,
          child: ListView(
            scrollDirection: Axis.horizontal,
            clipBehavior: Clip.none,
            children: [
              for (final workout in newWorkouts) ...[
                TrainingCard(
                  workout.image,
                  workout.title,
                  [workout.category, 'Beginner'].join('  •  '),
                  width: 193,
                  cornerText: '32:15',
                  onTap: () =>
                      context.open(Screen.classDetail, arguments: workout),
                ),
                const SizedBox(width: 14),
              ],
            ],
          ),
        ),
      ],
    ),
  );

  void _showTrainers(BuildContext context, {String? selected}) {
    showWorkFitSheet<void>(
      context,
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionTitle(selected ?? 'Featured Trainers'),
          const SizedBox(height: 10),
          for (final (trainer, asset) in _trainers)
            if (selected == null || selected == trainer)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Avatar(asset),
                title: Text(trainer),
                subtitle: const Text('WorkFit trainer'),
                onTap: () {
                  Navigator.of(context).pop();
                  context.open(Screen.classes);
                },
              ),
        ],
      ),
    );
  }
}

const _trainers = [
  ('Robert Son', 'trainer_robert'),
  ('Jan Coper', 'trainer_jan'),
  ('Joy Wilson', 'trainer_joy'),
  ('Devon An', 'trainer_devon'),
];

class PhotoBadge extends StatelessWidget {
  const PhotoBadge(this.label, {super.key, this.background = coral});
  final String label;
  final Color background;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
    decoration: BoxDecoration(
      color: background,
      borderRadius: BorderRadius.circular(5),
    ),
    child: Text(
      label,
      style: const TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w700,
        color: ink,
      ),
    ),
  );
}

class TrainingCard extends StatelessWidget {
  const TrainingCard(
    this.image,
    this.title,
    this.subtitle, {
    super.key,
    required this.onTap,
    this.width = 235,
    this.badge,
    this.cornerText,
    this.trailing,
  });
  final String image;
  final String title;
  final String subtitle;
  final double width;
  final String? badge;
  final String? cornerText;
  final Widget? trailing;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: width,
    child: ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Photo(image),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.black12, Colors.transparent, Colors.black87],
                stops: [0, .35, 1],
              ),
            ),
          ),
          Material(
            color: Colors.transparent,
            child: Semantics(
              label: title,
              button: true,
              child: InkWell(onTap: onTap),
            ),
          ),
          if (badge != null)
            Positioned(
              left: 12,
              top: 12,
              child: IgnorePointer(child: PhotoBadge(badge!)),
            ),
          if (trailing != null) Positioned(right: 6, top: 6, child: trailing!),
          Positioned(
            left: 14,
            right: 12,
            bottom: 14,
            child: IgnorePointer(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w600,
                      height: 1.12,
                    ),
                  ),
                  const SizedBox(height: 7),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                          ),
                        ),
                      ),
                      if (cornerText != null)
                        Text(
                          cornerText!,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
