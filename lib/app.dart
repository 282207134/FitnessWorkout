import 'package:flutter/material.dart';

import 'core/session.dart';
import 'core/ui.dart';
import 'data/catalog.dart';
import 'features/auth.dart';
import 'features/discovery.dart';
import 'features/profile.dart';
import 'features/training.dart';

class FitnessApp extends StatefulWidget {
  const FitnessApp({
    super.key,
    this.initialScreen = Screen.onboarding,
    this.session,
  });

  final Screen initialScreen;
  final Session? session;

  @override
  State<FitnessApp> createState() => _FitnessAppState();
}

class _FitnessAppState extends State<FitnessApp> {
  late final session = widget.session ?? Session();

  @override
  void dispose() {
    if (widget.session == null) session.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SessionScope(
    session: session,
    child: MaterialApp(
      title: 'Fitness Workout',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: ink,
        ).copyWith(primary: ink, surface: white, onSurface: ink),
        scaffoldBackgroundColor: canvas,
        fontFamily: 'Lato',
        inputDecorationTheme: const InputDecorationTheme(
          enabledBorder: UnderlineInputBorder(
            borderSide: BorderSide(color: ash),
          ),
          focusedBorder: UnderlineInputBorder(
            borderSide: BorderSide(color: ink, width: 1.5),
          ),
        ),
        dividerTheme: const DividerThemeData(
          color: line,
          space: 16,
          thickness: 1,
        ),
      ),
      builder: (context, child) => ColoredBox(
        color: const Color(0xffe9e4e0),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: child!,
          ),
        ),
      ),
      initialRoute: widget.initialScreen.path,
      onGenerateInitialRoutes: (_) => [
        _route(RouteSettings(name: widget.initialScreen.path)),
      ],
      onGenerateRoute: _route,
    ),
  );

  Route<void> _route(RouteSettings settings) {
    final screen = Screen.values.firstWhere(
      (screen) => screen.path == settings.name,
      orElse: () => Screen.onboarding,
    );
    final data = settings.arguments;
    final page = switch (screen) {
      Screen.onboarding ||
      Screen.landing => IntroPage(landing: screen == Screen.landing),
      Screen.login || Screen.loginFilled || Screen.faceId => LoginPage(
        filled: screen == Screen.loginFilled,
        faceId: screen == Screen.faceId,
      ),
      Screen.forgotPassword ||
      Screen.newPassword ||
      Screen.passwordSet => PasswordPage(screen: screen),
      Screen.signUp => const SignUpPage(),
      Screen.personalInformation => PersonalPage(
        name: data as (String, String)?,
      ),
      Screen.signedUp => const SignUpSuccess(),
      Screen.course => const _Home(Category.course),
      Screen.training => const _Home(Category.training),
      Screen.profile => const _Home(Category.profile),
      Screen.premium => PremiumPreview(
        course: data as CourseInfo? ?? courses[2],
      ),
      Screen.courseDetails => CourseDetailsPage(
        data as CourseInfo? ?? courses.first,
      ),
      Screen.courseList => CourseListPage(initial: data as int? ?? 0),
      Screen.search => const SearchPage(),
      Screen.courseComplete => CourseCompletePage(
        data as CourseInfo? ?? courses[2],
      ),
      Screen.trainingDetails => TrainingDetailsPage(
        data as Workout? ?? workouts.first,
      ),
      Screen.video => switch (data) {
        (final Lesson lesson, final CourseInfo course) => VideoPage(
          lesson,
          course: course,
        ),
        final Lesson lesson => VideoPage(lesson),
        _ => VideoPage(exercises.first),
      },
      Screen.settings => const SettingsPage(),
      Screen.plans => PlanPage(course: data as CourseInfo?),
      Screen.particulars => const PersonalPage(settings: true),
      Screen.myCourses => CourseListPage(
        initial: data as int? ?? 0,
        personal: true,
      ),
      Screen.favorites || Screen.emptyFavorites => const FavoritesPage(),
    };
    return MaterialPageRoute<void>(settings: settings, builder: (_) => page);
  }
}

class _Home extends StatefulWidget {
  const _Home(this.initial);

  final Category initial;

  @override
  State<_Home> createState() => _HomeState();
}

class _HomeState extends State<_Home> {
  late Category selected = widget.initial;

  @override
  Widget build(BuildContext context) {
    final dock = TabDock(selected, (tab) => setState(() => selected = tab));
    return switch (selected) {
      Category.course => CatalogHome(
        key: const PageStorageKey('course'),
        training: false,
        bottom: dock,
      ),
      Category.training => CatalogHome(
        key: const PageStorageKey('training'),
        training: true,
        bottom: dock,
      ),
      Category.profile => ProfilePage(
        key: const PageStorageKey('profile'),
        bottom: dock,
      ),
    };
  }
}
