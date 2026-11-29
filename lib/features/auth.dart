import 'package:flutter/material.dart';

import '../core/session.dart';
import '../core/ui.dart';
import '../data/catalog.dart';

const _introDescription =
    'Access to yoga and pilates courses organised for your convenience';

class IntroPage extends StatefulWidget {
  const IntroPage({super.key, required this.landing});

  final bool landing;

  @override
  State<IntroPage> createState() => _IntroPageState();
}

class _IntroPageState extends State<IntroPage> {
  int page = 0;
  static const headlines = [
    'Personal\nguided courses',
    'Build a\ntraining routine',
    'See your\nprogress',
  ];

  void advance() {
    if (page == headlines.length - 1) {
      open(context, Screen.landing);
    } else {
      setState(() => page++);
    }
  }

  @override
  Widget build(BuildContext context) {
    final landing = widget.landing;
    return Surface(
      background: Photo(landing ? 'landing' : 'onboarding'),
      child: _AuthLayout(
        pinFooter: !landing,
        footer: landing
            ? TextButton(
                onPressed: () => open(context, Screen.login),
                child: const Text('Already a member? Log in now'),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TextButton(
                    onPressed: () => open(context, Screen.landing),
                    child: const Text('Skip'),
                  ),
                  Row(
                    children: [
                      for (var i = 0; i < headlines.length; i++)
                        Container(
                          width: 8,
                          height: 8,
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          decoration: BoxDecoration(
                            color: i == page ? ink : ash,
                            shape: BoxShape.circle,
                          ),
                        ),
                    ],
                  ),
                  TextButton.icon(
                    onPressed: advance,
                    iconAlignment: IconAlignment.end,
                    icon: const Icon(Icons.chevron_right, size: 16),
                    label: const Text('Next'),
                  ),
                ],
              ),
        children: [
          if (landing)
            for (final line in ['Personal', 'fitness', 'companion', 'at home'])
              Text(line, style: serif(40), maxLines: 1, softWrap: false)
          else
            Text(headlines[page], style: serif(40)),
          const SizedBox(height: 16),
          Text(_introDescription, style: body(20)),
          if (landing) ...[
            const Spacer(),
            ActionButton(
              'Sign Up',
              () => open(context, Screen.signUp),
              outlined: true,
            ),
            const SizedBox(height: 24),
            ActionButton(
              'Connect with Facebook',
              () => ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    'Facebook sign-in is unavailable in this demo.',
                  ),
                ),
              ),
              color: const Color(0xff0f4faf),
              icon: Icons.facebook,
            ),
            const SizedBox(height: 12),
          ] else ...[
            const SizedBox(height: 16),
            Align(
              alignment: Alignment.centerLeft,
              child: ActionButton(
                'Get Started Now',
                () => open(context, Screen.landing),
                outlined: true,
                height: 40,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _AuthLayout extends StatelessWidget {
  const _AuthLayout({
    required this.children,
    this.footer,
    this.top = 44,
    this.pinFooter = true,
    this.close = false,
  });

  final List<Widget> children;
  final Widget? footer;
  final double top;
  final bool pinFooter;
  final bool close;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => SingleChildScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: EdgeInsets.fromLTRB(48, top, 48, 20),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minHeight: (constraints.maxHeight - top - 20).clamp(
            0.0,
            double.infinity,
          ),
        ),
        child: IntrinsicHeight(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (close && children.isNotEmpty)
                Stack(
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(right: 42),
                      child: children.first,
                    ),
                    Positioned(
                      top: 0,
                      right: -9,
                      child: GlyphButton(
                        Icons.close,
                        'Close',
                        () => Navigator.maybePop(context),
                      ),
                    ),
                  ],
                ),
              ...close ? children.skip(1) : children,
              if (footer != null) ...[
                if (pinFooter) const Spacer(),
                const SizedBox(height: 16),
                Center(child: footer),
              ],
            ],
          ),
        ),
      ),
    ),
  );
}

class _EntryField extends StatefulWidget {
  const _EntryField(
    this.label,
    this.controller, {
    this.password = false,
    this.email = false,
    this.autofocus = false,
    this.onChanged,
  });

  final String label;
  final TextEditingController controller;
  final bool password;
  final bool email;
  final bool autofocus;
  final ValueChanged<String>? onChanged;

  @override
  State<_EntryField> createState() => _EntryFieldState();
}

