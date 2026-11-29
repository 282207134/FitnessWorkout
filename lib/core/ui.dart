import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/catalog.dart';
import 'session.dart';

const ink = Color(0xff321c1c);
const ash = Color(0xff968989);
const rose = Color(0xffdcafa1);
const gold = Color(0xffa48f71);
const canvas = Color(0xfff6f6f6);
const line = Color(0xffe2e2e2);
const white = Colors.white;
const red = Color(0xffdf5656);

TextStyle serif(double size, [Color color = ink]) => TextStyle(
  fontFamily: 'SourceSerif',
  fontWeight: FontWeight.w600,
  fontSize: size,
  color: color,
  height: 1.23,
);

TextStyle body(double size, [Color color = ink]) => TextStyle(
  fontSize: size,
  color: color,
  height: 1.45,
  letterSpacing: size > 13 ? .25 : .1,
);

class Photo extends StatelessWidget {
  const Photo(
    this.name, {
    super.key,
    this.fit = BoxFit.cover,
    this.alignment = Alignment.center,
  });

  final String name;
  final BoxFit fit;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) => Image.asset(
    'assets/images/$name.webp',
    fit: fit,
    alignment: alignment,
    width: double.infinity,
    height: double.infinity,
    excludeFromSemantics: true,
  );
}

class KitIcon extends StatelessWidget {
  const KitIcon(this.name, {super.key, this.size = 24, this.color = ink});

  final String name;
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) => Image.asset(
    'assets/images/$name.png',
    width: size,
    height: size,
    color: color,
    excludeFromSemantics: true,
  );
}

class Avatar extends StatelessWidget {
  const Avatar({super.key, this.size = 64, this.image = 'avatar'});

  final double size;
  final String image;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: ClipOval(child: Photo(image)),
  );
}

class Surface extends StatelessWidget {
  const Surface({
    super.key,
    required this.child,
    this.background,
    this.bottom,
    this.color = canvas,
    this.lightStatus = false,
    this.avoidKeyboard = true,
  });

  final Widget child;
  final Widget? background;
  final Widget? bottom;
  final Color color;
  final bool lightStatus;
  final bool avoidKeyboard;

  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
    value: lightStatus ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
    child: Scaffold(
      backgroundColor: color,
      resizeToAvoidBottomInset: avoidKeyboard,
      body: Stack(
        fit: StackFit.expand,
        children: [
          ?background,
          SafeArea(
            minimum: const EdgeInsets.only(top: 32),
            child: Stack(
              fit: StackFit.expand,
              children: [
                child,
                if (bottom != null)
                  Align(alignment: Alignment.bottomCenter, child: bottom),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

class ActionButton extends StatelessWidget {
  const ActionButton(
    this.label,
    this.onPressed, {
    super.key,
    this.outlined = false,
    this.color = ink,
    this.icon,
    this.height = 56,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool outlined;
  final Color color;
  final IconData? icon;
  final double height;

  @override
  Widget build(BuildContext context) {
    final textColor = outlined ? color : white;
    final style = ButtonStyle(
      minimumSize: WidgetStatePropertyAll(Size(0, height)),
      shape: const WidgetStatePropertyAll(StadiumBorder()),
      padding: const WidgetStatePropertyAll(
        EdgeInsets.symmetric(horizontal: 20),
      ),
      textStyle: WidgetStatePropertyAll(serif(height < 42 ? 14 : 16)),
      foregroundColor: WidgetStatePropertyAll(
        onPressed == null && outlined ? ash : textColor,
      ),
      backgroundColor: outlined
          ? null
          : WidgetStatePropertyAll(onPressed == null ? ash : color),
      side: outlined
          ? WidgetStatePropertyAll(
              BorderSide(color: onPressed == null ? ash : color),
            )
          : null,
    );
    final content = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[Icon(icon, size: 18), const SizedBox(width: 8)],
        Flexible(child: Text(label, textAlign: TextAlign.center)),
      ],
    );
    return outlined
        ? OutlinedButton(onPressed: onPressed, style: style, child: content)
        : FilledButton(onPressed: onPressed, style: style, child: content);
  }
}

class GlyphButton extends StatelessWidget {
  const GlyphButton(
    this.icon,
    this.label,
    this.onPressed, {
    super.key,
    this.color = ink,
  });

  final IconData icon;
  final String label;
  final VoidCallback onPressed;
  final Color color;

  @override
  Widget build(BuildContext context) => IconButton(
    onPressed: onPressed,
    tooltip: label,
    icon: Icon(icon, color: color, size: 24),
  );
}

class PageHeader extends StatelessWidget {
  const PageHeader(
    this.title, {
    super.key,
    this.action,
    this.color = ink,
    this.compact = false,
  });

  final String title;
  final Widget? action;
  final Color color;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final back = GlyphButton(
      Icons.chevron_left,
      'Back',
      () => Navigator.maybePop(context),
      color: color,
    );
    if (compact) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Text(title, style: serif(20, color), textAlign: TextAlign.center),
            Align(alignment: Alignment.centerLeft, child: back),
            if (action != null)
              Align(alignment: Alignment.centerRight, child: action!),
          ],
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [back, ?action],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Text(title, style: serif(40, color)),
        ),
      ],
    );
  }
}

class Pill extends StatelessWidget {
  const Pill(
    this.label, {
    super.key,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    selected: selected,
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(22),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? ink : Colors.transparent,
          border: Border.all(color: selected ? ink : ash),
          borderRadius: BorderRadius.circular(22),
        ),
        child: Text(label, style: body(13, selected ? white : ash)),
      ),
    ),
  );
}

