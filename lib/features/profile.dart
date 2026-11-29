import 'package:flutter/material.dart';

import '../core/session.dart';
import '../core/ui.dart';
import '../data/catalog.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key, this.bottom});

  final Widget? bottom;

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  bool time = false;
  DateTime week = DateTime(2020, 6, 7);

  static const calories = [164, 131, 87, 86, 229, 198, 235];
  static const minutes = [31, 25, 22, 18, 52, 42, 56];

  Future<void> addActivity(Session session) async {
    final kind = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (sheet) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Add Activity', style: serif(20)),
            for (final label in ['Running', 'Cycling', 'Swimming'])
              ListTile(
                leading: KitIcon(label.toLowerCase()),
                title: Text(label),
                onTap: () => Navigator.pop(sheet, label),
              ),
          ],
        ),
      ),
    );
    if (kind != null) session.update(() => session.activities.add(kind));
  }

  @override
  Widget build(BuildContext context) {
    final session = SessionScope.of(context);
    final locale = MaterialLocalizations.of(context);
    final end = week.add(const Duration(days: 6));
    final current = week == DateTime(2020, 6, 7);
    final values = current
        ? (time ? minutes : calories)
        : List<int>.filled(7, 0);
    return Surface(
      bottom: widget.bottom,
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          Stack(
            children: [
              Center(
                child: Padding(
                  padding: const EdgeInsets.only(top: 28),
                  child: Column(
                    children: [
                      const Avatar(),
                      const SizedBox(height: 10),
                      Text(session.fullName, style: serif(16)),
                      const SizedBox(height: 14),
                      if (session.premium)
                        const Tag('PREMIUM', color: gold)
                      else
                        InkWell(
                          onTap: () => open(context, Screen.plans),
                          child: const Tag('FREE', color: gold),
                        ),
                    ],
                  ),
                ),
              ),
              Positioned(
                top: 16,
                right: 11,
                child: GlyphButton(
                  Icons.settings_outlined,
                  'Settings',
                  () => open(context, Screen.settings),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 50),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: _Metric(
                    'Courses',
                    9 + session.inProgress.length + session.completed.length,
                    () => open(context, Screen.myCourses),
                  ),
                ),
                Expanded(
                  child: _Metric(
                    'Followed',
                    12 + session.followed.length,
                    () => open(context, Screen.myCourses, 2),
                  ),
                ),
                Expanded(
                  child: _Metric(
                    'Favorites',
                    session.favorites.length,
                    () => open(context, Screen.favorites),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 21),
          DecoratedBox(
            decoration: const BoxDecoration(
              color: white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
            child: Column(
              children: [
                const SizedBox(height: 23),
                Text('This Week’s Progress', style: serif(20)),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    GlyphButton(
                      Icons.chevron_left,
                      'Previous week',
                      () => setState(
                        () => week = week.subtract(const Duration(days: 7)),
                      ),
                    ),
                    Text(
                      '${locale.formatShortMonthDay(week)} - ${locale.formatShortMonthDay(end)} ${end.year}',
                      style: body(13),
                    ),
                    GlyphButton(
                      Icons.chevron_right,
                      'Next week',
                      () => setState(
                        () => week = week.add(const Duration(days: 7)),
                      ),
                    ),
                  ],
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Pill(
                      'kCal',
                      selected: !time,
                      onTap: () => setState(() => time = false),
                    ),
                    const SizedBox(width: 8),
                    Pill(
                      'Time',
                      selected: time,
                      onTap: () => setState(() => time = true),
                    ),
                  ],
                ),
                _WeekChart(values, unit: time ? 'minutes' : 'calories'),
                const Divider(height: 1, color: canvas),
                const SizedBox(height: 17),
                Text('Activities', style: serif(20)),
                const SizedBox(height: 8),
                Text(locale.formatFullDate(end), style: body(11)),
                const SizedBox(height: 8),
                if (current)
                  for (final activity in session.activities) _Activity(activity)
                else
                  const Padding(
                    padding: EdgeInsets.all(24),
                    child: Text('No activities this week.'),
                  ),
                Padding(
                  padding: const EdgeInsets.only(top: 18, bottom: 92),
                  child: ActionButton(
                    'Add Activity',
                    () => addActivity(session),
                    outlined: true,
                    height: 40,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric(this.label, this.count, this.onTap);

  final String label;
  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(10),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      child: Column(
        children: [
          Text('$count', style: serif(24, gold)),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(label, style: body(11, gold)),
          ),
        ],
      ),
    ),
  );
}

class _WeekChart extends StatelessWidget {
  const _WeekChart(this.values, {required this.unit});

  final List<int> values;
  final String unit;

  @override
  Widget build(BuildContext context) {
    const days = ['S', 'M', 'T', 'W', 'T', 'F', 'S'];
    final max = values.fold(1, (a, b) => a > b ? a : b);
    return Padding(
      padding: const EdgeInsets.fromLTRB(39, 22, 39, 18),
      child: SizedBox(
        height: 173,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            for (final (i, value) in values.indexed)
              Semantics(
                label: '${days[i]}, $value $unit',
                excludeSemantics: true,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('$value', style: body(11, i == 6 ? ink : rose)),
                    const SizedBox(height: 6),
                    Container(
                      width: 16,
                      height: 4 + 123 * value / max,
                      decoration: ShapeDecoration(
                        color: i == 6 ? ink : rose,
                        shape: const StadiumBorder(),
                      ),
                    ),
                    const SizedBox(height: 7),
                    Text(days[i], style: body(11, i == 6 ? ink : ash)),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Activity extends StatelessWidget {
  const _Activity(this.label);

  final String label;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 40),
    child: SizedBox(
      height: 62,
      child: Row(
        children: [
          KitIcon(label.toLowerCase()),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: body(13)),
                Text(
                  label == 'Swimming' ? '20 mins' : '45 mins | 4.8 KM',
                  style: body(11, rose),
                ),
              ],
            ),
          ),
          Text(
            label == 'Running' ? '-120 kCal' : '-115 kCal',
            style: body(13, red),
          ),
        ],
      ),
    ),
  );
}

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final session = SessionScope.of(context);
    return _SheetPage(
      'Settings',
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 18),
          child: Row(
            children: [
              Expanded(child: Text('Account', style: serif(16))),
              TextButton(
                onPressed: () => open(context, Screen.plans),
                child: Text('View plans', style: body(13, rose)),
              ),
            ],
          ),
        ),
        _PlanCard(
          premium: session.premium,
          selected: true,
          onTap: () => open(context, Screen.plans),
          height: 90,
        ),
        _SettingsSection('Profile', [
          _SettingsRow(
            'Personal particulars',
            onTap: () => open(context, Screen.particulars),
          ),
        ]),
        _SettingsSection('Notification', [
          _SettingsRow(
            'Email address',
            value: session.emailAlerts,
            onChange: (value) =>
                session.update(() => session.emailAlerts = value),
          ),
          _SettingsRow(
            'SMS',
            value: session.smsAlerts,
            onChange: (value) =>
                session.update(() => session.smsAlerts = value),
          ),
        ]),
        _SettingsSection('App Security', [
          _SettingsRow(
            'Change Password',
            onTap: () => open(context, Screen.newPassword),
          ),
          _SettingsRow(
            'Enable Face / Touch ID',
            value: session.faceId,
            onChange: (value) => session.update(() => session.faceId = value),
          ),
        ]),
        _SettingsSection('Others', [
          _SettingsRow(
            'Rate us',
            onTap: () => ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Thanks for trying Fitness Workout.'),
              ),
            ),
          ),
          const _SettingsRow('App version', detail: '1.0.0'),
        ]),
        Padding(
          padding: const EdgeInsets.only(top: 20),
          child: Center(
            child: ActionButton(
              'Log Out',
              () => resetTo(context, Screen.landing),
              outlined: true,
              color: ash,
              height: 38,
            ),
          ),
        ),
      ],
    );
  }
}

