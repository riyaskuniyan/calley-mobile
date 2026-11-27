import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

const _blue = Color(0xFF3862E8);
const _blueDark = Color(0xFF263969);
const _ink = Color(0xFF17191D);
const _muted = Color(0xFF777B83);
const _line = Color(0xFFD5DDE9);
const _canvas = Color(0xFFF5F7FA);
const _api = String.fromEnvironment(
  'CALLEY_API_URL',
  defaultValue: 'https://mock-api.calleyacd.com/api',
);
const _dialChannel = MethodChannel('com.calley.mobile/phone');

void main() => runApp(const CalleyApp());

class CalleyApp extends StatelessWidget {
  const CalleyApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Calley',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: _canvas,
      colorScheme: ColorScheme.fromSeed(seedColor: _blue, primary: _blue),
      fontFamily: 'Roboto',
      appBarTheme: const AppBarTheme(
        backgroundColor: _canvas,
        foregroundColor: _ink,
        elevation: 0,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        hintStyle: const TextStyle(color: _muted, fontSize: 14),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 15,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(11),
          borderSide: const BorderSide(color: _line),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(11),
          borderSide: const BorderSide(color: _line),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(11),
          borderSide: const BorderSide(color: _blue, width: 1.4),
        ),
      ),
    ),
    home: const LanguageScreen(),
  );
}

class Api {
  static Future<Map<String, dynamic>> post(
    String path,
    Map<String, dynamic> body,
  ) async {
    final client = HttpClient();
    try {
      final request = await client.postUrl(Uri.parse('$_api$path'));
      request.headers.contentType = ContentType.json;
      request.write(jsonEncode(body));
      final response = await request.close().timeout(
        const Duration(seconds: 20),
      );
      final text = await response.transform(utf8.decoder).join();
      dynamic decoded;
      try {
        decoded = jsonDecode(text);
      } catch (_) {
        decoded = <String, dynamic>{};
      }
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw Exception(
          decoded is Map
              ? decoded['message'] ?? 'Request failed (${response.statusCode})'
              : 'Request failed (${response.statusCode})',
        );
      }
      return decoded is Map<String, dynamic> ? decoded : <String, dynamic>{};
    } finally {
      client.close();
    }
  }

  static Future<dynamic> get(String path) async {
    final client = HttpClient();
    try {
      final request = await client.getUrl(Uri.parse('$_api$path'));
      final response = await request.close().timeout(
        const Duration(seconds: 20),
      );
      final text = await response.transform(utf8.decoder).join();
      if (response.statusCode < 200 || response.statusCode >= 300)
        throw Exception('Request failed (${response.statusCode})');
      return jsonDecode(text);
    } finally {
      client.close();
    }
  }
}

class CalleyUser {
  const CalleyUser({required this.id, required this.name, required this.email});
  final String id;
  final String name;
  final String email;
}

class CallList {
  const CallList({required this.id, required this.name});
  final String id;
  final String name;
  factory CallList.fromJson(Map<String, dynamic> value) => CallList(
    id: '${value['_id'] ?? value['id'] ?? ''}',
    name: '${value['name'] ?? 'Calling list'}',
  );
}

class LanguageChoice {
  const LanguageChoice(this.name, this.sample);
  final String name;
  final String sample;
}

const _languages = <LanguageChoice>[
  LanguageChoice('English', 'Hi'),
  LanguageChoice('Hindi', 'नमस्ते'),
  LanguageChoice('Bengali', 'হ্যালো'),
  LanguageChoice('Kannada', 'ನಮಸ್ಕಾರ'),
  LanguageChoice('Punjabi', 'ਸਤ ਸ੍ਰੀ ਅਕਾਲ'),
  LanguageChoice('Tamil', 'வணக்கம்'),
  LanguageChoice('Telugu', 'హలో'),
  LanguageChoice('French', 'Bonjour'),
  LanguageChoice('Spanish', 'Hola'),
];

class LanguageScreen extends StatefulWidget {
  const LanguageScreen({super.key});
  @override
  State<LanguageScreen> createState() => _LanguageScreenState();
}

