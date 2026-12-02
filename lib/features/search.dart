import 'package:flutter/material.dart';

import '../core/ui.dart';
import '../core/workfit_state.dart';
import '../data/catalog.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key, this.calendar = false});
  final bool calendar;

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  TextEditingController? _query;
  bool _suggestions = false;
  DateTime? _calendarMonth;
  DateTime get _month => _calendarMonth ?? context.workFit.selectedDate;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _query ??= TextEditingController(text: context.workFit.category);
  }

  @override
  void dispose() {
    _query?.dispose();
    super.dispose();
  }

  void _submit(String value) {
    context.workFit.updateSearch(activity: value.trim());
    setState(() => _suggestions = false);
    FocusManager.instance.primaryFocus?.unfocus();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.workFit;
    final matches = _matchingVenues(
      state,
      useQuery: !_suggestions && !widget.calendar,
    );
    return PageShell(
      title: 'Search',
      tab: widget.calendar ? Screen.calendar : Screen.search,
      trailing: IconButton(
        tooltip: widget.calendar ? 'Find a venue' : 'Open calendar',
        onPressed: () => context.selectTab(
          widget.calendar ? Screen.search : Screen.calendar,
        ),
        icon: Icon(
          widget.calendar
              ? Icons.search_rounded
              : Icons.calendar_today_outlined,
          size: 20,
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(24, 17, 24, 20),
        children: [
          if (widget.calendar) ...[
            _calendar(state),
            const SizedBox(height: 18),
            const SectionTitle('Result'),
            const SizedBox(height: 9),
            _CalendarSummary(count: matches.length, online: state.online),
          ] else ...[
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Find a venue or activity',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                  ),
                ),
                PopupMenuButton<String>(
                  tooltip: 'Choose location',
                  onSelected: (value) => state.updateSearch(city: value),
                  itemBuilder: (context) => const [
                    PopupMenuItem(value: 'Malang', child: Text('Malang')),
                    PopupMenuItem(value: 'Ubud', child: Text('Ubud')),
                    PopupMenuItem(value: 'Jakarta', child: Text('Jakarta')),
                  ],
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 7),
                    child: Row(
                      children: [
                        Icon(
                          Icons.place_rounded,
                          size: 17,
                          color: context.accent,
                        ),
                        const SizedBox(width: 3),
                        Text(state.location),
                        const Icon(Icons.expand_more_rounded, size: 17),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: WorkFitField(
                    '',
                    _query!,
                    key: const Key('venue-query'),
                    hint: 'Search',
                    leading: const Icon(Icons.search, size: 19),
                    action: TextInputAction.search,
                    onChanged: (value) {
                      state.updateSearch(activity: value);
                      setState(() => _suggestions = value.trim().isNotEmpty);
                    },
                    onSubmitted: _submit,
                  ),
                ),
                const SizedBox(width: 9),
                IconButton(
                  tooltip: 'Filters',
                  onPressed: () {
                    FocusManager.instance.primaryFocus?.unfocus();
                    showWorkFitSheet<void>(context, const _FilterSheet());
                  },
                  style: IconButton.styleFrom(
                    minimumSize: const Size(49, 49),
                    backgroundColor: state.filtersApplied
                        ? context.blush
                        : context.panel,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(11),
                    ),
                  ),
                  icon: const Icon(Icons.tune_rounded),
                ),
              ],
            ),
            if (_suggestions) _suggestionPanel(),
            const SizedBox(height: 20),
            WeekPicker(
              selected: state.selectedDate,
              onSelect: (day) => state.updateSearch(date: day),
            ),
          ],
          const SizedBox(height: 19),
          SegmentBar(
            const ['Gym', 'Online'],
            state.online ? 1 : 0,
            (index) => state.updateSearch(remote: index == 1),
          ),
          const SizedBox(height: 17),
          if (matches.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 28),
              child: Center(child: Text('No venues match your search.')),
            ),
          for (final venue in matches)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: VenueTile(
                venue,
                () => context.open(Screen.studio, arguments: venue),
              ),
            ),
        ],
      ),
    );
  }

  Widget _suggestionPanel() {
    final query = _query!.text.trim().toLowerCase();
    final options = [
      ('Rhythmic Strength', rhythmic),
      ('Strength Training', bootcamp),
      for (final workout in classes.skip(1)) (workout.title, workout),
    ].where((item) => item.$1.toLowerCase().contains(query));
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Material(
        color: context.canvas,
        elevation: 4,
        shadowColor: Colors.black26,
        borderRadius: BorderRadius.circular(13),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (options.isNotEmpty) ...[
                const Padding(
                  padding: EdgeInsets.only(top: 3, bottom: 5),
                  child: Text(
                    'Activities',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
                for (final (label, workout) in options)
                  ListTile(
                    dense: true,
                    visualDensity: VisualDensity.compact,
                    contentPadding: EdgeInsets.zero,
                    title: Text(label),
                    onTap: () {
                      _submit(label);
                      context.open(
                        workout == rhythmic
                            ? Screen.liveDetail
                            : Screen.classDetail,
                        arguments: workout,
                      );
                    },
                  ),
                const Divider(),
              ],
              const Text(
                'Venues',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              for (final (name, distance, venue) in venueSuggestions)
                ListTile(
                  dense: true,
                  visualDensity: VisualDensity.compact,
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(
                    Icons.place_rounded,
                    color: context.accent,
                    size: 18,
                  ),
                  title: Text(name),
                  subtitle: Text(distance),
                  onTap: () {
                    _submit(venue.name);
                    context.open(Screen.studio, arguments: venue);
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _calendar(WorkFitState state) {
    final firstOffset = DateTime(_month.year, _month.month, 1).weekday % 7;
    final days = DateUtils.getDaysInMonth(_month.year, _month.month);
    final count = ((firstOffset + days + 6) ~/ 7) * 7;
    final title = MaterialLocalizations.of(context).formatMonthYear(_month);

    void changeMonth(int direction) {
      final next = DateTime(_month.year, _month.month + direction);
      setState(() => _calendarMonth = next);
      state.updateSearch(date: next);
    }

    return Column(
      children: [
        Row(
          children: [
            const Expanded(child: SectionTitle('Calendar')),
            IconButton(
              tooltip: 'Previous month',
              onPressed: () => changeMonth(-1),
              icon: const Icon(Icons.chevron_left_rounded),
            ),
            Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
            IconButton(
              tooltip: 'Next month',
              onPressed: () => changeMonth(1),
              icon: const Icon(Icons.chevron_right_rounded),
            ),
          ],
        ),
        const SizedBox(height: 7),
        Row(
          children: [
            for (final label in ['Su', 'Mo', 'Tu', 'We', 'Th', 'Fr', 'Sa'])
              Expanded(
                child: Center(
                  child: Text(
                    label,
                    style: TextStyle(color: context.muted, fontSize: 12),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 5),
        for (var start = 0; start < count; start += 7)
          Row(
            children: [
              for (var index = start; index < start + 7; index++)
                Expanded(
                  child: _calendarDay(
                    DateTime(
                      _month.year,
                      _month.month,
                      index - firstOffset + 1,
                    ),
                    state,
                  ),
                ),
            ],
          ),
      ],
    );
  }

  Widget _calendarDay(DateTime day, WorkFitState state) {
    final sameMonth = day.month == _month.month;
    final selected = sameMonth && DateUtils.isSameDay(day, state.selectedDate);
    return Semantics(
      selected: selected,
      button: sameMonth,
      child: InkWell(
        onTap: sameMonth ? () => state.updateSearch(date: day) : null,
        borderRadius: BorderRadius.circular(9),
        child: Container(
          height: 36,
          margin: const EdgeInsets.all(2),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? context.blush : null,
            borderRadius: BorderRadius.circular(9),
          ),
          child: Text(
            day.day.toString(),
            style: TextStyle(
              color: selected
                  ? context.accent
                  : sameMonth
                  ? context.inkColor
                  : context.muted.withValues(alpha: .55),
              fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
            ),
          ),
        ),
      ),
    );
  }
}

List<Venue> _matchingVenues(WorkFitState state, {required bool useQuery}) {
  final query = state.category.trim().toLowerCase();
  final radius = int.tryParse(state.distance.split(' ').first);
  return venues.where((venue) {
    if (venue.online != state.online) return false;
    if (useQuery &&
        query.isNotEmpty &&
        !venue.name.toLowerCase().contains(query) &&
        !venue.category.toLowerCase().contains(query)) {
      return false;
    }
    if (!state.filtersApplied) return true;
    final times = venue.hours.split('–').map((value) {
      final parts = value.split(':');
      return int.parse(parts.first) + int.parse(parts.last) / 60;
    }).toList();
    return venue.credits >= state.credits.start &&
        venue.credits <= state.credits.end &&
        (radius == null || venue.distance <= radius) &&
        times.first <= state.hours.end &&
        times.last >= state.hours.start;
  }).toList();
}

class _CalendarSummary extends StatelessWidget {
  const _CalendarSummary({required this.count, required this.online});
  final int count;
  final bool online;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: context.blush,
      borderRadius: BorderRadius.circular(12),
    ),
    child: Row(
      children: [
        Container(
          width: 39,
          height: 39,
          decoration: BoxDecoration(
            color: coral,
            borderRadius: BorderRadius.circular(9),
          ),
          child: const Icon(Icons.calendar_today_rounded, color: ink, size: 19),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                online ? '$count live venues' : '$count gyms open on this date',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              Text(
                'Go hit the gym and get stronger!',
                style: TextStyle(color: context.muted, fontSize: 12),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class WeekPicker extends StatelessWidget {
  const WeekPicker({super.key, required this.selected, required this.onSelect});
  final DateTime selected;
  final ValueChanged<DateTime> onSelect;

  @override
  Widget build(BuildContext context) {
    final firstDay = DateTime(
      selected.year,
      selected.month,
      selected.day - (selected.weekday - DateTime.friday) % 7,
    );
    return Row(
      children: [
        for (var index = 0; index < 7; index++)
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(right: index == 6 ? 0 : 5),
              child: Material(
                color: selected.weekday == (DateTime.friday + index - 1) % 7 + 1
                    ? context.blush
                    : context.panel,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(9),
                  side: BorderSide(
                    color:
                        selected.weekday ==
                            (DateTime.friday + index - 1) % 7 + 1
                        ? Colors.transparent
                        : context.border,
                  ),
                ),
                child: InkWell(
                  borderRadius: BorderRadius.circular(9),
                  onTap: () => onSelect(
                    DateTime(
                      firstDay.year,
                      firstDay.month,
                      firstDay.day + index,
                    ),
                  ),
                  child: SizedBox(
                    height: 57,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          const [
                            'Fri',
                            'Sat',
                            'Sun',
                            'Mon',
                            'Tue',
                            'Wed',
                            'Thu',
                          ][index],
                          style: TextStyle(color: context.muted, fontSize: 10),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          DateTime(
                            firstDay.year,
                            firstDay.month,
                            firstDay.day + index,
                          ).day.toString(),
                          style: TextStyle(
                            color:
                                selected.weekday ==
                                    (DateTime.friday + index - 1) % 7 + 1
                                ? context.accent
                                : context.inkColor,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class VenueTile extends StatelessWidget {
  const VenueTile(this.venue, this.onTap, {super.key});
  final Venue venue;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: context.panel,
    borderRadius: BorderRadius.circular(12),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(9),
        child: Row(
          children: [
            SizedBox(
              width: 83,
              height: 75,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Photo(venue.image),
              ),
            ),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    venue.name,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    [
                      venue.score,
                      'Great ·',
                      venue.reviews,
                      'Reviews',
                    ].join(' '),
                    style: TextStyle(color: context.muted, fontSize: 11),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Icon(
                        Icons.schedule_rounded,
                        size: 13,
                        color: context.accent,
                      ),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          venue.hours,
                          style: const TextStyle(fontSize: 11),
                        ),
                      ),
                      const SizedBox(width: 7),
                      const Text('60 min', style: TextStyle(fontSize: 11)),
                    ],
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.verified_rounded,
              color: Color(0xff00845a),
              size: 15,
            ),
          ],
        ),
      ),
    ),
  );
}

class _FilterSheet extends StatefulWidget {
  const _FilterSheet();
  @override
  State<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<_FilterSheet> {
  RangeValues? _time;
  RangeValues? _credits;
  String? _radius;
  static const distances = [
    'Auto',
    '1 Kilometre',
    '2 Kilometres',
    '5 Kilometres',
    '10 Kilometres',
  ];

  String _clock(double value) {
    final time = TimeOfDay(
      hour: value.floor(),
      minute: ((value % 1) * 60).round(),
    );
    return MaterialLocalizations.of(context)
        .formatTimeOfDay(time, alwaysUse24HourFormat: true);
  }

  @override
  Widget build(BuildContext context) {
    final state = context.workFit;
    final time = _time ?? state.hours;
    final credits = _credits ?? state.credits;
    final radius = _radius ?? state.distance;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Filters',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 25, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 20),
        _label('Time', [_clock(time.start), _clock(time.end)].join(' – ')),
        RangeSlider(
          values: time,
          min: 4,
          max: 23,
          divisions: 38,
          onChanged: (value) => setState(() => _time = value),
        ),
        _endpoints('4:00', '23:00'),
        const Divider(height: 31),
        _label(
          'Credits',
          [credits.start.toInt(), credits.end.toInt()].join(' – '),
        ),
        RangeSlider(
          values: credits,
          min: 0,
          max: 20,
          divisions: 20,
          onChanged: (value) => setState(() => _credits = value),
        ),
        _endpoints('0', '+20'),
        const Divider(height: 31),
        const SectionTitle('Distance'),
        const SizedBox(height: 7),
        Wrap(
          spacing: 6,
          runSpacing: 4,
          children: [
            for (final distance in distances)
              ChoiceChip(
                label: Text(distance),
                selected: radius == distance,
                onSelected: (_) => setState(() => _radius = distance),
              ),
          ],
        ),
        const SizedBox(height: 17),
        ActionButton('Apply filters', () {
          state.applyFilters(time, credits, radius);
          Navigator.pop(context);
        }),
      ],
    );
  }

  Widget _label(String title, String value) => Row(
    children: [
      Expanded(child: SectionTitle(title)),
      Text(
        value,
        style: TextStyle(color: context.accent, fontWeight: FontWeight.w600),
      ),
    ],
  );

  Widget _endpoints(String start, String end) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [Text(start), Text(end)],
  );
}