class _EntryFieldState extends State<_EntryField> {
  bool show = false;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 72,
    child: Align(
      alignment: Alignment.topCenter,
      child: TextField(
        controller: widget.controller,
        autofocus: widget.autofocus,
        obscureText: widget.password && !show,
        keyboardType: widget.email ? TextInputType.emailAddress : null,
        textInputAction: TextInputAction.next,
        onChanged: widget.onChanged,
        autocorrect: !widget.password && !widget.email,
        style: body(14),
        decoration: InputDecoration(
          labelText: widget.label,
          labelStyle: serif(14, ash),
          floatingLabelStyle: serif(13),
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(vertical: 9),
          suffixIconConstraints: const BoxConstraints(
            minWidth: 40,
            minHeight: 38,
          ),
          suffixIcon: widget.password
              ? IconButton(
                  onPressed: () => setState(() => show = !show),
                  tooltip: show ? 'Hide password' : 'Show password',
                  padding: EdgeInsets.zero,
                  icon: Icon(
                    show
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    size: 18,
                  ),
                )
              : null,
        ),
      ),
    ),
  );
}

bool _validEmail(String email) =>
    RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(email.trim());

class LoginPage extends StatefulWidget {
  const LoginPage({super.key, this.filled = false, this.faceId = false});

  final bool filled;
  final bool faceId;

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  late final email = TextEditingController(
    text: widget.filled ? 'samantha@gmail.com' : '',
  );
  late final password = TextEditingController(
    text: widget.filled ? 'workout' : '',
  );

  @override
  void dispose() {
    email.dispose();
    password.dispose();
    super.dispose();
  }

  void facePreview() {
    showDialog<void>(
      context: context,
      barrierColor: Colors.transparent,
      builder: (context) => const FacePreview(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final name = SessionScope.of(context).firstName;
    final enabled = _validEmail(email.text) && password.text.length >= 6;
    final content = Surface(
      background: const Photo('login'),
      child: _AuthLayout(
        footer: TextButton(
          onPressed: () => open(context, Screen.signUp),
          child: const Text('New to us? Sign up now'),
        ),
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Avatar(),
              GlyphButton(Icons.close, 'Close', () {
                if (Navigator.canPop(context)) {
                  Navigator.pop(context);
                } else {
                  resetTo(context, Screen.landing);
                }
              }),
            ],
          ),
          const SizedBox(height: 14),
          Align(
            alignment: Alignment.centerLeft,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 229),
              child: Text('Welcome back, $name', style: serif(24)),
            ),
          ),
          const SizedBox(height: 23),
          _EntryField(
            'Email Address',
            email,
            email: true,
            onChanged: (_) => setState(() {}),
          ),
          SizedBox(
            height: 80,
            child: Stack(
              children: [
                _EntryField(
                  'Password',
                  password,
                  password: true,
                  onChanged: (_) => setState(() {}),
                ),
                Align(
                  alignment: Alignment.bottomRight,
                  child: TextButton(
                    onPressed: () => open(context, Screen.forgotPassword),
                    style: TextButton.styleFrom(padding: EdgeInsets.zero),
                    child: const Text('Forgot password?'),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          ActionButton(
            'Log in',
            enabled ? () => resetTo(context, Screen.course) : null,
          ),
          const SizedBox(height: 32),
          Center(
            child: Semantics(
              button: true,
              label: 'Face ID preview',
              child: InkWell(
                onTap: facePreview,
                customBorder: const CircleBorder(),
                child: Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: ink),
                  ),
                  alignment: Alignment.center,
                  child: const KitIcon('face', size: 28),
                ),
              ),
            ),
          ),
        ],
      ),
    );
    if (!widget.faceId) return content;
    return Stack(
      fit: StackFit.expand,
      children: [
        content,
        Positioned.fill(
          child: GestureDetector(
            onTap: () {
              if (Navigator.canPop(context)) {
                Navigator.pop(context);
              } else {
                resetTo(context, Screen.login);
              }
            },
            behavior: HitTestBehavior.opaque,
            child: const FacePreview(),
          ),
        ),
      ],
    );
  }
}

class FacePreview extends StatelessWidget {
  const FacePreview({super.key});

  @override
  Widget build(BuildContext context) => Align(
    alignment: const Alignment(0, -.22),
    child: Material(
      color: const Color(0xe4f4eded),
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(28, 16, 28, 14),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const KitIcon('face', size: 78, color: white),
            const SizedBox(height: 7),
            Text('Face ID', style: body(16, ash)),
          ],
        ),
      ),
    ),
  );
}

class SignUpPage extends StatefulWidget {
  const SignUpPage({super.key});