class PlanPage extends StatelessWidget {
  const PlanPage({super.key, this.course});

  final CourseInfo? course;

  Future<void> choose(
    BuildContext context,
    Session session,
    bool premium,
  ) async {
    if (session.premium == premium && course == null) return;
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(
          premium ? 'Preview Premium' : 'Switch to Free',
          style: serif(24),
        ),
        content: Text(
          premium
              ? 'Enable Premium for this demo session. No payment is taken.'
              : 'Use the Free plan for this demo session.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialog, true),
            child: const Text('Confirm'),
          ),
        ],
      ),
    );
    if (confirm != true || !context.mounted) return;
    session.update(() => session.premium = premium);
    final selectedCourse = course;
    if (premium && selectedCourse != null) {
      final navigator = Navigator.of(context);
      navigator.pop();
      navigator.pushReplacementNamed(
        Screen.courseDetails.path,
        arguments: selectedCourse,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final session = SessionScope.of(context);
    return _SheetPage(
      'Plans',
      children: [
        const SizedBox(height: 24),
        _PlanCard(
          premium: false,
          selected: !session.premium,
          onTap: () => choose(context, session, false),
        ),
        const SizedBox(height: 16),
        _PlanCard(
          premium: true,
          selected: session.premium,
          onTap: () => choose(context, session, true),
        ),
      ],
    );
  }
}

