import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/session.dart';
import '../core/ui.dart';
import '../data/catalog.dart';
import 'auth.dart';

void openCourse(BuildContext context, CourseInfo course) {
  final session = SessionScope.of(context);
  if (course.premium && !session.premium) {
    open(context, Screen.premium, course);
  } else {
    open(context, Screen.courseDetails, course);
  }
}

class CatalogHome extends StatelessWidget {
  const CatalogHome({
    super.key,
    required this.training,
    this.bottom,
    this.showNotice = true,
  });

  final bool training;
  final bool showNotice;
  final Widget? bottom;

  @override
  Widget build(BuildContext context) => Surface(
    lightStatus: true,
    background: const Align(
      alignment: Alignment.topCenter,
      child: ClipRect(
        child: SizedBox(
          height: 32,
          child: Photo('hero', alignment: Alignment.topCenter),
        ),
      ),
    ),
    bottom: bottom,
    child: SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 92),
      child: Stack(
        children: [
          const Positioned(
            top: -32,
            left: 0,
            right: 0,
            height: 482,
            child: Photo('hero'),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: 248,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(30, 8, 18, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Semantics(
                            button: true,
                            label: 'Open profile',
                            child: InkWell(
                              borderRadius: BorderRadius.circular(24),
                              onTap: () => resetTo(context, Screen.profile),
                              child: const Avatar(size: 40),
                            ),
                          ),
                          if (!training && showNotice)
                            Flexible(
                              child: SizedBox(
                                width: 186,
                                height: 40,
                                child: FilledButton(
                                  onPressed: () =>
                                      open(context, Screen.courseList),
                                  style: FilledButton.styleFrom(
                                    backgroundColor: ink,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      const KitIcon('nav_course', color: white),
                                      const SizedBox(width: 5),
                                      Flexible(
                                        child: Text(
                                          'New course added',
                                          style: body(11, white),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          GlyphButton(
                            Icons.search,
                            'Search',
                            () => open(context, Screen.search),
                            color: white,
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: 200,
                        child: Text(
                          'Get into shape\nbefore the\nlockdown ends',
                          style: serif(24, white),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (training)
                const _TrainingSections()
              else
                const _CourseSections(),
            ],
          ),
        ],
      ),
    ),
  );
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.label, this.onOpen, {this.onPhoto = false});

  final String label;
  final VoidCallback onOpen;
  final bool onPhoto;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(left: 32, right: 24),
    child: SizedBox(
      height: 49,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(child: Text(label, style: serif(20))),
          TextButton(
            onPressed: onOpen,
            child: Text('View all', style: body(13, onPhoto ? white : rose)),
          ),
        ],
      ),
    ),
  );
}

class _CourseSections extends StatelessWidget {
  const _CourseSections();

  @override
  Widget build(BuildContext context) {
    const sections = [
      ('Popular', [0, 1]),
      ('Just For You', [2, 3]),
      ('Newly Added', [4]),
    ];
    return Column(
      children: [
        for (var i = 0; i < sections.length; i++) ...[
          if (i > 0) const SizedBox(height: 38),
          _SectionHeader(
            sections[i].$1,
            () => open(context, Screen.courseList, i == 0 ? 1 : 0),
            onPhoto: i == 0,
          ),
          _CardRail([
            for (final index in sections[i].$2)
              CourseCard(
                courses[index],
                () => openCourse(context, courses[index]),
                width: 168,
              ),
          ]),
        ],
      ],
    );
  }
}

class _TrainingSections extends StatelessWidget {
  const _TrainingSections();

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _SectionHeader(
        'Weekly Focus',
        () => _workoutList(context),
        onPhoto: true,
      ),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: WorkoutCard(workouts[0], height: 168, width: double.infinity),
      ),
      const SizedBox(height: 34),
      _SectionHeader('Jump Back In', () => _workoutList(context)),
      _CardRail([WorkoutCard(workouts[1], width: 168)]),
      const SizedBox(height: 26),
      _SectionHeader('Body Focus', () => _workoutList(context)),
      _CardRail([
        WorkoutCard(workouts[1], width: 168),
        WorkoutCard(workouts[2], width: 168),
      ]),
    ],
  );

  void _workoutList(BuildContext context) => showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (sheet) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final workout in workouts)
            ListTile(
              title: Text(workout.name, style: serif(20)),
              subtitle: const Text('30 mins'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                Navigator.pop(sheet);
                open(context, Screen.trainingDetails, workout);
              },
            ),
        ],
      ),
    ),
  );
}