class _LanguageScreenState extends State<LanguageScreen> {
  int _selected = 0;
  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 22),
        child: Column(
          children: [
            const Text(
              'Choose Your Language',
              style: TextStyle(fontSize: 19, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 14),
            Expanded(
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 14,
                ),
                decoration: _panel(radius: 20),
                child: ListView.builder(
                  itemCount: _languages.length,
                  itemBuilder: (context, index) {
                    final language = _languages[index];
                    return InkWell(
                      onTap: () => setState(() => _selected = index),
                      child: SizedBox(
                        height: 64,
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    language.name,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      color: _ink,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    language.sample,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      color: _muted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Radio<int>(
                              value: index,
                              groupValue: _selected,
                              activeColor: Colors.black,
                              onChanged: (v) =>
                                  setState(() => _selected = v ?? 0),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: 18),
            _primaryButton(
              'Select',
              () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SignUpScreen()),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});
  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _phone = TextEditingController();
  bool _agreed = false, _busy = false, _hidePassword = true;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (!_form.currentState!.validate()) return;
    if (!_agreed) {
      setState(() => _error = 'Please agree to the Terms and Conditions.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await Api.post('/auth/register', {
        'username': _name.text.trim(),
        'email': _email.text.trim(),
        'password': _password.text,
      });
      await Api.post('/auth/send-otp', {'email': _email.text.trim()});
      if (!mounted) return;
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => OtpScreen(
            email: _email.text.trim(),
            phone: '+91 ${_phone.text.trim()}',
          ),
        ),
      );
    } catch (e) {
      if (mounted) setState(() => _error = _friendly(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => _authScaffold(
    child: Column(
      children: [
        const _Logo(),
        const SizedBox(height: 25),
        Expanded(
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(18, 27, 18, 18),
            decoration: _panel(radius: 22),
            child: SingleChildScrollView(
              child: Form(
                key: _form,
                child: Column(
                  children: [
                    const Text(
                      'Welcome!',
                      style: TextStyle(
                        fontSize: 31,
                        fontWeight: FontWeight.w800,
                        color: Colors.black,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Please register to continue',
                      style: TextStyle(color: _muted, fontSize: 14),
                    ),
                    const SizedBox(height: 22),
                    _field(
                      controller: _name,
                      hint: 'Name',
                      icon: Icons.person_outline,
                      validator: (v) => v == null || v.trim().isEmpty
                          ? 'Enter your name'
                          : null,
                    ),
                    const SizedBox(height: 15),
                    _field(
                      controller: _email,
                      hint: 'Email address',
                      icon: Icons.mail_outline,
                      keyboard: TextInputType.emailAddress,
                      validator: (v) => v == null || !v.contains('@')
                          ? 'Enter a valid email address'
                          : null,
                    ),
                    const SizedBox(height: 15),
                    _field(
                      controller: _password,
                      hint: 'Password',
                      icon: Icons.lock_outline,
                      obscure: _hidePassword,
                      onIcon: () =>
                          setState(() => _hidePassword = !_hidePassword),
                      validator: (v) => v == null || v.length < 3
                          ? 'Password must be at least 3 characters'
                          : null,
                    ),
                    const SizedBox(height: 15),
                    _countryCode(),
                    const SizedBox(height: 15),
                    _field(
                      controller: _phone,
                      hint: 'Mobile number',
                      icon: Icons.phone_iphone_outlined,
                      keyboard: TextInputType.phone,
                      validator: (v) => v == null || v.trim().length < 7
                          ? 'Enter a valid mobile number'
                          : null,
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Checkbox(
                          value: _agreed,
                          onChanged: (v) =>
                              setState(() => _agreed = v ?? false),
                          visualDensity: VisualDensity.compact,
                        ),
                        const Text(
                          'I agree to the ',
                          style: TextStyle(fontSize: 13),
                        ),
                        GestureDetector(
                          onTap: () => _terms(context),
                          child: const Text(
                            'Terms and Conditions',
                            style: TextStyle(color: _blue, fontSize: 13),
                          ),
                        ),
                      ],
                    ),
                    if (_error != null) _ErrorText(_error!),
                    const SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text(
                          'Already have an account? ',
                          style: TextStyle(fontSize: 13),
                        ),
                        TextButton(
                          onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const SignInScreen(),
                            ),
                          ),
                          child: const Text(
                            'Sign In',
                            style: TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                      ],
                    ),
                    _primaryButton(
                      _busy ? 'Please wait…' : 'Sign Up',
                      _busy ? null : _register,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    ),
  );

  Widget _countryCode() => InkWell(
    onTap: () => _chooseCountry(context),
    child: Container(
      height: 51,
      padding: const EdgeInsets.symmetric(horizontal: 15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(11),
        border: Border.all(color: _line),
        boxShadow: _fieldShadow,
      ),
      child: const Row(
        children: [
          Text('🇮🇳', style: TextStyle(fontSize: 18)),
          SizedBox(width: 7),
          Text('+91', style: TextStyle(fontSize: 14)),
          Spacer(),
          Icon(Icons.chat_outlined, size: 19),
        ],
      ),
    ),
  );
}

class OtpScreen extends StatefulWidget {
  const OtpScreen({
    super.key,
    required this.email,
    required this.phone,
    this.passwordReset = false,
  });
  final String email;
  final String phone;
  final bool passwordReset;
  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  final _controllers = List.generate(6, (_) => TextEditingController());
  final _focus = List.generate(6, (_) => FocusNode());
  bool _busy = false;
  String? _error;
  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    for (final f in _focus) {
      f.dispose();
    }
    super.dispose();
  }

  String get _otp => _controllers.map((c) => c.text).join();

  Future<void> _verify() async {
    if (_otp.length != 6) {
      setState(() => _error = 'Enter the 6-digit verification code.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await Api.post('/auth/verify-otp', {'email': widget.email, 'otp': _otp});
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.passwordReset
                ? 'Code verified. Password reset is not supported by this API.'
                : 'Account verified. Please sign in.',
          ),
        ),
      );
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const SignInScreen()),
      );
    } catch (e) {
      if (mounted) setState(() => _error = _friendly(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _resend() async {
    try {
      await Api.post('/auth/send-otp', {'email': widget.email});
      if (mounted)
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('A new code has been sent.')),
        );
    } catch (e) {
      if (mounted) setState(() => _error = _friendly(e));
    }
  }

  @override
  Widget build(BuildContext context) => _authScaffold(
    child: Column(
      children: [
        const _Logo(),
        const SizedBox(height: 25),
        Expanded(
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(18, 55, 18, 22),
            decoration: _panel(radius: 22),
            child: Column(
              children: [
                const Text(
                  'Whatsapp OTP\nVerification',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 29,
                    fontWeight: FontWeight.w800,
                    color: Colors.black,
                    height: 1.2,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Please enter the code sent to your email\n${widget.email}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: _muted,
                    height: 1.4,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 27),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: List.generate(
                    6,
                    (i) => SizedBox(
                      width: 45,
                      height: 49,
                      child: TextField(
                        controller: _controllers[i],
                        focusNode: _focus[i],
                        keyboardType: TextInputType.number,
                        textAlign: TextAlign.center,
                        maxLength: 1,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                        ),
                        decoration: InputDecoration(
                          counterText: '',
                          contentPadding: EdgeInsets.zero,
                          filled: true,
                          fillColor: Colors.white,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(9),
                            borderSide: const BorderSide(color: _line),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(9),
                            borderSide: const BorderSide(color: _line),
                          ),
                        ),
                        onChanged: (v) {
                          if (v.isNotEmpty && i < 5)
                            _focus[i + 1].requestFocus();
                          if (v.isEmpty && i > 0) _focus[i - 1].requestFocus();
                        },
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  widget.phone,
                  style: const TextStyle(color: _ink, fontSize: 14),
                ),
                if (_error != null) ...[
                  const SizedBox(height: 12),
                  _ErrorText(_error!),
                ],
                const Spacer(),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      'Didn’t receive OTP code? ',
                      style: TextStyle(fontSize: 13),
                    ),
                    GestureDetector(
                      onTap: _resend,
                      child: const Text(
                        'Resend OTP',
                        style: TextStyle(
                          color: _blue,
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                _primaryButton(
                  _busy ? 'Verifying…' : 'Verify',
                  _busy ? null : _verify,
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});
  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false, _hidePassword = true;
  String? _error;
  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _signIn() async {
    if (!_form.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final result = await Api.post('/auth/login', {
        'email': _email.text.trim(),
        'password': _password.text,
      });
      final profile = result['user'] as Map<String, dynamic>? ?? {};
      if (!mounted) return;
      final user = CalleyUser(
        id: '${profile['_id'] ?? ''}',
        name: '${profile['username'] ?? 'Swati'}',
        email: '${profile['email'] ?? _email.text.trim()}',
      );
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => WelcomeScreen(user: user)),
        (_) => false,
      );
    } catch (e) {
      if (mounted) setState(() => _error = _friendly(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _forgot() async {
    if (!_email.text.contains('@')) {
      setState(() => _error = 'Enter your email address first.');
      return;
    }
    try {
      await Api.post('/auth/send-otp', {'email': _email.text.trim()});
      if (mounted)
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => OtpScreen(
              email: _email.text.trim(),
              phone: '',
              passwordReset: true,
            ),
          ),
        );
    } catch (e) {
      if (mounted) setState(() => _error = _friendly(e));
    }
  }

  @override
  Widget build(BuildContext context) => _authScaffold(
    child: Column(
      children: [
        const _Logo(),
        const SizedBox(height: 25),
        Expanded(
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(22, 78, 22, 24),
            decoration: _panel(radius: 22),
            child: Form(
              key: _form,
              child: Column(
                children: [
                  const Text(
                    'Welcome',
                    style: TextStyle(
                      fontSize: 31,
                      fontWeight: FontWeight.w800,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(height: 3),
                  const Text(
                    'Please sign-in to continue',
                    style: TextStyle(color: _muted, fontSize: 14),
                  ),
                  const SizedBox(height: 23),
                  _field(
                    controller: _email,
                    hint: 'Email address',
                    icon: Icons.mail_outline,
                    keyboard: TextInputType.emailAddress,
                    validator: (v) => v == null || !v.contains('@')
                        ? 'Enter a valid email address'
                        : null,
                  ),
                  const SizedBox(height: 16),
                  _field(
                    controller: _password,
                    hint: 'Password',
                    icon: Icons.lock_outline,
                    obscure: _hidePassword,
                    onIcon: () =>
                        setState(() => _hidePassword = !_hidePassword),
                    validator: (v) =>
                        v == null || v.isEmpty ? 'Enter your password' : null,
                  ),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: _forgot,
                      child: const Text(
                        'Forgot Password?',
                        style: TextStyle(
                          color: _ink,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ),
                  ),
                  if (_error != null) _ErrorText(_error!),
                  const Spacer(),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        'Don’t have an account? ',
                        style: TextStyle(fontSize: 13),
                      ),
                      TextButton(
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const SignUpScreen(),
                          ),
                        ),
                        child: const Text('Sign Up'),
                      ),
                    ],
                  ),
                  _primaryButton(
                    _busy ? 'Please wait…' : 'Sign In',
                    _busy ? null : _signIn,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key, required this.user});
  final CalleyUser user;
  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(22, 26, 22, 16),
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: _blue,
                borderRadius: BorderRadius.circular(18),
                boxShadow: _cardShadow,
              ),
              child: Row(
                children: [
                  const _Avatar(),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Hello ${user.name.split(' ').first}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Calley Personal',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              decoration: BoxDecoration(
                color: _blueDark,
                borderRadius: BorderRadius.circular(18),
              ),
              child: const Text(
                'If you are here for the first time then ensure that you have uploaded the list to call from Calley Web Panel hosted on https://app.getcalley.com',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  height: 1.45,
                ),
              ),
            ),
            Transform.translate(
              offset: const Offset(0, -1),
              child: Container(
                height: 220,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: const Color(0xFFEAF5F7),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: _line),
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    const Icon(
                      Icons.headset_mic_rounded,
                      size: 95,
                      color: Color(0xFF57A4B5),
                    ),
                    Container(
                      width: 88,
                      height: 62,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(.85),
                        borderRadius: BorderRadius.circular(9),
                      ),
                      child: const Center(
                        child: Text(
                          '2 MINUTE\nCHALLENGE',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: _blueDark,
                            fontWeight: FontWeight.w700,
                            height: 1.3,
                          ),
                        ),
                      ),
                    ),
                    const CircleAvatar(
                      radius: 24,
                      backgroundColor: Color(0xFFD95042),
                      child: Icon(
                        Icons.play_arrow_rounded,
                        color: Colors.white,
                        size: 34,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const Spacer(),
            _primaryButton(
              'Start Calling Now',
              () => Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => DashboardScreen(user: user)),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key, required this.user});
  final CalleyUser user;
  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  List<CallList> _lists = [];
  CallList? _active;
  int _pending = 0, _done = 0, _scheduled = 0;
  bool _loading = true, _detailLoading = false;
  String? _error;
  int _tab = 2;
  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final data = await Api.get(
        '/list?userId=${Uri.encodeQueryComponent(widget.user.id)}',
      );
      final rows = data is List
          ? data
          : data is Map && data['lists'] is List
          ? data['lists'] as List
          : data is Map && data['_id'] != null
          ? [data]
          : <dynamic>[];
      final lists = rows
          .whereType<Map<String, dynamic>>()
          .map(CallList.fromJson)
          .toList();
      if (mounted)
        setState(() {
          _lists = lists;
          _active = lists.isEmpty ? null : lists.first;
        });
      if (lists.isNotEmpty) await _loadDetails(lists.first);
    } catch (e) {
      if (mounted) setState(() => _error = _friendly(e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _loadDetails(CallList list) async {
    setState(() {
      _detailLoading = true;
      _active = list;
    });
    try {
      final data = await Api.get('/list/${Uri.encodeComponent(list.id)}');
      if (data is Map && mounted)
        setState(() {
          _pending = int.tryParse('${data['pending'] ?? 0}') ?? 0;
          _done = int.tryParse('${data['called'] ?? 0}') ?? 0;
          _scheduled = int.tryParse('${data['rescheduled'] ?? 0}') ?? 0;
        });
    } catch (e) {
      if (mounted) setState(() => _error = _friendly(e));
    } finally {
      if (mounted) setState(() => _detailLoading = false);
    }
  }

  int get _total => _pending + _done + _scheduled;
  @override
  Widget build(BuildContext context) => Scaffold(
    drawer: _drawer(context),
    appBar: AppBar(
      leading: Builder(
        builder: (context) => IconButton(
          onPressed: () => Scaffold.of(context).openDrawer(),
          icon: const Icon(Icons.menu_rounded, size: 25),
        ),
      ),
      title: const Text(
        'Dashboard',
        style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
      ),
      actions: [
        IconButton(
          onPressed: () => _info(
            context,
            'Help & support',
            'Visit app.getcalley.com for help with your calling lists.',
          ),
          icon: const Icon(Icons.support_agent_rounded),
        ),
        IconButton(
          onPressed: () =>
              _info(context, 'Notifications', 'You are all caught up.'),
          icon: const Icon(Icons.notifications_none_rounded),
        ),
        const SizedBox(width: 7),
      ],
    ),
    body: RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(18, 14, 18, 18),
        children: [
          _welcomeCard(),
          const SizedBox(height: 18),
          if (_loading)
            const SizedBox(
              height: 260,
              child: Center(child: CircularProgressIndicator()),
            )
          else if (_error != null && _lists.isEmpty)
            _emptyDashboard(context)
          else if (_lists.isEmpty)
            _emptyDashboard(context)
          else ...[
            _selectedListCard(context),
            const SizedBox(height: 18),
            SizedBox(
              height: 190,
              child: Center(
                child: _Donut(
                  pending: _pending,
                  done: _done,
                  scheduled: _scheduled,
                ),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _StatCard(
                    label: 'Pending',
                    value: _pending,
                    tint: const Color(0xFFFFF1D9),
                    color: const Color(0xFFF2AA4A),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _StatCard(
                    label: 'Done',
                    value: _done,
                    tint: const Color(0xFFE2F7E4),
                    color: const Color(0xFF41AC50),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _StatCard(
                    label: 'Schedule',
                    value: _scheduled,
                    tint: const Color(0xFFF0EAFE),
                    color: const Color(0xFF8052E8),
                  ),
                ),
              ],
            ),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: _ErrorText(_error!),
              ),
          ],
          const SizedBox(height: 18),
          _primaryButton(
            'Start Calling Now',
            _lists.isEmpty
                ? null
                : () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ContactListScreen(list: _active!),
                    ),
                  ),
          ),
        ],
      ),
    ),
    bottomNavigationBar: NavigationBar(
      height: 68,
      selectedIndex: _tab,
      onDestinationSelected: (index) {
        setState(() => _tab = index);
        if (index == 1) _showLists(context);
        if (index == 3)
          _info(
            context,
            'Call history',
            'Your completed calls are shown in the selected list.',
          );
        if (index == 4)
          _info(
            context,
            'Schedule',
            'Scheduled calls are shown in your selected list.',
          );
      },
      destinations: const [
        NavigationDestination(icon: Icon(Icons.home_outlined), label: 'Home'),
        NavigationDestination(
          icon: Icon(Icons.contact_page_outlined),
          label: 'Lists',
        ),
        NavigationDestination(
          icon: Icon(Icons.play_arrow_rounded),
          label: 'Call',
        ),
        NavigationDestination(icon: Icon(Icons.call_outlined), label: 'Calls'),
        NavigationDestination(
          icon: Icon(Icons.calendar_month_outlined),
          label: 'Schedule',
        ),
      ],
    ),
  );

  Widget _welcomeCard() => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: _blue,
      borderRadius: BorderRadius.circular(18),
      boxShadow: _cardShadow,
    ),
    child: Row(
      children: [
        const _Avatar(),
        const SizedBox(width: 11),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Hello ${widget.user.name.split(' ').first}',
                style: const TextStyle(color: Colors.white, fontSize: 13),
              ),
              const SizedBox(height: 3),
              const Text(
                'Welcome to Calley!',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 17,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );

  Widget _selectedListCard(BuildContext context) => InkWell(
    onTap: () => _showLists(context),
    borderRadius: BorderRadius.circular(19),
    child: Container(
      padding: const EdgeInsets.all(16),
      decoration: _panel(radius: 19),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _active?.name ?? 'Calling list',
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '$_total',
                      style: const TextStyle(
                        color: _blue,
                        fontWeight: FontWeight.w800,
                        fontSize: 29,
                      ),
                    ),
                    const Padding(
                      padding: EdgeInsets.only(left: 5, bottom: 5),
                      child: Text('CALLS', style: TextStyle(fontSize: 12)),
                    ),
                  ],
                ),
                if (_detailLoading) const LinearProgressIndicator(minHeight: 2),
              ],
            ),
          ),
          Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              color: _blue,
              borderRadius: BorderRadius.circular(17),
            ),
            child: Center(
              child: Text(
                (_active?.name.isNotEmpty ?? false)
                    ? _active!.name[0].toUpperCase()
                    : 'C',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 25,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );

  Widget _emptyDashboard(BuildContext context) => Container(
    height: 440,
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(19),
      border: Border.all(color: _line),
    ),
    child: Column(
      children: [
        Container(
          height: 55,
          decoration: const BoxDecoration(
            color: _blueDark,
            borderRadius: BorderRadius.vertical(top: Radius.circular(19)),
          ),
          child: const Center(
            child: Text(
              'LOAD NUMBER TO CALL',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                fontSize: 14,
              ),
            ),
          ),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              children: [
                const Text.rich(
                  TextSpan(
                    style: TextStyle(color: _ink, height: 1.5, fontSize: 14),
                    children: [
                      TextSpan(text: 'Visit '),
                      TextSpan(
                        text: 'https://app.getcalley.com',
                        style: TextStyle(color: _blue),
                      ),
                      TextSpan(
                        text: ' to upload numbers that you wish to call using Calley Mobile App.',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                const Expanded(child: Center(child: _UploadIllustration())),
                if (_error != null) _ErrorText(_error!),
                if (_error != null)
                  TextButton(onPressed: _load, child: const Text('Try again')),
              ],
            ),
          ),
        ),
      ],
    ),
  );

  Widget _drawer(BuildContext context) => Drawer(
    child: SafeArea(
      child: Column(
        children: [
          Container(
            height: 100,
            color: _blue,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                const _Avatar(),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${widget.user.name} • Personal',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        widget.user.email,
                        style: const TextStyle(
                          color: Color(0xFFDCE5FF),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              children: [
                const SizedBox(height: 10),
                _drawerTile(
                  context,
                  Icons.rocket_launch_outlined,
                  'Getting Started',
                  () => _info(
                    context,
                    'Getting Started',
                    'Upload a calling list at app.getcalley.com to begin.',
                  ),
                ),
                _drawerTile(
                  context,
                  Icons.cloud_sync_outlined,
                  'Sync Data',
                  _load,
                ),
                _drawerTile(
                  context,
                  Icons.grid_view_rounded,
                  'Gamification',
                  () => _info(
                    context,
                    'Gamification',
                    'Keep calling to build your streak.',
                  ),
                ),
                _drawerTile(
                  context,
                  Icons.support_agent_outlined,
                  'Send Logs',
                  () => _info(context, 'Send Logs', 'No logs to send.'),
                ),
                _drawerTile(
                  context,
                  Icons.settings_outlined,
                  'Settings',
                  () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const SettingsScreen()),
                  ),
                ),
                _drawerTile(
                  context,
                  Icons.headset_mic_outlined,
                  'Help?',
                  () => _info(
                    context,
                    'Help',
                    'Visit app.getcalley.com for support.',
                  ),
                ),
                _drawerTile(
                  context,
                  Icons.person_remove_outlined,
                  'Cancel Subscription',
                  () => _info(
                    context,
                    'Subscription',
                    'Manage your plan at app.getcalley.com.',
                  ),
                ),
                const Divider(height: 26),
                const Padding(
                  padding: EdgeInsets.fromLTRB(22, 4, 16, 6),
                  child: Text(
                    'App Info',
                    style: TextStyle(
                      color: _blue,
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                    ),
                  ),
                ),
                _drawerTile(
                  context,
                  Icons.assignment_ind_outlined,
                  'About Us',
                  () => _info(context, 'About Calley', 'Automatic Call Dialer'),
                ),
                _drawerTile(
                  context,
                  Icons.privacy_tip_outlined,
                  'Privacy Policy',
                  () => _info(
                    context,
                    'Privacy Policy',
                    'See app.getcalley.com for the current policy.',
                  ),
                ),
                _drawerTile(
                  context,
                  Icons.info_outline,
                  'Version 1.0.0',
                  () => _info(context, 'Version', 'Calley Mobile'),
                ),
                _drawerTile(
                  context,
                  Icons.share_outlined,
                  'Share App',
                  () => _info(
                    context,
                    'Share App',
                    'Calley Automatic Call Dialer',
                  ),
                ),
                _drawerTile(
                  context,
                  Icons.logout,
                  'Logout',
                  () => Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (_) => const SignInScreen()),
                    (_) => false,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );

  Widget _drawerTile(
    BuildContext context,
    IconData icon,
    String title,
    VoidCallback action,
  ) => ListTile(
    leading: CircleAvatar(
      backgroundColor: Colors.white,
      child: Icon(icon, size: 20, color: _ink),
    ),
    title: Text(
      title,
      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
    ),
    onTap: () {
      Navigator.pop(context);
      action();
    },
  );

  Future<void> _showLists(BuildContext context) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 42,
                height: 4,
                decoration: BoxDecoration(
                  color: _line,
                  borderRadius: BorderRadius.circular(9),
                ),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Select Calling List',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                      _load();
                    },
                    icon: const Icon(Icons.refresh),
                    label: const Text('Refresh'),
                  ),
                ],
              ),
              ..._lists.map(
                (list) => ListTile(
                  title: Text(
                    list.name,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  trailing: const Icon(Icons.arrow_forward),
                  onTap: () {
                    Navigator.pop(context);
                    _loadDetails(list);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text(
        'Setting',
        style: TextStyle(fontWeight: FontWeight.w700),
      ),
    ),
    body: ListView(
      padding: const EdgeInsets.all(18),
      children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: _blueDark,
            borderRadius: BorderRadius.circular(18),
          ),
          child: const Row(
            children: [
              CircleAvatar(radius: 27, child: Icon(Icons.person, size: 30)),
              SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Profile settings\nCalley Personal',
                  style: TextStyle(
                    color: Colors.white,
                    height: 1.7,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        _settingRow(
          context,
          Icons.language,
          'App Language',
          () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const LanguageScreen()),
          ),
        ),
        _settingRow(
          context,
          Icons.lock_outline,
          'Change Password',
          () => _info(
            context,
            'Change Password',
            'Password reset is not available in the supplied API.',
          ),
        ),
        const SizedBox(height: 22),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 15),
          decoration: BoxDecoration(
            color: _blueDark,
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Center(
            child: Text(
              'CALLING LISTS',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        const Text('Select a calling list from the dashboard to begin.'),
      ],
    ),
  );
  Widget _settingRow(
    BuildContext context,
    IconData icon,
    String label,
    VoidCallback onTap,
  ) => Card(
    color: const Color(0xFFEEF4FC),
    elevation: 0,
    child: ListTile(
      leading: Icon(icon, color: _ink),
      title: Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
      trailing: const Icon(Icons.arrow_forward),
      onTap: onTap,
    ),
  );
}

class ContactListScreen extends StatefulWidget {
  const ContactListScreen({super.key, required this.list});
  final CallList list;
  @override
  State<ContactListScreen> createState() => _ContactListScreenState();
}

class _ContactListScreenState extends State<ContactListScreen> {
  List<Map<String, dynamic>> _contacts = [];
  int _pending = 0, _called = 0, _rescheduled = 0;
  bool _loading = true;
  String? _error;
  String _filter = 'All';
  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final data = await Api.get(
        '/list/${Uri.encodeComponent(widget.list.id)}',
      );
      if (data is Map && mounted)
        setState(() {
          _contacts = (data['calls'] as List? ?? [])
              .whereType<Map<String, dynamic>>()
              .toList();
          _pending = int.tryParse('${data['pending'] ?? 0}') ?? 0;
          _called = int.tryParse('${data['called'] ?? 0}') ?? 0;
          _rescheduled = int.tryParse('${data['rescheduled'] ?? 0}') ?? 0;
        });
    } catch (e) {
      if (mounted) setState(() => _error = _friendly(e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  List<Map<String, dynamic>> get _visible => _filter == 'All'
      ? _contacts
      : _contacts
            .where(
              (c) =>
                  '${c['status'] ?? 'pending'}'.toLowerCase() ==
                  _filter.toLowerCase(),
            )
            .toList();
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(
        widget.list.name,
        style: const TextStyle(fontWeight: FontWeight.w700),
      ),
      actions: [IconButton(onPressed: _load, icon: const Icon(Icons.refresh))],
    ),
    body: RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        padding: const EdgeInsets.all(17),
        children: [
          Row(
            children: [
              Expanded(
                child: _StatCard(
                  label: 'Pending',
                  value: _pending,
                  tint: const Color(0xFFFFF1D9),
                  color: const Color(0xFFF2AA4A),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _StatCard(
                  label: 'Done',
                  value: _called,
                  tint: const Color(0xFFE2F7E4),
                  color: const Color(0xFF41AC50),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _StatCard(
                  label: 'Schedule',
                  value: _rescheduled,
                  tint: const Color(0xFFF0EAFE),
                  color: const Color(0xFF8052E8),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          const Text(
            'Contacts',
            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 20),
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: ['All', 'Pending', 'Called', 'Rescheduled']
                  .map(
                    (s) => Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(s),
                        selected: _filter == s,
                        onSelected: (_) => setState(() => _filter = s),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
          const SizedBox(height: 12),
          if (_loading)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(42),
                child: CircularProgressIndicator(),
              ),
            )
          else if (_error != null)
            _empty(Icons.wifi_off, 'Could not load contacts', _error!)
          else if (_visible.isEmpty)
            _empty(
              Icons.people_outline,
              'No contacts found',
              'Try another status filter.',
            )
          else
            ..._visible.map((item) => _ContactCard(data: item)),
        ],
      ),
    ),
  );
}

class _ContactCard extends StatelessWidget {
  const _ContactCard({required this.data});
  final Map<String, dynamic> data;
  @override
  Widget build(BuildContext context) {
    final name = '${data['FirstName'] ?? ''} ${data['LastName'] ?? ''}'.trim();
    final phone = '${data['Phone'] ?? ''}';
    final initials = name
        .split(' ')
        .where((e) => e.isNotEmpty)
        .map((e) => e[0])
        .take(2)
        .join()
        .toUpperCase();
    return Card(
      color: Colors.white,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 9),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
        side: const BorderSide(color: _line),
      ),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: const Color(0xFFEAF0FF),
          child: Text(
            initials.isEmpty ? '?' : initials,
            style: const TextStyle(color: _blue, fontWeight: FontWeight.w700),
          ),
        ),
        title: Text(
          name.isEmpty ? 'Unknown contact' : name,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
        ),
        subtitle: Text(phone, style: const TextStyle(fontSize: 12)),
        trailing: IconButton(
          onPressed: phone.isEmpty
              ? null
              : () async {
                  try {
                    await _dialChannel.invokeMethod<void>('dial', {
                      'phone': phone,
                    });
                  } catch (_) {
                    if (context.mounted)
                      _info(
                        context,
                        'Call contact',
                        'Phone dialer is unavailable.',
                      );
                  }
                },
          icon: const Icon(Icons.call, color: _blue),
        ),
      ),
    );
  }
}

class _Logo extends StatelessWidget {
  const _Logo();
  @override
  Widget build(BuildContext context) => SizedBox(
    height: 112,
    child: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const _LogoMark(),
        const SizedBox(width: 10),
        const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'CALLEY',
              style: TextStyle(
                color: Color(0xFF55B7FF),
                fontSize: 23,
                fontWeight: FontWeight.w300,
                letterSpacing: 1,
              ),
            ),
            Text(
              'AUTOMATIC CALL DIALER',
              style: TextStyle(
                color: _ink,
                fontSize: 10,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ],
    ),
  );
}

class _LogoMark extends StatelessWidget {
  const _LogoMark();
  @override
  Widget build(BuildContext context) => Container(
    width: 49,
    height: 49,
    decoration: const BoxDecoration(
      shape: BoxShape.circle,
      gradient: SweepGradient(
        colors: [
          Color(0xFF65DF45),
          Color(0xFF37B8FA),
          Color(0xFF6648EA),
          Color(0xFFE84679),
          Color(0xFFFFD438),
          Color(0xFF65DF45),
        ],
      ),
    ),
    child: const Center(child: Icon(Icons.call, color: Colors.white, size: 26)),
  );
}

class _Avatar extends StatelessWidget {
  const _Avatar();
  @override
  Widget build(BuildContext context) => Container(
    width: 49,
    height: 49,
    decoration: BoxDecoration(
      color: const Color(0xFFE5B45E),
      shape: BoxShape.circle,
      border: Border.all(color: Colors.white.withOpacity(.7), width: 2),
    ),
    child: const Icon(Icons.person, color: Color(0xFF554158), size: 31),
  );
}

class _UploadIllustration extends StatelessWidget {
  const _UploadIllustration();
  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: 118,
        height: 185,
        decoration: BoxDecoration(
          color: const Color(0xFF1D2C50),
          borderRadius: BorderRadius.circular(21),
        ),
        padding: const EdgeInsets.all(9),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(15),
          ),
          child: const Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.cloud_upload_rounded, color: _blue, size: 42),
              SizedBox(height: 12),
              Icon(Icons.person, color: Color(0xFFDD7D68), size: 53),
            ],
          ),
        ),
      ),
      const SizedBox(height: 5),
      const Icon(Icons.headset_mic, size: 42, color: Color(0xFFEC8A68)),
    ],
  );
}