  @override
  State<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {
  final first = TextEditingController();
  final last = TextEditingController();
  final email = TextEditingController();
  final password = TextEditingController();

  @override
  void dispose() {
    for (final field in [first, last, email, password]) {
      field.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final enabled =
        first.text.trim().isNotEmpty &&
        last.text.trim().isNotEmpty &&
        _validEmail(email.text) &&
        password.text.length >= 6;
    void changed(String value) => setState(() {});

    return Surface(
      background: const Photo('login'),
      child: _AuthLayout(
        top: 54,
        close: true,
        children: [
          Text(
            'Sign up now and get access to 3 Premium courses!',
            style: serif(24),
          ),
          const SizedBox(height: 38),
          _EntryField('First Name', first, onChanged: changed),
          _EntryField('Last Name', last, onChanged: changed),
          _EntryField('Email Address', email, email: true, onChanged: changed),
          _EntryField('Password', password, password: true, onChanged: changed),
          const SizedBox(height: 18),
          ActionButton(
            'Set up',
            enabled
                ? () => open(context, Screen.personalInformation, (
                    first.text.trim(),
                    last.text.trim(),
                  ))
                : null,
          ),
          const SizedBox(height: 12),
          TextButton(
            onPressed: () => showDialog<void>(
              context: context,
              builder: (context) => AlertDialog(
                title: const Text('Terms of Use and Privacy Policy'),
                content: const Text(
                  'This demo uses the information you enter to display your profile for the current session.',
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Close'),
                  ),
                ],
              ),
            ),
            child: const Text('Terms of Use and Privacy Policy'),
          ),
        ],
      ),
    );
  }
}

class PersonalPage extends StatefulWidget {
  const PersonalPage({super.key, this.name, this.settings = false});

  final (String, String)? name;
  final bool settings;

  @override
  State<PersonalPage> createState() => _PersonalPageState();
}

class _PersonalPageState extends State<PersonalPage> {
  DateTime? birth;
  late int height;
  late double weight;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!initialized) {
      final session = SessionScope.of(context);
      height = session.height;
      weight = session.weight;
      initialized = true;
    }
  }

  bool initialized = false;

  @override
  Widget build(BuildContext context) {
    final settings = widget.settings;
    final session = SessionScope.of(context);
    final changed = height != session.height || weight != session.weight;
    final content = <Widget>[
      _Ruler(
        'Height (cm)',
        height.toString(),
        (amount) => setState(() => height = (height + amount).clamp(80, 240)),
      ),
      const SizedBox(height: 40),
      _Ruler(
        'Weight (kg)',
        weight.toStringAsFixed(1),
        (amount) =>
            setState(() => weight = (weight + amount * .5).clamp(20.0, 250.0)),
      ),
      if (settings) const Spacer() else const SizedBox(height: 42),
      ActionButton(
        settings ? 'Update' : 'Complete',
        (settings ? changed : birth != null)
            ? () {
                session.update(() {
                  session.height = height;
                  session.weight = weight;
                  final name = widget.name;
                  if (name != null) {
                    session.firstName = name.$1;
                    session.lastName = name.$2;
                  }
                });
                if (settings) {
                  Navigator.maybePop(context);
                } else {
                  resetTo(context, Screen.signedUp);
                }
              }
            : null,
      ),
    ];

    return Surface(
      color: settings ? white : canvas,
      background: settings ? null : const Photo('login'),
      child: Column(
        children: [
          if (settings)
            const Padding(
              padding: EdgeInsets.only(top: 16),
              child: PageHeader('Personal Particulars', compact: true),
            ),
          Expanded(
            child: _AuthLayout(
              top: settings ? 23 : 54,
              close: !settings,
              children: [
                if (!settings) ...[
                  Text('Almost there!', style: serif(24)),
                  Text('Tell us more about yourself', style: body(16)),
                  const SizedBox(height: 34),
                  TextButton(
                    style: TextButton.styleFrom(
                      alignment: Alignment.centerLeft,
                      padding: EdgeInsets.zero,
                    ),
                    onPressed: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: birth ?? DateTime(1995, 1, 1),
                        firstDate: DateTime(1900),
                        lastDate: DateTime.now(),
                      );
                      if (picked != null && mounted) {
                        setState(() => birth = picked);
                      }
                    },
                    child: Text(
                      birth == null
                          ? 'Date of Birth'
                          : MaterialLocalizations.of(
                              context,
                            ).formatFullDate(birth!),
                      style: serif(14, birth == null ? ash : ink),
                    ),
                  ),
                  const Divider(height: 1),
                  const SizedBox(height: 20),
                ],
                ...content,
              ],
            ),
          ),
          if (settings) const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _Ruler extends StatelessWidget {
  const _Ruler(this.label, this.value, this.onStep);

  final String label;
  final String value;
  final ValueChanged<int> onStep;

  @override
  Widget build(BuildContext context) {
    final weight = value.contains('.');
    final numeric = double.parse(value);
    String format(double n) => weight
        ? n.toStringAsFixed(n == n.roundToDouble() ? 0 : 1)
        : n.toStringAsFixed(0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: serif(14)),
        const SizedBox(height: 8),
        GestureDetector(
          onHorizontalDragEnd: (details) =>
              onStep(details.primaryVelocity! > 0 ? -1 : 1),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              TextButton(
                onPressed: () => onStep(-1),
                child: Text(
                  format(numeric - (weight ? .5 : 5)),
                  style: serif(16, ash),
                ),
              ),
              Text(value, style: serif(24)),
              TextButton(
                onPressed: () => onStep(1),
                child: Text(
                  format(numeric + (weight ? .5 : 5)),
                  style: serif(16, ash),
                ),
              ),
            ],
          ),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            for (int i = 0; i < 19; i++)
              Container(
                width: 1,
                height: i == 9
                    ? 36
                    : i % 3 == 0
                    ? 29
                    : 18,
                color: i == 9 ? ink : ash,
              ),
          ],
        ),
      ],
    );
  }
}

