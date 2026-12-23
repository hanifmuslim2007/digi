import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../config/brand_colors.dart';
import '../providers/auth_provider.dart';
import '../widgets/diskon_game_logo.dart';
import 'discover_page.dart';

enum _AuthTab { masuk, daftar }

/// Halaman autentikasi DiGi dengan header gradasi ungu dan sheet form putih.
///
/// Mode Masuk dan Daftar berbagi satu halaman tanpa segmen ganda; pengguna
/// berpindah lewat tautan di bagian bawah sheet. Seluruh aksi email,
/// registrasi, reset password, dan Google tetap memanggil [AuthProvider].
///
/// [initialRegister] membuka halaman langsung pada mode Daftar; dipakai
/// tombol Get Started di onboarding.
class LoginPage extends StatefulWidget {
  const LoginPage({super.key, this.initialRegister = false});

  final bool initialRegister;

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _loginFormKey = GlobalKey<FormState>();
  final _registerFormKey = GlobalKey<FormState>();

  final _loginEmail = TextEditingController();
  final _loginPassword = TextEditingController();

  final _registerName = TextEditingController();
  final _registerEmail = TextEditingController();
  final _registerPassword = TextEditingController();
  final _registerConfirmPassword = TextEditingController();

  _AuthTab _tab = _AuthTab.masuk;

  bool _showLoginPassword = false;
  bool _showRegisterPassword = false;
  bool _showRegisterConfirmPassword = false;

  static final RegExp _emailPattern = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');

  @override
  void initState() {
    super.initState();
    _tab = widget.initialRegister ? _AuthTab.daftar : _AuthTab.masuk;
  }

  @override
  void dispose() {
    _loginEmail.dispose();
    _loginPassword.dispose();
    _registerName.dispose();
    _registerEmail.dispose();
    _registerPassword.dispose();
    _registerConfirmPassword.dispose();
    super.dispose();
  }

  void _pilihTab(_AuthTab tab) {
    if (_tab == tab) return;
    setState(() => _tab = tab);
    FocusScope.of(context).unfocus();
  }