class WorkoutCard extends StatelessWidget {
  const WorkoutCard(this.workout, {super.key, this.height = 176, this.width});

  final Workout workout;
  final double height;
  final double? width;

  @override
  Widget build(BuildContext context) => FeatureCard(
    label: workout.name,
    subtitle: '30 mins',
    image: workout.image,
    height: height,
    width: width,
    titleSize: 24,
    progress: workout.progress,
    onTap: () => open(context, Screen.trainingDetails, workout),
  );
}

class _CardRail extends StatelessWidget {
  const _CardRail(this.cards);

  final List<Widget> cards;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    clipBehavior: Clip.none,
    padding: const EdgeInsets.symmetric(horizontal: 32),
    child: Row(
      children: [
        for (int i = 0; i < cards.length; i++) ...[
          if (i != 0) const SizedBox(width: 16),
          cards[i],
        ],
      ],
    ),
  );
}

class CourseGrid extends StatelessWidget {
  const CourseGrid(this.items, {super.key, this.compact = false});

  final Iterable<CourseInfo> items;
  final bool compact;

  @override
  Widget build(BuildContext context) => GridView.count(
    crossAxisCount: 2,
    mainAxisSpacing: compact ? 36 : 40,
    crossAxisSpacing: 16,
    childAspectRatio: .70,
    shrinkWrap: true,
    physics: const NeverScrollableScrollPhysics(),
    children: [
      for (final course in items)
        CourseCard(course, () => openCourse(context, course)),
    ],
  );
}

class CourseListPage extends StatefulWidget {
  const CourseListPage({super.key, this.initial = 0, this.personal = false});

  final int initial;
  final bool personal;

  @override
  State<CourseListPage> createState() => _CourseListPageState();
}

class _CourseListPageState extends State<CourseListPage> {
  late int selection = widget.initial;

