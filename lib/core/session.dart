import 'package:flutter/material.dart';

import '../data/catalog.dart';

enum Screen {
  onboarding,
  landing,
  login,
  loginFilled,
  faceId,
  forgotPassword,
  newPassword,
  passwordSet,
  signUp,
  personalInformation,
  signedUp,
  course,
  premium,
  courseDetails,
  courseList,
  search,
  courseComplete,
  training,
  trainingDetails,
  video,
  profile,
  settings,
  plans,
  particulars,
  myCourses,
  favorites,
  emptyFavorites;

  String get path => '/$name';
}

class Session extends ChangeNotifier {
  String firstName = 'Samantha';
  String lastName = 'Tan';
  String get fullName => '$firstName $lastName'.trim();
  bool premium = false;
  bool emailAlerts = true;
  bool smsAlerts = false;
  bool faceId = false;
  int height = 155;
  double weight = 55.5;
  final favorites = <Lesson>{poses[1], exercises[1]};
  final followed = <CourseInfo>{};
  final inProgress = <CourseInfo>{courses[0], courses[1], courses[2]};
  final completed = <CourseInfo>{};
  final activities = <String>['Running', 'Cycling', 'Swimming'];

  void update(VoidCallback change) {
    change();
    notifyListeners();
  }

  void toggleFavorite(Lesson lesson) => update(() {
    if (!favorites.remove(lesson)) favorites.add(lesson);
  });

  void finish(CourseInfo course) => update(() {
    inProgress.remove(course);
    completed.add(course);
  });
}

class SessionScope extends InheritedNotifier<Session> {
  const SessionScope({
    super.key,
    required Session session,
    required super.child,
  }) : super(notifier: session);

  static Session of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<SessionScope>()!.notifier!;
}

void open(BuildContext context, Screen screen, [Object? data]) {
  Navigator.of(context).pushNamed(screen.path, arguments: data);
}

void resetTo(BuildContext context, Screen screen) {
  Navigator.of(context).pushNamedAndRemoveUntil(screen.path, (_) => false);
}
