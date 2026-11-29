import 'package:fitness_workout/app.dart';
import 'package:fitness_workout/core/session.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'Render and capture all Pixso screen states',
    (tester) async {
      await binding.convertFlutterSurfaceToImage();
      for (final screen in Screen.values) {
        final session = Session();
        if (screen == Screen.profile) session.premium = true;
        if (screen == Screen.emptyFavorites) session.favorites.clear();

        await tester.pumpWidget(
          FitnessApp(
            key: ValueKey(screen),
            initialScreen: screen,
            session: session,
          ),
        );
        await tester.pumpAndSettle();
        await tester.runAsync(() async {
          await Future.wait([
            for (final element in find.byType(Image).evaluate())
              precacheImage((element.widget as Image).image, element),
          ]);
          await Future<void>.delayed(const Duration(milliseconds: 350));
        });
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull, reason: screen.name);
        debugPrint('Capturing ${screen.name}');
        await binding.takeScreenshot(screen.name);

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpAndSettle();
        session.dispose();
      }
    },
    timeout: const Timeout(Duration(minutes: 6)),
  );
}