class _Donut extends StatelessWidget {
  const _Donut({
    required this.pending,
    required this.done,
    required this.scheduled,
  });
  final int pending, done, scheduled;
  @override
  Widget build(BuildContext context) => CustomPaint(
    size: const Size(210, 190),
    painter: _DonutPainter(pending, done, scheduled),
    child: const Center(
      child: CircleAvatar(radius: 37, backgroundColor: Color(0xFFF5F6F8)),
    ),
  );
}

class _DonutPainter extends CustomPainter {
  _DonutPainter(this.pending, this.done, this.scheduled);
  final int pending, done, scheduled;
  @override
  void paint(Canvas canvas, Size size) {
    final total = pending + done + scheduled;
    final rect = Rect.fromCenter(
      center: size.center(Offset.zero),
      width: 142,
      height: 142,
    );
    final parts = [done, scheduled, pending];
    final colors = [
      const Color(0xFF3973E8),
      const Color(0xFF8C5DEB),
      const Color(0xFFF2AE4B),
    ];
    var start = -1.5708;
    for (var i = 0; i < parts.length; i++) {
      final sweep = total == 0 ? 2.094 : 6.28318 * parts[i] / total;
      canvas.drawArc(
        rect,
        start,
        sweep - .04,
        false,
        Paint()
          ..color = colors[i]
          ..style = PaintingStyle.stroke
          ..strokeWidth = 23
          ..strokeCap = StrokeCap.round,
      );
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant _DonutPainter old) =>
      old.pending != pending || old.done != done || old.scheduled != scheduled;
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    required this.tint,
    required this.color,
  });
  final String label;
  final int value;
  final Color tint, color;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(11, 13, 8, 13),
    decoration: BoxDecoration(
      color: tint,
      borderRadius: BorderRadius.circular(16),
    ),
    child: Row(
      children: [
        Container(
          width: 4,
          height: 44,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 9),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(fontSize: 12)),
              const SizedBox(height: 3),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    value.toString().padLeft(2, '0'),
                    style: const TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const Padding(
                    padding: EdgeInsets.only(left: 3, bottom: 2),
                    child: Text('Calls', style: TextStyle(fontSize: 10)),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

Widget _authScaffold({required Widget child}) => Scaffold(
  body: SafeArea(
    child: Padding(
      padding: const EdgeInsets.fromLTRB(24, 6, 24, 20),
      child: child,
    ),
  ),
);
Widget _primaryButton(String label, VoidCallback? onTap) => SizedBox(
  width: double.infinity,
  height: 50,
  child: FilledButton(
    onPressed: onTap,
    style: FilledButton.styleFrom(
      backgroundColor: _blue,
      foregroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(11)),
    ),
    child: Text(
      label,
      style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
    ),
  ),
);
Widget _field({
  required TextEditingController controller,
  required String hint,
  required IconData icon,
  TextInputType keyboard = TextInputType.text,
  String? Function(String?)? validator,
  bool obscure = false,
  VoidCallback? onIcon,
}) => TextFormField(
  controller: controller,
  keyboardType: keyboard,
  obscureText: obscure,
  validator: validator,
  decoration: InputDecoration(
    hintText: hint,
    prefixIcon: Icon(icon, size: 19, color: _ink),
    suffixIcon: onIcon == null
        ? null
        : IconButton(
            onPressed: onIcon,
            icon: Icon(
              obscure
                  ? Icons.visibility_outlined
                  : Icons.visibility_off_outlined,
              size: 19,
            ),
          ),
  ),
);
BoxDecoration _panel({double radius = 14}) => BoxDecoration(
  color: Colors.white,
  borderRadius: BorderRadius.circular(radius),
  border: Border.all(color: _line),
  boxShadow: _panelShadow,
);
const _panelShadow = [
  BoxShadow(color: Color(0x0B1D2C45), blurRadius: 7, offset: Offset(0, 2)),
];
const _cardShadow = [
  BoxShadow(color: Color(0x282B54C9), blurRadius: 12, offset: Offset(0, 5)),
];
const _fieldShadow = [
  BoxShadow(color: Color(0x10152A45), blurRadius: 5, offset: Offset(0, 2)),
];
String _friendly(Object error) {
  final message = error.toString();
  if (error is HandshakeException ||
      message.contains('CERTIFICATE_VERIFY_FAILED') ||
      message.toLowerCase().contains('hostname mismatch')) {
    return 'We could not establish a secure connection to the Calley service. '
        'Please try again later or contact Calley support.';
  }
  if (error is SocketException) {
    return 'Could not connect to the Calley service. Check your internet '
        'connection and try again.';
  }
  return message.replaceFirst('Exception: ', '');
}

class _ErrorText extends StatelessWidget {
  const _ErrorText(this.message);
  final String message;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(
      message,
      style: const TextStyle(color: Color(0xFFB34335), fontSize: 12),
    ),
  );
}

Widget _empty(IconData icon, String title, String message) => Padding(
  padding: const EdgeInsets.all(30),
  child: Column(
    children: [
      Icon(icon, size: 38, color: _muted),
      const SizedBox(height: 10),
      Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
      const SizedBox(height: 5),
      Text(
        message,
        textAlign: TextAlign.center,
        style: const TextStyle(color: _muted),
      ),
    ],
  ),
);

void _info(BuildContext context, String title, String message) =>
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
void _terms(BuildContext context) => _info(
  context,
  'Terms and Conditions',
  'Please visit app.getcalley.com to view the current terms.',
);
void _chooseCountry(BuildContext context) => showModalBottomSheet<void>(
  context: context,
  builder: (context) => SafeArea(
    child: ListView(
      shrinkWrap: true,
      children: [
        const ListTile(
          title: Text(
            'Choose country code',
            style: TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
        ListTile(
          leading: const Text('🇮🇳'),
          title: const Text('India'),
          trailing: const Text('+91'),
          onTap: () => Navigator.pop(context),
        ),
      ],
    ),
  ),
);
