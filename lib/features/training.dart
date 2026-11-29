import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/session.dart';
import '../core/ui.dart';
import '../data/catalog.dart';

class TrainingDetailsPage extends StatefulWidget {
  const TrainingDetailsPage(this.workout, {super.key});

  final Workout workout;

  @override
  State<TrainingDetailsPage> createState() => _TrainingDetailsPageState();
}

class _TrainingDetailsPageState extends State<TrainingDetailsPage> {
  int level = 0;

  @override
  Widget build(BuildContext context) {
    final workout = widget.workout;
    final lessons = workout.lessons;
    final main = lessons[level % lessons.length];
    final remaining = lessons.where((lesson) => lesson != main).toList();
    final session = SessionScope.of(context);
    final saved = session.favorites.contains(main);
    return Surface(
      lightStatus: true,
      background: const Align(
        alignment: Alignment.topCenter,
        child: SizedBox(
          width: double.infinity,
          height: 339,
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xffdfbcb1), Color(0xfff4dad1)],
              ),
            ),
          ),
        ),
      ),
      child: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          PageHeader(
            workout.name,
            color: white,
            action: GlyphButton(
              Icons.ios_share,
              'Copy training name',
              () async {
                await Clipboard.setData(ClipboardData(text: workout.name));
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Training name copied')),
                  );
                }
              },
              color: white,
            ),
          ),
          SizedBox(
            height: 56,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              scrollDirection: Axis.horizontal,
              itemCount: 3,
              separatorBuilder: (_, _) => const SizedBox(width: 26),
              itemBuilder: (context, index) => InkWell(
                onTap: () => setState(() => level = index),
                child: Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '0${index + 1}. ${['Beginner', 'Intermediate', 'Advanced'][index]}',
                        style: serif(
                          24,
                          index == level ? white : const Color(0xffb78170),
                        ),
                      ),
                      if (index == level)
                        const SizedBox(
                          width: 118,
                          child: Divider(color: white, height: 11),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 30),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GestureDetector(
                  onTap: () => open(context, Screen.video, main),
                  child: SizedBox(
                    height: 168,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          Photo(level == 0 ? workout.image : main.image),
                          Center(
                            child: IconButton.filled(
                              tooltip: 'Play ${main.name}',
                              onPressed: () =>
                                  open(context, Screen.video, main),
                              style: IconButton.styleFrom(
                                backgroundColor: Colors.black26,
                                foregroundColor: white,
                              ),
                              icon: const Icon(Icons.play_arrow, size: 26),
                            ),
                          ),
                          Positioned(
                            top: 12,
                            right: 12,
                            child: SizedBox.square(
                              dimension: 32,
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(color: white),
                                ),
                                child: Center(
                                  child: Text(
                                    '${11 + level}',
                                    style: body(11, white),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(main.name, style: serif(20)),
                          Text(main.detail, style: body(13, ash)),
                        ],
                      ),
                    ),
                    GlyphButton(
                      saved ? Icons.favorite : Icons.favorite_border,
                      saved
                          ? 'Remove ${main.name} from favorites'
                          : 'Add ${main.name} to favorites',
                      () => session.toggleFavorite(main),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                const Divider(),
                Text('Next', style: serif(20)),
                for (final (i, lesson) in remaining.indexed)
                  LessonTile(
                    lesson,
                    () => open(context, Screen.video, lesson),
                    number: i + 2,
                    total: 6,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class VideoPage extends StatefulWidget {
  const VideoPage(this.lesson, {super.key, this.course});

  final Lesson lesson;
  final CourseInfo? course;

  @override
  State<VideoPage> createState() => _VideoPageState();
}

class _VideoPageState extends State<VideoPage> {
  static const length = 332;
  int seconds = 155;
  bool expanded = false;
  bool controls = false;
  Timer? clock;

  void seek(int position) {
    setState(() {
      seconds = position.clamp(0, length);
      if (seconds == length) {
        clock?.cancel();
        clock = null;
      }
    });
  }

  void toggle() {
    if (clock != null) {
      clock!.cancel();
      setState(() => clock = null);
    } else {
      setState(() {
        if (seconds == length) seconds = 0;
        clock = Timer.periodic(
          const Duration(seconds: 1),
          (_) => seek(seconds + 1),
        );
      });
    }
  }

  @override
  void dispose() {
    clock?.cancel();
    super.dispose();
  }

  String _time(int s) => '${s ~/ 60}:${(s % 60).toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final lesson = widget.lesson;
    final course = widget.course;
    final session = SessionScope.of(context);
    final image = lesson == exercises.first ? 'video' : lesson.image;
    return Surface(
      color: const Color(0xff191919),
      lightStatus: true,
      child: ListView(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 4, 12, 4),
            child: Row(
              children: [
                if (controls)
                  GlyphButton(
                    session.favorites.contains(lesson)
                        ? Icons.favorite
                        : Icons.favorite_border,
                    session.favorites.contains(lesson)
                        ? 'Remove from favorites'
                        : 'Add to favorites',
                    () => session.toggleFavorite(lesson),
                    color: white,
                  ),
                const Spacer(),
                GlyphButton(
                  Icons.close,
                  'Close preview',
                  () => Navigator.maybePop(context),
                  color: white,
                ),
              ],
            ),
          ),
          AspectRatio(
            aspectRatio: expanded ? .55 : 375 / 569,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Photo(image),
                Semantics(
                  button: true,
                  label: controls
                      ? 'Hide playback controls'
                      : 'Show playback controls',
                  child: GestureDetector(
                    onTap: () => setState(() => controls = !controls),
                    child: const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment(0, .72),
                          end: Alignment.bottomCenter,
                          colors: [Colors.transparent, Colors.black54],
                        ),
                      ),
                    ),
                  ),
                ),
                if (controls)
                  Center(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        GlyphButton(
                          Icons.replay_10,
                          'Back 10 seconds',
                          () => seek(seconds - 10),
                          color: white,
                        ),
                        const SizedBox(width: 12),
                        IconButton.outlined(
                          onPressed: toggle,
                          tooltip: clock == null
                              ? 'Play preview'
                              : 'Pause preview',
                          style: IconButton.styleFrom(
                            side: const BorderSide(color: white),
                            foregroundColor: white,
                            backgroundColor: Colors.black26,
                            fixedSize: const Size(54, 54),
                          ),
                          icon: Icon(
                            clock == null ? Icons.play_arrow : Icons.pause,
                            size: 28,
                          ),
                        ),
                        const SizedBox(width: 12),
                        GlyphButton(
                          Icons.forward_10,
                          'Forward 10 seconds',
                          () => seek(seconds + 10),
                          color: white,
                        ),
                      ],
                    ),
                  ),
                Positioned(
                  left: 24,
                  right: 8,
                  bottom: 21,
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(lesson.name, style: body(13, white)),
                            Text(
                              '${_time(seconds)} / ${_time(length)}',
                              style: body(11, white),
                            ),
                          ],
                        ),
                      ),
                      GlyphButton(
                        expanded ? Icons.fullscreen_exit : Icons.fullscreen,
                        expanded ? 'Restore preview size' : 'Expand preview',
                        () => setState(() => expanded = !expanded),
                        color: white,
                      ),
                    ],
                  ),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: -7,
                  child: SizedBox(
                    height: 28,
                    child: SliderTheme(
                      data: SliderTheme.of(context).copyWith(
                        padding: const EdgeInsets.symmetric(horizontal: 0),
                        trackHeight: 2,
                        thumbShape: const RoundSliderThumbShape(
                          enabledThumbRadius: 5,
                        ),
                      ),
                      child: Slider(
                        value: seconds.toDouble(),
                        max: length.toDouble(),
                        activeColor: rose,
                        inactiveColor: Colors.white70,
                        onChanged: (value) => seek(value.round()),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (course != null)
            Padding(
              padding: const EdgeInsets.all(24),
              child: ActionButton(
                'Mark course complete',
                () {
                  session.finish(course);
                  open(context, Screen.courseComplete, course);
                },
                outlined: true,
                color: white,
              ),
            ),
        ],
      ),
    );
  }
}
