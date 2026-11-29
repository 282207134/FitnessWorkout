enum Category { course, training, profile }

class CourseInfo {
  const CourseInfo(this.name, this.image, {this.premium = false});

  final String name;
  final String image;
  final bool premium;
}

const courses = [
  CourseInfo('Yoga', 'yoga'),
  CourseInfo('Pilates', 'pilates'),
  CourseInfo('Hatha Yoga', 'hatha', premium: true),
  CourseInfo('Hot Yoga', 'hot'),
  CourseInfo('Vinyasa Yoga', 'vinyasa', premium: true),
];

class Lesson {
  const Lesson(this.name, this.detail, this.image);

  final String name;
  final String detail;
  final String image;
}

const poses = [
  Lesson('Warm-up', '1:30 mins', 'warmup'),
  Lesson('Breathing', '3:30 mins', 'breathing'),
  Lesson('Sage Twist', '5:15 mins', 'sage'),
  Lesson('Seated Twist', '5:15 mins', 'twist'),
];

const exercises = [
  Lesson('Knee Crunches', '12 reps', 'crunches'),
  Lesson('Plank', '1:00 min', 'plank'),
  Lesson('Bridge', '12 reps', 'bridge'),
  Lesson('Crunches', '12 reps', 'crunches'),
];

class Workout {
  const Workout(this.name, this.image, this.lessons, {this.progress});

  final String name;
  final String image;
  final List<Lesson> lessons;
  final double? progress;
}

const workouts = [
  Workout('Abs', 'abs', exercises),
  Workout('Legs', 'legs', [
    Lesson('Jump Rope', '2:00 mins', 'legs'),
    Lesson('Squats', '12 reps', 'hips'),
    Lesson('Bridge', '12 reps', 'bridge'),
  ], progress: .3),
  Workout('Hips', 'hips', [
    Lesson('Squats', '12 reps', 'hips'),
    Lesson('Bridge', '12 reps', 'bridge'),
    Lesson('Seated Twist', '5:15 mins', 'twist'),
  ]),
];