class _SheetPage extends StatelessWidget {
  const _SheetPage(this.title, {required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Surface(
    color: white,
    child: ListView(
      padding: const EdgeInsets.only(top: 12, bottom: 28),
      children: [
        PageHeader(title, compact: true),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: children,
          ),
        ),
      ],
    ),
  );
}

class _SettingsSection extends StatelessWidget {
  const _SettingsSection(this.label, this.children);

  final String label;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 24),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(label, style: serif(16)),
        const SizedBox(height: 8),
        for (final child in children) ...[
          const Divider(height: 1, color: canvas),
          child,
        ],
      ],
    ),
  );
}

class _SettingsRow extends StatelessWidget {
  const _SettingsRow(
    this.label, {
    this.onTap,
    this.detail,
    this.value,
    this.onChange,
  });

  final String label;
  final VoidCallback? onTap;
  final String? detail;
  final bool? value;
  final ValueChanged<bool>? onChange;

  @override
  Widget build(BuildContext context) => ListTile(
    onTap: onTap,
    contentPadding: EdgeInsets.zero,
    title: Text(label, style: body(13)),
    trailing: value != null
        ? Switch(
            value: value!,
            onChanged: onChange,
            activeThumbColor: white,
            activeTrackColor: ink,
          )
        : detail != null
        ? Text(detail!, style: body(11, ash))
        : const Icon(Icons.chevron_right, size: 21),
  );
}

class _PlanCard extends StatelessWidget {
  const _PlanCard({
    required this.premium,
    required this.selected,
    required this.onTap,
    this.height,
  });

  final bool premium;
  final bool selected;
  final VoidCallback onTap;
  final double? height;

  @override
  Widget build(BuildContext context) => Material(
    color: const Color(0xff8b5c40),
    borderRadius: BorderRadius.circular(8),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: SizedBox(
        height: height ?? (premium ? 178 : 75),
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (premium)
              const Photo('premium')
            else
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xffae8461), Color(0xff7c492f)],
                  ),
                ),
              ),
            if (premium)
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.transparent, Color(0x55411c06)],
                  ),
                ),
              ),
            Positioned(
              left: 24,
              right: 24,
              bottom: premium ? 17 : 16,
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          premium ? 'Premium' : 'Free',
                          style: serif(20, white),
                        ),
                        Text(
                          premium
                              ? 'Unlimited access to premium courses'
                              : 'Limited to 3 Premium courses',
                          style: body(11, white),
                        ),
                      ],
                    ),
                  ),
                  if (premium && !selected)
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(r'$9.99', style: serif(20, white)),
                        Text('per mth', style: body(11, white)),
                      ],
                    )
                  else
                    Icon(
                      selected
                          ? Icons.check_circle_outline
                          : Icons.circle_outlined,
                      color: white,
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class FavoritesPage extends StatelessWidget {
  const FavoritesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final session = SessionScope.of(context);
    return Surface(
      child: ListView(
        children: [
          const PageHeader('Favorites'),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
            child: session.favorites.isEmpty
                ? Padding(
                    padding: const EdgeInsets.fromLTRB(22, 64, 22, 0),
                    child: Column(
                      children: [
                        const Icon(
                          Icons.favorite_border,
                          size: 48,
                          color: rose,
                        ),
                        const SizedBox(height: 20),
                        Text('Looks empty here...', style: serif(24, ash)),
                        const SizedBox(height: 8),
                        Text(
                          'Explore our content now and start adding your favourite course and training here.',
                          style: body(16, ash),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 48),
                        SizedBox(
                          width: double.infinity,
                          child: ActionButton(
                            'Explore now',
                            () => resetTo(context, Screen.course),
                            outlined: true,
                            color: ash,
                          ),
                        ),
                      ],
                    ),
                  )
                : Column(
                    children: [
                      for (final lesson in session.favorites) ...[
                        LessonTile(
                          lesson,
                          () => open(context, Screen.video, lesson),
                        ),
                        const Divider(height: 1, color: line),
                      ],
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}