  String? _validasiNama(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Nama lengkap wajib diisi';
    }
    return null;
  }

  static String? _validasiEmail(String? value) {
    final email = value?.trim() ?? '';
    if (email.isEmpty) return 'Email wajib diisi';
    if (!_emailPattern.hasMatch(email)) return 'Format email tidak valid';
    return null;
  }

  String? _validasiPassword(String? value) {
    if (value == null || value.isEmpty) return 'Password wajib diisi';
    if (value.length < 8) return 'Password minimal 8 karakter';
    return null;
  }

  String? _validasiKonfirmasiPassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Konfirmasi password wajib diisi';
    }
    if (value != _registerPassword.text) {
      return 'Konfirmasi password tidak cocok';
    }
    return null;
  }

  void _tampilkanPesan(String pesan) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(pesan)));
  }

  Future<void> _submitLoginEmail() async {
    if (!_loginFormKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();

    final auth = context.read<AuthProvider>();
    final berhasil = await auth.signInWithEmail(
      email: _loginEmail.text.trim(),
      password: _loginPassword.text,
    );
    if (!berhasil || !mounted) return;

    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => const DiscoverPage()),
    );
  }

  Future<void> _submitRegister() async {
    if (!_registerFormKey.currentState!.validate()) return;

    FocusScope.of(context).unfocus();
    final auth = context.read<AuthProvider>();
    final berhasil = await auth.registerWithEmail(
      name: _registerName.text.trim(),
      email: _registerEmail.text.trim(),
      password: _registerPassword.text,
    );
    if (!berhasil || !mounted) return;

    _loginEmail.text = _registerEmail.text.trim();
    _loginPassword.clear();
    _registerPassword.clear();
    _registerConfirmPassword.clear();
    setState(() => _tab = _AuthTab.masuk);
    _tampilkanPesan(
      auth.serverMessage ??
          'Registrasi berhasil. Cek email kamu untuk memverifikasi akun.',
    );
  }

  Future<void> _bukaResetPassword() async {
    final email = await showDialog<String>(
      context: context,
      builder: (_) =>
          _ResetPasswordDialog(initialEmail: _loginEmail.text.trim()),
    );

    if (email == null || !mounted) return;

    final auth = context.read<AuthProvider>();
    final berhasil = await auth.sendPasswordReset(email);
    if (!mounted) return;
    _tampilkanPesan(
      berhasil
          ? (auth.serverMessage ??
                'Jika email terdaftar, tautan reset password telah '
                    'dikirim ke email kamu.')
          : (auth.error ?? 'Reset password gagal. Silakan coba lagi.'),
    );
  }

  Future<void> _masukDenganGoogle() async {
    final auth = context.read<AuthProvider>();
    if (auth.signingIn) return;

    final berhasil = await auth.signInWithGoogle();
    if (!berhasil || !mounted) return;

    debugPrint('LoginPage -> DiscoverPage');
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => const DiscoverPage()),
    );
  }

  static InputDecoration _decorasi({
    required String hint,
    Widget? suffixIcon,
    String? helperText,
  }) {
    OutlineInputBorder border(Color color, {double width = 1.1}) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: color, width: width),
        );

    return InputDecoration(
      hintText: hint,
      helperText: helperText,
      helperStyle: const TextStyle(
        color: DiskonGameColors.mutedOnLight,
        fontSize: 12,
      ),
      hintStyle: const TextStyle(
        color: DiskonGameColors.loginHint,
        fontSize: 14,
      ),
      errorStyle: const TextStyle(
        color: DiskonGameColors.loginError,
        fontSize: 12,
      ),
      filled: true,
      fillColor: DiskonGameColors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
      suffixIcon: suffixIcon,
      suffixIconConstraints: const BoxConstraints(minWidth: 48, minHeight: 48),
      border: border(DiskonGameColors.loginBorder),
      enabledBorder: border(DiskonGameColors.loginBorder),
      focusedBorder: border(DiskonGameColors.primaryPurple, width: 1.8),
      errorBorder: border(DiskonGameColors.loginError, width: 1.3),
      focusedErrorBorder: border(DiskonGameColors.loginError, width: 1.8),
    );
  }

  Widget _labeledField({required String label, required Widget field}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: DiskonGameColors.deepMidnight,
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 6),
        field,
      ],
    );
  }

  Widget _passwordField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required bool visible,
    required VoidCallback onToggleVisible,
    required String? Function(String?) validator,
    String? helperText,
    TextInputAction textInputAction = TextInputAction.next,
    List<String>? autofillHints,
  }) {
    return _labeledField(
      label: label,
      field: TextFormField(
        controller: controller,
        obscureText: !visible,
        enableSuggestions: false,
        autocorrect: false,
        keyboardType: TextInputType.visiblePassword,
        textInputAction: textInputAction,
        autofillHints: autofillHints,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        scrollPadding: const EdgeInsets.only(bottom: 84),
        style: const TextStyle(
          color: DiskonGameColors.deepMidnight,
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
        decoration: _decorasi(
          hint: hint,
          helperText: helperText,
          suffixIcon: IconButton(
            tooltip: visible ? 'Sembunyikan password' : 'Tampilkan password',
            onPressed: onToggleVisible,
            icon: Icon(
              visible
                  ? Icons.visibility_off_outlined
                  : Icons.visibility_outlined,
              color: DiskonGameColors.mutedOnLight,
              size: 20,
            ),
          ),
        ),
        validator: validator,
      ),
    );
  }

  Widget _primaryButton({
    required String label,
    required VoidCallback? onPressed,
  }) {
    return FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: DiskonGameColors.primaryPurple,
        foregroundColor: DiskonGameColors.white,
        disabledBackgroundColor: DiskonGameColors.paleLavender,
        disabledForegroundColor: DiskonGameColors.loginDisabledText,
        elevation: 0,
        minimumSize: const Size.fromHeight(52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
      ),
      child: Text(label),
    );
  }

  Widget _googleButton(AuthProvider auth, String label) {
    return OutlinedButton(
      onPressed: auth.signingIn ? null : _masukDenganGoogle,
      style: OutlinedButton.styleFrom(
        backgroundColor: DiskonGameColors.white,
        foregroundColor: DiskonGameColors.deepMidnight,
        disabledBackgroundColor: DiskonGameColors.paleLavender,
        disabledForegroundColor: DiskonGameColors.loginDisabledText,
        minimumSize: const Size.fromHeight(52),
        side: const BorderSide(color: DiskonGameColors.loginBorder, width: 1.1),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (auth.signingIn)
            const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                color: DiskonGameColors.primaryPurple,
                strokeWidth: 2.2,
                semanticsLabel: 'Memproses masuk dengan Google',
              ),
            )
          else
            const ExcludeSemantics(
              child: SizedBox(
                width: 20,
                height: 20,
                child: CustomPaint(painter: _GoogleLogoPainter()),
              ),
            ),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              auth.signingIn ? 'Memproses...' : label,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }

  Widget _dividerAtau() {
    return Row(
      children: [
        const Expanded(
          child: Divider(color: DiskonGameColors.loginDivider, thickness: 1),
        ),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 14),
          child: Text(
            'atau',
            style: TextStyle(
              color: DiskonGameColors.mutedOnLight,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        const Expanded(
          child: Divider(color: DiskonGameColors.loginDivider, thickness: 1),
        ),
      ],
    );
  }

  Widget _gantiTab({
    required String pertanyaan,
    required String aksi,
    required _AuthTab tujuan,
  }) {
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(
          pertanyaan,
          style: const TextStyle(
            color: DiskonGameColors.mutedOnLight,
            fontSize: 13,
          ),
        ),
        TextButton(
          onPressed: () => _pilihTab(tujuan),
          style: TextButton.styleFrom(
            foregroundColor: DiskonGameColors.primaryPurple,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
            minimumSize: const Size(44, 44),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: Text(
            aksi,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800),
          ),
        ),
      ],
    );
  }

  Widget _buildLoginForm(AuthProvider auth) {
    return Form(
      key: _loginFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _labeledField(
            label: 'Email',
            field: TextFormField(
              controller: _loginEmail,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.email],
              autovalidateMode: AutovalidateMode.onUserInteraction,
              scrollPadding: const EdgeInsets.only(bottom: 84),
              style: const TextStyle(
                color: DiskonGameColors.deepMidnight,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
              decoration: _decorasi(hint: 'nama@email.com'),
              validator: _validasiEmail,
            ),
          ),
          const SizedBox(height: 14),
          _passwordField(
            controller: _loginPassword,
            label: 'Password',
            hint: 'Masukkan password',
            visible: _showLoginPassword,
            onToggleVisible: () {
              setState(() => _showLoginPassword = !_showLoginPassword);
            },
            validator: _validasiPassword,
            textInputAction: TextInputAction.done,
            autofillHints: const [AutofillHints.password],
          ),
          const SizedBox(height: 2),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: _bukaResetPassword,
              style: TextButton.styleFrom(
                foregroundColor: DiskonGameColors.primaryPurple,
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 10,
                ),
                minimumSize: const Size(44, 44),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: const Text(
                'Lupa password?',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  decoration: TextDecoration.underline,
                  decorationColor: DiskonGameColors.primaryPurple,
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          _primaryButton(
            label: auth.signingIn ? 'Memproses...' : 'Masuk',
            onPressed: auth.signingIn ? null : _submitLoginEmail,
          ),
          const SizedBox(height: 16),
          _dividerAtau(),
          const SizedBox(height: 16),
          _googleButton(auth, 'Masuk dengan Google'),
        ],
      ),
    );
  }

  Widget _buildRegisterForm(AuthProvider auth) {
    return Form(
      key: _registerFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _labeledField(
            label: 'Nama Lengkap',
            field: TextFormField(
              controller: _registerName,
              keyboardType: TextInputType.name,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.name],
              autovalidateMode: AutovalidateMode.onUserInteraction,
              scrollPadding: const EdgeInsets.only(bottom: 84),
              style: const TextStyle(
                color: DiskonGameColors.deepMidnight,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
              decoration: _decorasi(hint: 'Masukkan nama lengkap'),
              validator: _validasiNama,
            ),
          ),
          const SizedBox(height: 12),
          _labeledField(
            label: 'Email',
            field: TextFormField(
              controller: _registerEmail,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.email],
              autovalidateMode: AutovalidateMode.onUserInteraction,
              scrollPadding: const EdgeInsets.only(bottom: 84),
              style: const TextStyle(
                color: DiskonGameColors.deepMidnight,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
              decoration: _decorasi(hint: 'nama@email.com'),
              validator: _validasiEmail,
            ),
          ),
          const SizedBox(height: 12),
          _passwordField(
            controller: _registerPassword,
            label: 'Password',
            hint: 'Minimal 8 karakter',
            visible: _showRegisterPassword,
            onToggleVisible: () {
              setState(() => _showRegisterPassword = !_showRegisterPassword);
            },
            validator: _validasiPassword,
            autofillHints: const [AutofillHints.newPassword],
          ),
          const SizedBox(height: 12),
          _passwordField(
            controller: _registerConfirmPassword,
            label: 'Konfirmasi Password',
            hint: 'Ulangi password',
            visible: _showRegisterConfirmPassword,
            onToggleVisible: () {
              setState(() {
                _showRegisterConfirmPassword = !_showRegisterConfirmPassword;
              });
            },
            validator: _validasiKonfirmasiPassword,
            textInputAction: TextInputAction.done,
            autofillHints: const [AutofillHints.newPassword],
          ),
          const SizedBox(height: 18),
          _primaryButton(
            label: auth.signingIn ? 'Memproses...' : 'Buat Akun',
            onPressed: auth.signingIn ? null : _submitRegister,
          ),
          const SizedBox(height: 16),
          _dividerAtau(),
          const SizedBox(height: 16),
          _googleButton(auth, 'Daftar dengan Google'),
        ],
      ),
    );
  }

  Widget _buildHeader(double width, bool modeDaftar) {
    final headlineSize = (width * 0.072).clamp(24.0, 30.0);
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: DiskonGameColors.loginHeaderGradient,
      ),
      child: Stack(
        children: [
          // Pendar lembut di pojok kanan atas memberi dimensi ungu #9D71E8
          // tanpa mengurangi kontras teks putih di sisi kiri header.
          Positioned.fill(
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: const Alignment(1.05, -0.85),
                    radius: 1.15,
                    colors: [
                      DiskonGameColors.softPurple.withValues(alpha: 0.34),
                      DiskonGameColors.softPurple.withValues(alpha: 0.0),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 16, 24, 18),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 430),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const DiskonGameLogo(
                            markSize: 32,
                            fontSize: 20,
                            onDark: false,
                            wordmarkColor: DiskonGameColors.white,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            modeDaftar
                                ? 'Buat Akun\nDiGi Baru'
                                : 'Selamat Datang\nKembali!',
                            style: TextStyle(
                              color: DiskonGameColors.white,
                              fontSize: headlineSize,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.6,
                              height: 1.14,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            modeDaftar
                                ? 'Daftar untuk mulai memantau diskon dan '
                                      'wishlist game favoritmu.'
                                : 'Masuk untuk memantau diskon dan wishlist '
                                      'game favoritmu.',
                            style: const TextStyle(
                              color: DiskonGameColors.paleLavender,
                              fontSize: 13.5,
                              fontWeight: FontWeight.w500,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              Container(
                height: 24,
                decoration: const BoxDecoration(
                  color: DiskonGameColors.white,
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(28),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final modeDaftar = _tab == _AuthTab.daftar;
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    final width = MediaQuery.sizeOf(context).width;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
        systemNavigationBarColor: DiskonGameColors.white,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: DiskonGameColors.white,
        body: Stack(
          children: [
            // Menjaga area overscroll atas tetap ungu gelap alih-alih putih.
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: 160,
              child: DecoratedBox(
                decoration: const BoxDecoration(
                  gradient: DiskonGameColors.loginHeaderGradient,
                ),
              ),
            ),
            LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight,
                    ),
                    child: IntrinsicHeight(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _buildHeader(width, modeDaftar),
                          Expanded(
                            child: ColoredBox(
                              color: DiskonGameColors.white,
                              child: SafeArea(
                                top: false,
                                child: Padding(
                                  padding: const EdgeInsets.fromLTRB(
                                    24,
                                    4,
                                    24,
                                    20,
                                  ),
                                  child: Center(
                                    child: ConstrainedBox(
                                      constraints: const BoxConstraints(
                                        maxWidth: 430,
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.stretch,
                                        children: [
                                          if (auth.error != null) ...[
                                            Container(
                                              padding: const EdgeInsets.all(12),
                                              decoration: BoxDecoration(
                                                color: DiskonGameColors
                                                    .loginErrorSurface,
                                                borderRadius:
                                                    BorderRadius.circular(14),
                                                border: Border.all(
                                                  color: DiskonGameColors
                                                      .loginError,
                                                ),
                                              ),
                                              child: Row(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  const Padding(
                                                    padding: EdgeInsets.only(
                                                      top: 1,
                                                    ),
                                                    child: Icon(
                                                      Icons.error_outline,
                                                      size: 18,
                                                      color: DiskonGameColors
                                                          .loginError,
                                                    ),
                                                  ),
                                                  const SizedBox(width: 8),
                                                  Expanded(
                                                    child: Text(
                                                      auth.error!,
                                                      style: const TextStyle(
                                                        color: DiskonGameColors
                                                            .loginError,
                                                        fontSize: 12.5,
                                                        height: 1.4,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            const SizedBox(height: 16),
                                          ],
                                          AnimatedSwitcher(
                                            duration: disableAnimations
                                                ? Duration.zero
                                                : const Duration(
                                                    milliseconds: 220,
                                                  ),
                                            child: KeyedSubtree(
                                              key: ValueKey(_tab),
                                              child: modeDaftar
                                                  ? _buildRegisterForm(auth)
                                                  : _buildLoginForm(auth),
                                            ),
                                          ),
                                          const Spacer(),
                                          const SizedBox(height: 14),
                                          _gantiTab(
                                            pertanyaan: modeDaftar
                                                ? 'Sudah punya akun?'
                                                : 'Belum punya akun?',
                                            aksi: modeDaftar
                                                ? 'Masuk'
                                                : 'Daftar',
                                            tujuan: modeDaftar
                                                ? _AuthTab.masuk
                                                : _AuthTab.daftar,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

/// Ikon G empat warna Google agar tombol Google tetap tajam di semua DPI
/// tanpa menambah aset eksternal.
class _GoogleLogoPainter extends CustomPainter {
  const _GoogleLogoPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = size.width * 0.21;
    final rect = Rect.fromCircle(
      center: Offset(size.width / 2, size.height / 2),
      radius: (size.width - stroke) / 2,
    );

    Paint arcPaint(Color color) => Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.butt;

    const deg = 3.141592653589793 / 180.0;
    // Biru (kanan-bawah ke kanan)
    canvas.drawArc(rect, -10 * deg, 62 * deg, false, arcPaint(const Color(0xFF4285F4)));
    // Hijau (bawah)
    canvas.drawArc(rect, 50 * deg, 108 * deg, false, arcPaint(const Color(0xFF34A853)));
    // Kuning (kiri)
    canvas.drawArc(rect, 156 * deg, 58 * deg, false, arcPaint(const Color(0xFFFBBC05)));
    // Merah (atas)
    canvas.drawArc(rect, 212 * deg, 108 * deg, false, arcPaint(const Color(0xFFEA4335)));

    // Palang horizontal biru huruf G.
    final barPaint = Paint()
      ..color = const Color(0xFF4285F4)
      ..style = PaintingStyle.fill;
    final top = size.height / 2 - stroke * 0.48;
    canvas.drawRect(
      Rect.fromLTWH(size.width * 0.50, top, size.width * 0.47, stroke * 0.96),
      barPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _GoogleLogoPainter oldDelegate) => false;
}

class _ResetPasswordDialog extends StatefulWidget {
  const _ResetPasswordDialog({required this.initialEmail});

  final String initialEmail;

  @override
  State<_ResetPasswordDialog> createState() => _ResetPasswordDialogState();
}

class _ResetPasswordDialogState extends State<_ResetPasswordDialog> {
  late final TextEditingController _controller;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialEmail);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final value = _controller.text.trim();
    final error = _LoginPageState._validasiEmail(value);
    if (error != null) {
      setState(() => _errorText = error);
      return;
    }
    Navigator.of(context).pop(value);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: DiskonGameColors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: const Text(
        'Lupa password?',
        style: TextStyle(
          color: DiskonGameColors.deepMidnight,
          fontWeight: FontWeight.w800,
        ),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Masukkan email akun DiGi kamu untuk meminta tautan '
            'reset password.',
            style: TextStyle(
              color: DiskonGameColors.mutedOnLight,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _controller,
            autofocus: true,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.done,
            autofillHints: const [AutofillHints.email],
            style: const TextStyle(
              color: DiskonGameColors.deepMidnight,
              fontSize: 14,
            ),
            decoration: _LoginPageState._decorasi(
              hint: 'nama@email.com',
            ).copyWith(labelText: 'Email', errorText: _errorText),
            onChanged: (_) {
              if (_errorText != null) {
                setState(() => _errorText = null);
              }
            },
            onSubmitted: (_) => _submit(),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          style: TextButton.styleFrom(
            foregroundColor: DiskonGameColors.mutedOnLight,
            minimumSize: const Size(44, 44),
          ),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: _submit,
          style: FilledButton.styleFrom(
            backgroundColor: DiskonGameColors.primaryPurple,
            foregroundColor: DiskonGameColors.white,
            minimumSize: const Size(44, 44),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
            ),
          ),
          child: const Text('Kirim tautan'),
        ),
      ],
    );
  }
}
