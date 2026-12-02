import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/ui.dart';
import '../core/workfit_state.dart';
import '../data/catalog.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key, required this.animate});
  final bool animate;

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    if (widget.animate) {
      _timer = Timer(const Duration(milliseconds: 1250), () {
        if (!mounted) return;
        Navigator.of(context).pushReplacementNamed(
          context.workFit.remembered ? Screen.home.name : Screen.intro.name,
        );
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
    value: systemBars(context, photo: true).copyWith(
      systemNavigationBarColor: context.isDark ? ink : coral,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
    child: Scaffold(
      backgroundColor: context.isDark ? ink : coral,
      body: CustomPaint(
        painter: const _SplashPattern(),
        child: SafeArea(
          child: Stack(
            fit: StackFit.expand,
            children: [
              const Center(
                child: Text(
                  'WorkFit',
                  style: TextStyle(
                    fontSize: 47,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ),
              Align(
                alignment: Alignment.bottomCenter,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(18, 0, 18, 14),
                  child: Text.rich(
                    const TextSpan(
                      text: 'By joining WorkFit, you agree to our ',
                      children: [
                        TextSpan(
                          text: 'Terms of Service',
                          style: TextStyle(
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ],
                    ),
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white, fontSize: 12),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _SplashPattern extends CustomPainter {
  const _SplashPattern();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final paint = Paint()..color = Colors.white.withValues(alpha: .075);
    canvas.drawPath(
      Path()
        ..moveTo(0, h * .56)
        ..lineTo(w, h * .56)
        ..lineTo(0, h * .79)
        ..close(),
      paint,
    );
    canvas.drawPath(
      Path()
        ..moveTo(0, h * .75)
        ..lineTo(w, h * .57)
        ..lineTo(w, h * .82)
        ..lineTo(0, h * .99)
        ..close(),
      paint,
    );
  }

  @override
  bool shouldRepaint(_SplashPattern oldDelegate) => false;
}

class IntroPage extends StatelessWidget {
  const IntroPage({super.key, this.welcome = false});
  final bool welcome;

  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
    value: systemBars(context, photo: true),
    child: Scaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          final imageHeight = math.max(360.0, constraints.maxHeight * .64);
          return Stack(
            children: [
              SizedBox(
                height: imageHeight,
                width: double.infinity,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Photo(
                      welcome ? 'intro_login' : 'intro',
                      alignment: Alignment.topCenter,
                    ),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.black26,
                            Colors.transparent,
                            context.canvas,
                          ],
                          stops: const [0, .56, 1],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SafeArea(
                child: SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(
                    24,
                    math.max(256, imageHeight * .75),
                    24,
                    18,
                  ),
                  child: Column(
                    children: [
                      Text(
                        welcome
                            ? 'The path to living strong and healthy'
                            : 'Healthy mind in a healthy body',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.w600,
                          height: 1.14,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        welcome
                            ? 'Login to access thousands of fitness classes and gyms, all in one app.'
                            : 'Thousands of fitness classes, gyms, and wellness, all in one app.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 15,
                          color: context.muted,
                          height: 1.45,
                        ),
                      ),
                      const SizedBox(height: 29),
                      PageDots(selected: welcome ? 1 : 0),
                      const SizedBox(height: 27),
                      ActionButton(
                        welcome ? 'Login' : 'Get started',
                        () => context.open(
                          welcome ? Screen.login : Screen.welcome,
                        ),
                      ),
                      const SizedBox(height: 14),
                      if (!welcome)
                        ActionButton(
                          'Login',
                          () => context.open(Screen.login),
                          secondary: true,
                        )
                      else
                        _AccountLink(
                          'Don’t have an account?',
                          'Register',
                          () => context.open(Screen.signUp),
                        ),
                    ],
                  ),
                ),
              ),
              if (!welcome)
                Positioned(
                  top: MediaQuery.paddingOf(context).top + 10,
                  right: 15,
                  child: TextButton(
                    style: TextButton.styleFrom(foregroundColor: Colors.white),
                    onPressed: () => context.open(Screen.welcome),
                    child: const Text('Skip'),
                  ),
                ),
            ],
          );
        },
      ),
    ),
  );
}

class PageDots extends StatelessWidget {
  const PageDots({super.key, required this.selected});
  final int selected;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      for (var index = 0; index < 3; index++)
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 2),
          height: 5,
          width: index == selected ? 19 : 5,
          decoration: BoxDecoration(
            color: selected == index
                ? coral
                : context.muted.withValues(alpha: .45),
            borderRadius: BorderRadius.circular(4),
          ),
        ),
    ],
  );
}

class _AccountLink extends StatelessWidget {
  const _AccountLink(this.question, this.label, this.onTap);
  final String question;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Wrap(
    alignment: WrapAlignment.center,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      Text(question, style: TextStyle(color: context.muted, fontSize: 13)),
      TextButton(
        onPressed: onTap,
        child: Text(label, style: TextStyle(color: context.accent)),
      ),
    ],
  );
}

String? _emailError(String? value) =>
    RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(value?.trim() ?? '')
    ? null
    : 'Enter a valid email';

String? _passwordError(String? value) =>
    (value?.length ?? 0) >= 6 ? null : 'Use at least 6 characters';

class AuthPage extends StatefulWidget {
  const AuthPage({super.key, required this.signUp});
  final bool signUp;

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _password = TextEditingController();
  bool _remember = false;
  bool _obscure = true;

  @override
  void dispose() {
    _email.dispose();
    _phone.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    if (widget.signUp) {
      context.open(
        Screen.verify,
        arguments: VerificationRequest(
          _phone.text.trim(),
          registration: true,
          remember: _remember,
        ),
      );
    } else {
      context.workFit.setRemembered(_remember);
      context.enterWorkFit();
    }
  }

  @override
  Widget build(BuildContext context) {
    final signUp = widget.signUp;
    return PageShell(
      body: ListView(
        padding: const EdgeInsets.fromLTRB(24, 10, 24, 32),
        children: [
          const Align(alignment: Alignment.centerLeft, child: BackButton()),
          const SizedBox(height: 21),
          Text(
            signUp ? 'Hi, Sign up for an account' : 'Hi, Welcome Back',
            style: const TextStyle(fontSize: 27, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Text(
            signUp
                ? 'Enter your email and password for login'
                : 'Login in to your account',
            style: TextStyle(color: context.muted, fontSize: 15),
          ),
          SizedBox(height: signUp ? 30 : 42),
          Form(
            key: _form,
            child: Column(
              children: [
                if (signUp) ...[
                  WorkFitField(
                    'Phone Number',
                    _phone,
                    key: const Key('auth-phone'),
                    hint: '+1 111-222-3344',
                    leading: const Icon(Icons.phone_outlined),
                    keyboardType: TextInputType.phone,
                    action: TextInputAction.next,
                    validator: (value) =>
                        (value ?? '').replaceAll(RegExp(r'\D'), '').length < 7
                        ? 'Enter your phone number'
                        : null,
                  ),
                  const SizedBox(height: 15),
                ],
                WorkFitField(
                  'Email',
                  _email,
                  key: const Key('auth-email'),
                  hint: 'Your email',
                  leading: const Icon(Icons.mail_outline_rounded),
                  keyboardType: TextInputType.emailAddress,
                  action: TextInputAction.next,
                  validator: _emailError,
                ),
                const SizedBox(height: 15),
                WorkFitField(
                  'Password',
                  _password,
                  key: const Key('auth-password'),
                  hint: 'Your password',
                  leading: const Icon(Icons.lock_outline_rounded),
                  obscure: _obscure,
                  validator: _passwordError,
                  action: TextInputAction.done,
                  onSubmitted: (_) => _submit(),
                  trailing: IconButton(
                    tooltip: _obscure ? 'Show password' : 'Hide password',
                    onPressed: () => setState(() => _obscure = !_obscure),
                    icon: Icon(
                      _obscure
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Row(
            children: [
              SizedBox(
                width: 32,
                child: Checkbox(
                  value: _remember,
                  onChanged: (value) =>
                      setState(() => _remember = value ?? false),
                ),
              ),
              const SizedBox(width: 5),
              Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => _remember = !_remember),
                  child: const Text(
                    'Remember me',
                    style: TextStyle(fontSize: 12),
                  ),
                ),
              ),
              TextButton(
                onPressed: () => context.open(Screen.forgot),
                child: Text(
                  'Forgot password?',
                  style: TextStyle(color: context.accent, fontSize: 12),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ActionButton(signUp ? 'Register' : 'Login', _submit),
          const SizedBox(height: 17),
          Row(
            children: [
              const Expanded(child: Divider()),
              const SizedBox(width: 12),
              Text(
                signUp ? 'Or login with' : 'Or sign up with',
                style: TextStyle(color: context.muted, fontSize: 12),
              ),
              const SizedBox(width: 12),
              const Expanded(child: Divider()),
            ],
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: () => showNotice(
              context,
              'Google sign-in is unavailable in the demo.',
            ),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(48),
              foregroundColor: context.inkColor,
              side: BorderSide(color: context.border),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(11),
              ),
            ),
            icon: const Text(
              'G',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: Color(0xff4285f4),
              ),
            ),
            label: Text(signUp ? 'Login with Google' : 'Sign up with Google'),
          ),
          _AccountLink(
            signUp ? 'Have an account?' : 'Don’t have an account?',
            signUp ? 'Login' : 'Register',
            () => Navigator.of(context).pushReplacementNamed(
              (signUp ? Screen.login : Screen.signUp).name,
            ),
          ),
        ],
      ),
    );
  }
}

class VerificationRequest {
  const VerificationRequest(
    this.destination, {
    this.registration = false,
    this.remember = false,
  });
  final String destination;
  final bool registration;
  final bool remember;
}

class VerificationPage extends StatefulWidget {
  const VerificationPage({super.key, required this.request});
  final VerificationRequest request;

  @override
  State<VerificationPage> createState() => _VerificationPageState();
}

class _VerificationPageState extends State<VerificationPage> {
  String _code = '';
  bool _invalid = false;
  static const letters = [
    '',
    'ABC',
    'DEF',
    'GHI',
    'JKL',
    'MNO',
    'PQRS',
    'TUV',
    'WXYZ',
  ];

  void _add(String digit) {
    setState(() {
      if (_code.length == 4) _code = '';
      _code += digit;
      _invalid = _code.length == 4 && _code != demoCode;
    });
    if (_code == demoCode) {
      if (widget.request.registration) {
        context.workFit.setRemembered(widget.request.remember);
        context.enterWorkFit();
      } else {
        Navigator.of(context).pushReplacementNamed(Screen.newPassword.name);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final destination = widget.request.destination;
    return PageShell(
      body: SafeArea(
        top: false,
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: IntrinsicHeight(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(24, 10, 24, 0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const BackButton(),
                          const SizedBox(height: 21),
                          const Text(
                            'Phone Verification',
                            style: TextStyle(
                              fontSize: 27,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 13),
                          Text(
                            'Your demo code is addressed to $destination',
                            style: TextStyle(
                              color: context.muted,
                              height: 1.45,
                            ),
                          ),
                          TextButton(
                            onPressed: () => Navigator.maybePop(context),
                            child: const Text('Change'),
                          ),
                          const SizedBox(height: 10),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              for (var index = 0; index < 4; index++)
                                Container(
                                  width: 49,
                                  height: 56,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: context.panel,
                                    border: Border.all(
                                      color: _code.length == index
                                          ? coral
                                          : context.border,
                                    ),
                                    borderRadius: BorderRadius.circular(11),
                                  ),
                                  child: Text(
                                    index < _code.length ? _code[index] : '',
                                    style: const TextStyle(
                                      fontSize: 25,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          if (_invalid)
                            Padding(
                              padding: const EdgeInsets.only(top: 12),
                              child: Text(
                                'Use $demoCode for the demo.',
                                style: TextStyle(color: context.accent),
                              ),
                            ),
                          Center(
                            child: _AccountLink(
                              'Didn’t receive code?',
                              'Resend',
                              () => showNotice(context, 'Demo code: $demoCode'),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    ColoredBox(
                      color: context.panel,
                      child: Padding(
                        padding: const EdgeInsets.all(8),
                        child: Column(
                          children: [
                            for (var row = 0; row < 3; row++)
                              Row(
                                children: [
                                  for (var column = 0; column < 3; column++)
                                    _digit(
                                      (row * 3 + column + 1).toString(),
                                      letters[row * 3 + column],
                                    ),
                                ],
                              ),
                            Row(
                              children: [
                                const Spacer(),
                                _digit('0', ''),
                                Expanded(
                                  child: IconButton(
                                    tooltip: 'Delete digit',
                                    onPressed: () => setState(() {
                                      if (_code.isNotEmpty) {
                                        _code = _code.substring(
                                          0,
                                          _code.length - 1,
                                        );
                                      }
                                      _invalid = false;
                                    }),
                                    icon: const Icon(
                                      Icons.backspace_outlined,
                                      size: 20,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _digit(String number, String letters) => Expanded(
    child: Padding(
      padding: const EdgeInsets.all(3),
      child: Material(
        color: context.canvas,
        borderRadius: BorderRadius.circular(7),
        child: InkWell(
          key: ValueKey('otp-$number'),
          borderRadius: BorderRadius.circular(7),
          onTap: () => _add(number),
          child: SizedBox(
            height: 47,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(number, style: const TextStyle(fontSize: 21, height: 1)),
                if (letters.isNotEmpty)
                  Text(
                    letters,
                    style: const TextStyle(fontSize: 8, letterSpacing: 1),
                  ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

class RecoveryPage extends StatefulWidget {
  const RecoveryPage({super.key, this.newPassword = false});
  final bool newPassword;

  @override
  State<RecoveryPage> createState() => _RecoveryPageState();
}

class _RecoveryPageState extends State<RecoveryPage> {
  final _form = GlobalKey<FormState>();
  final _first = TextEditingController();
  final _second = TextEditingController();
  bool _hidden = true;

  @override
  void dispose() {
    _first.dispose();
    _second.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    if (widget.newPassword) {
      showNotice(context, 'Demo password reset complete.');
      Navigator.of(context).pushNamedAndRemoveUntil(
        Screen.login.name,
        (route) => route.settings.name == Screen.welcome.name,
      );
    } else {
      context.open(
        Screen.verify,
        arguments: VerificationRequest(_first.text.trim()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final reset = widget.newPassword;
    return PageShell(
      body: ListView(
        padding: const EdgeInsets.fromLTRB(24, 10, 24, 28),
        children: [
          const Align(alignment: Alignment.centerLeft, child: BackButton()),
          const SizedBox(height: 22),
          Text(
            reset ? 'Enter New Password' : 'Forgot Password',
            style: const TextStyle(fontSize: 27, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),
          Text(
            reset
                ? 'Create a strong and unique password to protect your account.'
                : 'Please insert your email or phone number to receive a reset code.',
            style: TextStyle(color: context.muted, height: 1.45, fontSize: 15),
          ),
          const SizedBox(height: 28),
          Form(
            key: _form,
            child: Column(
              children: [
                WorkFitField(
                  reset ? 'New Password' : '',
                  _first,
                  hint: reset ? 'Enter new password' : 'Your email/phone',
                  obscure: reset && _hidden,
                  leading: reset ? const Icon(Icons.lock_outline) : null,
                  trailing: reset
                      ? IconButton(
                          tooltip: 'Toggle password visibility',
                          onPressed: () => setState(() => _hidden = !_hidden),
                          icon: Icon(
                            _hidden
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                          ),
                        )
                      : null,
                  validator: reset
                      ? _passwordError
                      : (value) {
                          final input = value?.trim() ?? '';
                          return _emailError(input) == null ||
                                  RegExp(r'^\+?[\d\s()-]{7,20}$')
                                      .hasMatch(input)
                              ? null
                              : 'Enter a valid email or phone number';
                        },
                ),
                if (reset) ...[
                  const SizedBox(height: 18),
                  WorkFitField(
                    'Confirm Password',
                    _second,
                    hint: 'Enter new password',
                    obscure: _hidden,
                    leading: const Icon(Icons.lock_outline),
                    validator: (value) =>
                        value == _first.text ? null : 'Passwords do not match',
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 29),
          ActionButton(reset ? 'Reset password' : 'Send code', _submit),
          if (!reset) _AccountLink('Didn’t receive code?', 'Resend', _submit),
        ],
      ),
    );
  }
}