  @override
  Widget build(BuildContext context) {
    final session = SessionScope.of(context);
    final personal = widget.personal;
    final tabs = personal
        ? ['In-progress', 'Completed', if (widget.initial == 2) 'Followed']
        : ['Latest', 'Popular', 'Free', 'Premium'];
    final items = personal
        ? [session.inProgress, session.completed, session.followed][selection]
        : switch (selection) {
            1 => [courses[1], courses[0], ...courses.skip(2)],
            2 => courses.where((item) => !item.premium),
            3 => courses.where((item) => item.premium),
            _ => courses,
          };
    return Surface(
      child: ListView(
        padding: const EdgeInsets.only(bottom: 28),
        children: [
          PageHeader(
            'Courses',
            action: personal
                ? null
                : GlyphButton(
                    Icons.search,
                    'Search',
                    () => open(context, Screen.search),
                  ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 10, 20, 28),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (var i = 0; i < tabs.length; i++)
                  Pill(
                    tabs[i],
                    selected: selection == i,
                    onTap: () => setState(() => selection = i),
                  ),
              ],
            ),
          ),
          if (items.isEmpty)
            const Padding(
              padding: EdgeInsets.all(24),
              child: Text('No courses in this list yet.'),
            )
          else
            Padding(
              padding: EdgeInsets.symmetric(horizontal: personal ? 24 : 21),
              child: CourseGrid(items, compact: personal),
            ),
        ],
      ),
    );
  }
}

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final query = TextEditingController();

  @override
  void dispose() {
    query.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final keyword = query.text.trim().toLowerCase();
    final foundCourses = courses.where(
      (course) => course.name.toLowerCase().contains(keyword),
    );
    final foundLessons = {...poses, ...exercises}.where(
      (lesson) =>
          lesson.name.toLowerCase().contains(keyword) ||
          (keyword == 'core' && exercises.contains(lesson)),
    );
    return Surface(
      child: ListView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          Align(
            alignment: Alignment.centerRight,
            child: Padding(
              padding: const EdgeInsets.only(right: 14),
              child: GlyphButton(
                Icons.close,
                'Close',
                () => Navigator.maybePop(context),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: TextField(
              controller: query,
              autofocus: true,
              textInputAction: TextInputAction.search,
              onChanged: (_) => setState(() {}),
              style: serif(24),
              decoration: InputDecoration(
                hintText: 'Search',
                hintStyle: serif(24),
                suffixIcon: keyword.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Clear search',
                        onPressed: () => setState(query.clear),
                        icon: const Icon(Icons.clear),
                      ),
              ),
            ),
          ),
          const SizedBox(height: 22),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Text(
              keyword.isEmpty ? 'Popular courses' : 'Search results',
              style: serif(20),
            ),
          ),
          const SizedBox(height: 16),
          if (keyword.isEmpty) ...[
            _CardRail([
              for (final course in courses.take(3))
                CourseCard(
                  course,
                  () => openCourse(context, course),
                  height: 130,
                  width: 130,
                  small: true,
                ),
            ]),
            const SizedBox(height: 32),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Popular searches', style: serif(20)),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      for (final label in ['Core', 'Plank', 'HIIT', 'Pilates'])
                        Pill(
                          label,
                          selected: false,
                          onTap: () => setState(() => query.text = label),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ] else ...[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (foundCourses.isNotEmpty) CourseGrid(foundCourses),
                  for (final lesson in foundLessons)
                    LessonTile(
                      lesson,
                      () => open(context, Screen.video, lesson),
                    ),
                  if (foundCourses.isEmpty && foundLessons.isEmpty)
                    Text(
                      'No matches for “${query.text.trim()}”.',
                      style: body(16, ash),
                    ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class PremiumPreview extends StatelessWidget {
  const PremiumPreview({super.key, required this.course});

  final CourseInfo course;

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: [
      CatalogHome(
        training: false,
        showNotice: false,
        bottom: TabDock(Category.course, (_) {}),
      ),
      const ModalBarrier(color: Color(0xb30c0c0c)),
      Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 340),
            child: Material(
              color: white,
              borderRadius: BorderRadius.circular(8),
              clipBehavior: Clip.antiAlias,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Stack(
                    children: [
                      const SizedBox(
                        height: 196,
                        width: double.infinity,
                        child: Photo('premium'),
                      ),
                      Positioned(
                        top: 2,
                        right: 2,
                        child: GlyphButton(Icons.close, 'Close', () {
                          if (Navigator.canPop(context)) {
                            Navigator.pop(context);
                          } else {
                            resetTo(context, Screen.course);
                          }
                        }, color: white),
                      ),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 24, 20, 30),
                    child: Column(
                      children: [
                        Text('Subscribe to premium', style: serif(20, gold)),
                        const SizedBox(height: 8),
                        Text(
                          'Enjoy unlimited access to our premium content',
                          style: body(16),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        ActionButton(
                          r'Unlock Premium for $9.90',
                          () => open(context, Screen.plans, course),
                          color: gold,
                          outlined: true,
                          height: 40,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ],
  );
}

class CourseDetailsPage extends StatelessWidget {
  const CourseDetailsPage(this.course, {super.key});

  final CourseInfo course;

  @override
  Widget build(BuildContext context) {
    final session = SessionScope.of(context);
    final followed = session.followed.contains(course);
    final photo = course == courses.first ? 'yoga_header' : course.image;
    void preview(Lesson lesson) {
      session.update(() {
        if (!session.completed.contains(course)) session.inProgress.add(course);
      });
      open(context, Screen.video, (lesson, course));
    }

    return Surface(
      lightStatus: true,
      color: const Color(0xffdfe0e4),
      background: Align(
        alignment: Alignment.topCenter,
        child: SizedBox(
          height: 32,
          child: Photo(photo, alignment: Alignment.topCenter),
        ),
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 32),
        child: Stack(
          children: [
            Positioned(
              top: -32,
              left: 0,
              right: 0,
              height: 590,
              child: Photo(photo, alignment: Alignment.topCenter),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                PageHeader(
                  course.name,
                  color: white,
                  action: GlyphButton(
                    Icons.ios_share,
                    'Copy course name',
                    () async {
                      await Clipboard.setData(ClipboardData(text: course.name));
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Course name copied')),
                        );
                      }
                    },
                    color: white,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(left: 24, top: 8),
                  child: Row(
                    children: [
                      const _Followers(),
                      IconButton(
                        onPressed: () => session.update(() {
                          if (!session.followed.remove(course)) {
                            session.followed.add(course);
                          }
                        }),
                        tooltip: followed ? 'Unfollow' : 'Follow',
                        icon: Icon(
                          followed
                              ? Icons.check_circle_outline
                              : Icons.add_circle_outline,
                          color: white,
                          size: 30,
                        ),
                      ),
                      Text(
                        followed ? '3,292 Followers' : '3,291 Followers',
                        style: body(13, white),
                      ),
                    ],
                  ),
                ),
                SizedBox(
                  height: 246,
                  child: Center(
                    child: IconButton.outlined(
                      tooltip: 'Preview ${course.name}',
                      style: IconButton.styleFrom(
                        foregroundColor: white,
                        side: const BorderSide(color: white),
                      ),
                      onPressed: () => preview(poses.first),
                      icon: const Icon(Icons.play_arrow, size: 28),
                    ),
                  ),
                ),
                LayoutBuilder(
                  builder: (context, constraints) => SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Row(
                      children: [
                        for (final (index, level) in [
                          'Beginner',
                          'Intermediate',
                          'Advanced',
                        ].indexed)
                          Padding(
                            padding: const EdgeInsets.only(right: 10),
                            child: SizedBox(
                              width: constraints.maxWidth - 48,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '0${index + 1}. $level',
                                    style: serif(24, white),
                                  ),
                                  Text(
                                    '10 poses    |    45 mins',
                                    style: body(13, white),
                                  ),
                                  const SizedBox(height: 14),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 15,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0xeef9f9f9),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Column(
                                      children: [
                                        for (final (position, lesson)
                                            in poses.indexed)
                                          LessonTile(
                                            lesson,
                                            () => preview(lesson),
                                            number: position + 1,
                                          ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
                  child: ActionButton('Mark course complete', () {
                    session.finish(course);
                    open(context, Screen.courseComplete, course);
                  }, outlined: true),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Followers extends StatelessWidget {
  const _Followers();

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 80,
    height: 32,
    child: Stack(
      children: [
        for (final (i, member) in [
          'member_one',
          'member_two',
          'member_three',
        ].indexed)
          Positioned(
            left: i * 24,
            child: Avatar(size: 32, image: member),
          ),
      ],
    ),
  );
}

class CourseCompletePage extends StatelessWidget {
  const CourseCompletePage(this.course, {super.key});

  final CourseInfo course;

  @override
  Widget build(BuildContext context) => Surface(
    background: const Align(alignment: Alignment(.35, -.05), child: _Rings()),
    bottom: Padding(
      padding: const EdgeInsets.fromLTRB(48, 0, 48, 24),
      child: SizedBox(
        width: double.infinity,
        child: ActionButton(
          'Explore other courses',
          () => resetTo(context, Screen.course),
        ),
      ),
    ),
    child: ListView(
      padding: const EdgeInsets.fromLTRB(45, 50, 45, 100),
      children: [
        const Align(alignment: Alignment.centerLeft, child: SuccessMark()),
        const SizedBox(height: 44),
        Text('Congratulations', style: serif(24)),
        const SizedBox(height: 8),
        Text('You have completed this course', style: body(16)),
        const SizedBox(height: 24),
        Align(
          alignment: Alignment.centerLeft,
          child: CourseCard(
            course,
            () => openCourse(context, course),
            width: 168,
            small: true,
            height: 240,
          ),
        ),
      ],
    ),
  );
}

class _Rings extends StatelessWidget {
  const _Rings();

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: 420,
    child: Stack(
      alignment: Alignment.center,
      children: [
        for (final (size, opacity) in [
          (420.0, .10),
          (305.0, .15),
          (180.0, .50),
        ])
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: rose.withValues(alpha: opacity),
            ),
          ),
      ],
    ),
  );
}
