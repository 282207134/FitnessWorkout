import 'package:fitness_workout/app.dart';
import 'package:fitness_workout/core/session.dart';
import 'package:fitness_workout/data/catalog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<void> start(
    WidgetTester tester, {
    Screen screen = Screen.onboarding,
    Session? session,
  }) async {
    tester.view.physicalSize = const Size(375, 812);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    if (session != null) {
      addTearDown(() async {
        await tester.pumpWidget(const SizedBox.shrink());
        session.dispose();
      });
    }
    await tester.pumpWidget(
      FitnessApp(initialScreen: screen, session: session),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  testWidgets('Onboarding and valid login open the course tab', (tester) async {
    await start(tester);
    await tap(tester, find.text('Get Started Now'));
    await tap(tester, find.text('Already a member? Log in now'));
    final inputs = find.byType(TextField);
    final login = find.widgetWithText(FilledButton, 'Log in');
    expect(tester.widget<FilledButton>(login).onPressed, isNull);
    await tester.enterText(inputs.at(0), 'demo@example.com');
    await tester.enterText(inputs.at(1), 'workout');
    await tester.pumpAndSettle();
    await tap(tester, login);
    expect(find.text('Popular'), findsOneWidget);
    await tap(tester, find.text('Training'));
    expect(find.text('Weekly Focus'), findsOneWidget);
    await tap(tester, find.text('Profile'));
    expect(find.text('This Week’s Progress'), findsOneWidget);
  });

  testWidgets('Course follow, favorites and completion update the session', (
    tester,
  ) async {
    final session = Session();
    await start(tester, screen: Screen.course, session: session);
    await tap(tester, find.text('Yoga'));
    await tap(tester, find.byTooltip('Follow'));
    expect(session.followed, contains(courses.first));
    await tap(tester, find.byTooltip('Add Warm-up to favorites').hitTestable());
    expect(session.favorites, contains(poses.first));
    final complete = find.text('Mark course complete');
    await tester.ensureVisible(complete);
    await tester.pumpAndSettle();
    await tap(tester, complete);
    expect(find.text('Congratulations'), findsOneWidget);
    expect(session.completed, contains(courses.first));
    expect(session.inProgress, isNot(contains(courses.first)));
  });

  testWidgets('Search and removing favorites expose their correct states', (
    tester,
  ) async {
    await start(tester, screen: Screen.search);
    await tap(tester, find.text('Plank'));
    expect(find.text('Search results'), findsOneWidget);
    expect(find.byTooltip('Remove Plank from favorites'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(const FitnessApp(initialScreen: Screen.favorites));
    await tester.pumpAndSettle();
    await tap(tester, find.byTooltip('Remove Breathing from favorites'));
    await tap(tester, find.byTooltip('Remove Plank from favorites'));
    expect(find.text('Looks empty here...'), findsOneWidget);
    await tap(tester, find.text('Explore now'));
    expect(find.text('Popular'), findsOneWidget);
  });

  testWidgets('Premium preview changes the plan and opens the chosen course', (
    tester,
  ) async {
    final session = Session();
    await start(tester, screen: Screen.course, session: session);
    final hatha = find.text('Hatha Yoga');
    await tester.ensureVisible(hatha);
    await tester.pumpAndSettle();
    await tap(tester, hatha);
    expect(find.text('Subscribe to premium'), findsOneWidget);
    await tap(tester, find.text(r'Unlock Premium for $9.90'));
    await tap(tester, find.text('Premium'));
    await tap(tester, find.text('Confirm'));
    expect(session.premium, isTrue);
    expect(find.text('Hatha Yoga'), findsOneWidget);
    expect(find.byTooltip('Preview Hatha Yoga'), findsOneWidget);
  });

  testWidgets('A workout preview can play, pause and close', (tester) async {
    await start(tester, screen: Screen.training);
    await tap(tester, find.text('Abs'));
    await tap(tester, find.byTooltip('Play Knee Crunches'));
    await tap(
      tester,
      find.byWidgetPredicate(
        (widget) =>
            widget is Semantics &&
            widget.properties.label == 'Show playback controls',
      ),
    );
    await tap(tester, find.byTooltip('Play preview'));
    await tester.pump(const Duration(seconds: 2));
    expect(find.text('2:37 / 5:32'), findsOneWidget);
    await tap(tester, find.byTooltip('Pause preview'));
    await tap(tester, find.byTooltip('Close preview'));
    expect(find.text('Next'), findsOneWidget);
  });
}