class PasswordPage extends StatefulWidget {
  const PasswordPage({super.key, required this.screen});

  final Screen screen;

  @override
  State<PasswordPage> createState() => _PasswordPageState();
}

class _PasswordPageState extends State<PasswordPage> {
  final field = TextEditingController();

  @override
  void dispose() {
    field.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final forgot = widget.screen == Screen.forgotPassword;
    final success = widget.screen == Screen.passwordSet;
    final valid = forgot ? _validEmail(field.text) : field.text.length >= 6;
    return Surface(
      child: _AuthLayout(
        top: success ? 58 : 44,
        children: [
          if (success) ...[
            const Align(
              alignment: Alignment.centerLeft,
              child: Icon(Icons.lock_reset_outlined, color: rose, size: 54),
            ),
            const SizedBox(height: 50),
            Text('All set!', style: serif(24)),
            const SizedBox(height: 8),
            Text(
              'You have successfully set your new password. Use your new password to login now.',
              style: body(16),
            ),
            const SizedBox(height: 52),
            ActionButton('Log in now', () => resetTo(context, Screen.login)),
          ] else ...[
            Row(
              children: [
                Expanded(
                  child: Text(
                    forgot ? 'Forgot password' : 'Set new password',
                    style: serif(24),
                  ),
                ),
                GlyphButton(
                  Icons.close,
                  'Close',
                  () => Navigator.maybePop(context),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              forgot
                  ? "Enter the email address that you used to sign up.\n\nWe'll send you an email with your username and a link to reset your password."
                  : 'Enter your new password below.',
              style: body(16),
            ),
            SizedBox(height: forgot ? 42 : 34),
            _EntryField(
              forgot ? 'Email Address' : 'Password',
              field,
              autofocus: true,
              email: forgot,
              password: !forgot,
              onChanged: (_) => setState(() {}),
            ),
            SizedBox(height: forgot ? 44 : 101),
            ActionButton(
              forgot ? 'Send' : 'Set',
              valid
                  ? () {
                      FocusScope.of(context).unfocus();
                      open(
                        context,
                        forgot ? Screen.newPassword : Screen.passwordSet,
                      );
                    }
                  : null,
            ),
          ],
        ],
      ),
    );
  }
}

class SignUpSuccess extends StatelessWidget {
  const SignUpSuccess({super.key});

  @override
  Widget build(BuildContext context) {
    final name = SessionScope.of(context).firstName;
    return Surface(
      bottom: Padding(
        padding: const EdgeInsets.fromLTRB(48, 0, 48, 24),
        child: SizedBox(
          width: double.infinity,
          child: ActionButton(
            'Explore now',
            () => resetTo(context, Screen.course),
          ),
        ),
      ),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(24, 50, 24, 105),
        children: [
          const Align(alignment: Alignment.centerLeft, child: SuccessMark()),
          const SizedBox(height: 44),
          Text('Welcome $name', style: serif(24)),
          const SizedBox(height: 8),
          Text(
            'We are glad to have you here. Get access to our exclusive content.',
            style: body(16),
          ),
          const SizedBox(height: 28),
          GridView.count(
            crossAxisCount: 2,
            mainAxisSpacing: 30,
            crossAxisSpacing: 16,
            childAspectRatio: .70,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              for (final course in courses.take(4))
                CourseCard(course, () => resetTo(context, Screen.course)),
            ],
          ),
        ],
      ),
    );
  }
}

class SuccessMark extends StatelessWidget {
  const SuccessMark({super.key});

  @override
  Widget build(BuildContext context) => Container(
    width: 56,
    height: 56,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      border: Border.all(color: rose),
    ),
    child: const Icon(Icons.check, color: rose, size: 34),
  );
}