class Tag extends StatelessWidget {
  const Tag(this.label, {super.key, this.color = ink});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(20),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      child: Text(label, style: body(11, white)),
    ),
  );
}

class FeatureCard extends StatelessWidget {
  const FeatureCard({
    super.key,
    required this.label,
    required this.image,
    required this.onTap,
    this.subtitle,
    this.badge,
    this.progress,
    this.height = 240,
    this.width,
    this.titleSize = 20,
  });

  final String label;
  final String image;
  final String? subtitle;
  final Tag? badge;
  final double? progress;
  final VoidCallback onTap;
  final double height;
  final double? width;
  final double titleSize;

  @override
  Widget build(BuildContext context) => Container(
    width: width,
    height: height,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(8),
      boxShadow: const [
        BoxShadow(
          color: Color(0x300f0a07),
          blurRadius: 17,
          spreadRadius: -7,
          offset: Offset(0, 17),
        ),
      ],
    ),
    child: Material(
      borderRadius: BorderRadius.circular(8),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Photo(image),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.center,
                  colors: [Color(0x35000000), Colors.transparent],
                ),
              ),
            ),
            Positioned(
              top: 16,
              left: 16,
              right: 8,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: serif(titleSize, white),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (subtitle != null)
                    Text(
                      subtitle!,
                      style: body(16, white),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                ],
              ),
            ),
            if (badge != null) Positioned(left: 16, bottom: 16, child: badge!),
            if (progress != null)
              Positioned(
                left: 16,
                bottom: 16,
                child: SizedBox.square(
                  dimension: 40,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      CircularProgressIndicator(
                        value: progress,
                        color: white,
                        strokeWidth: 2,
                      ),
                      Center(
                        child: Text(
                          '${(progress! * 100).round()}%',
                          style: body(11, white),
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
  );
}

class CourseCard extends StatelessWidget {
  const CourseCard(
    this.course,
    this.onTap, {
    super.key,
    this.height = 240,
    this.width,
    this.small = false,
  });

  final CourseInfo course;
  final VoidCallback onTap;
  final double height;
  final double? width;
  final bool small;

  @override
  Widget build(BuildContext context) => FeatureCard(
    label: course.name,
    image: course.image,
    onTap: onTap,
    height: height,
    width: width,
    titleSize: small ? 16 : 20,
    subtitle: small ? null : '3,291 followers',
    badge: small
        ? null
        : Tag(
            course.premium ? 'PREMIUM' : 'NEW',
            color: course.premium ? gold : ink,
          ),
  );
}

class LessonTile extends StatelessWidget {
  const LessonTile(
    this.lesson,
    this.onTap, {
    super.key,
    this.number,
    this.total = 10,
  });

  final Lesson lesson;
  final VoidCallback onTap;
  final int? number;
  final int total;

  @override
  Widget build(BuildContext context) {
    final session = SessionScope.of(context);
    final saved = session.favorites.contains(lesson);
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            SizedBox(
              width: 96,
              height: 72,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: Photo(lesson.image),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (number != null)
                    Text(
                      '${number.toString().padLeft(2, '0')}/${total.toString().padLeft(2, '0')}',
                      style: body(11, rose),
                    ),
                  Text(lesson.name, style: serif(16)),
                  const SizedBox(height: 5),
                  Text(lesson.detail, style: body(13, ash)),
                ],
              ),
            ),
            GlyphButton(
              saved ? Icons.favorite : Icons.favorite_border,
              saved
                  ? 'Remove ${lesson.name} from favorites'
                  : 'Add ${lesson.name} to favorites',
              () => session.toggleFavorite(lesson),
            ),
          ],
        ),
      ),
    );
  }
}

class TabDock extends StatelessWidget {
  const TabDock(this.selected, this.onChanged, {super.key});

  final Category selected;
  final ValueChanged<Category> onChanged;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 14),
    decoration: const ShapeDecoration(
      color: white,
      shape: StadiumBorder(),
      shadows: [
        BoxShadow(
          color: Color(0x1d000000),
          blurRadius: 14,
          offset: Offset(0, 7),
        ),
      ],
    ),
    child: Material(
      type: MaterialType.transparency,
      shape: const StadiumBorder(),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final tab in Category.values)
              Semantics(
                selected: tab == selected,
                button: true,
                child: InkWell(
                  onTap: () => onChanged(tab),
                  child: SizedBox(
                    width: 55,
                    height: 56,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        KitIcon(
                          'nav_${tab.name}',
                          color: tab == selected ? rose : ash,
                        ),
                        Text(switch (tab) {
                          Category.course => 'Course',
                          Category.training => 'Training',
                          Category.profile => 'Profile',
                        }, style: body(11, tab == selected ? rose : ash)),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    ),
  );
}
