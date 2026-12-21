import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../config/app_theme.dart';
import '../providers/auth_provider.dart';
import 'discover_page.dart';

enum _AuthTab { masuk, daftar }

/// Halaman autentikasi DiGi.
///
/// Tab Masuk dan Daftar berbagi satu halaman. Login/registrasi/reset
/// email diteruskan ke [AuthProvider], sedangkan Google tetap memakai
/// [AuthProvider.signInWithGoogle] yang sudah ada.
///
/// [initialRegister] membuka halaman langsung pada tab Daftar;
/// dipakai tombol Get Started di onboarding. Default `false`
/// (tab Masuk) mempertahankan perilaku semua pemanggilan lama.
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
  bool _agreeTerms = false;
  String? _termsError;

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

  String? _validasiEmail(String? value) {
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

    if (!_agreeTerms) {
      setState(() {
        _termsError =
            'Anda harus menyetujui Terms of Service dan Privacy Policy.';
      });
      return;
    }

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
    final controller = TextEditingController(text: _loginEmail.text.trim());
    String? errorText;

    try {
      final email = await showDialog<String>(
        context: context,
        builder: (dialogContext) {
          final pal = context.palette;
          return StatefulBuilder(
            builder: (context, setDialogState) {
              return AlertDialog(
                backgroundColor: pal.surface,
                title: Text(
                  'Lupa password?',
                  style: TextStyle(
                    color: pal.text,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Masukkan email akun DiGi kamu untuk meminta tautan '
                      'reset password.',
                      style: TextStyle(color: pal.textMuted, height: 1.5),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: controller,
                      autofocus: true,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.done,
                      autofillHints: const [AutofillHints.email],
                      decoration: _decorasi(
                        label: 'Email',
                        hint: 'nama@email.com',
                        icon: Icons.mail_outline,
                      ).copyWith(errorText: errorText),
                      onChanged: (_) {
                        if (errorText != null) {
                          setDialogState(() => errorText = null);
                        }
                      },
                      onSubmitted: (_) {
                        final value = controller.text.trim();
                        final error = _validasiEmail(value);
                        setDialogState(() => errorText = error);
                        if (error == null) {
                          Navigator.of(dialogContext).pop(value);
                        }
                      },
                    ),
                  ],
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.of(dialogContext).pop(),
                    style: TextButton.styleFrom(foregroundColor: pal.textMuted),
                    child: const Text('Batal'),
                  ),
                  FilledButton(
                    onPressed: () {
                      final value = controller.text.trim();
                      final error = _validasiEmail(value);
                      setDialogState(() => errorText = error);
                      if (error == null) {
                        Navigator.of(dialogContext).pop(value);
                      }
                    },
                    style: FilledButton.styleFrom(
                      backgroundColor: pal.accent,
                      foregroundColor: pal.onAccent,
                    ),
                    child: const Text('Kirim tautan'),
                  ),
                ],
              );
            },
          );
        },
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
    } finally {
      controller.dispose();
    }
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

  InputDecoration _decorasi({
    required String label,
    required String hint,
    required IconData icon,
    Widget? suffixIcon,
    String? helperText,
  }) {
    final pal = context.palette;
    OutlineInputBorder border(Color color) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide(color: color),
    );

    return InputDecoration(
      labelText: label,
      hintText: hint,
      helperText: helperText,
      helperStyle: TextStyle(color: pal.textSubtle, fontSize: 11),
      labelStyle: TextStyle(color: pal.textMuted, fontSize: 13),
      hintStyle: TextStyle(color: pal.textSubtle, fontSize: 13),
      errorStyle: TextStyle(color: pal.danger, fontSize: 11),
      filled: true,
      fillColor: pal.inputBackground,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
      prefixIcon: Icon(icon, color: pal.textMuted, size: 20),
      prefixIconConstraints: const BoxConstraints(minWidth: 48),
      suffixIcon: suffixIcon,
      suffixIconConstraints: const BoxConstraints(minWidth: 48),
      border: border(pal.border),
      enabledBorder: border(pal.border),
      focusedBorder: border(pal.accent),
      errorBorder: border(pal.danger),
      focusedErrorBorder: border(pal.danger),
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
    final pal = context.palette;
    return TextFormField(
      controller: controller,
      obscureText: !visible,
      enableSuggestions: false,
      autocorrect: false,
      keyboardType: TextInputType.visiblePassword,
      textInputAction: textInputAction,
      autofillHints: autofillHints,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      decoration: _decorasi(
        label: label,
        hint: hint,
        helperText: helperText,
        icon: Icons.lock_outline,
        suffixIcon: IconButton(
          tooltip: visible ? 'Sembunyikan password' : 'Tampilkan password',
          onPressed: onToggleVisible,
          icon: Icon(
            visible ? Icons.visibility_off_outlined : Icons.visibility_outlined,
            color: pal.textMuted,
            size: 20,
          ),
        ),
      ),
      validator: validator,
    );
  }

  Widget _tabButton({
    required String label,
    required bool active,
    required VoidCallback onTap,
  }) {
    final pal = context.palette;
    return Expanded(
      child: Semantics(
        button: true,
        selected: active,
        label: label,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            height: 46,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: active ? pal.accent : Colors.transparent,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              label,
              style: TextStyle(
                color: active ? pal.onAccent : pal.textMuted,
                fontSize: 14,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _segmentedControl() {
    final pal = context.palette;
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: pal.surfaceAlt,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: pal.border),
      ),
      child: Row(
        children: [
          _tabButton(
            label: 'Masuk',
            active: _tab == _AuthTab.masuk,
            onTap: () => _pilihTab(_AuthTab.masuk),
          ),
          _tabButton(
            label: 'Daftar',
            active: _tab == _AuthTab.daftar,
            onTap: () => _pilihTab(_AuthTab.daftar),
          ),
        ],
      ),
    );
  }

  Widget _primaryButton({
    required String label,
    required VoidCallback? onPressed,
  }) {
    final pal = context.palette;
    return FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: pal.accent,
        foregroundColor: pal.onAccent,
        disabledBackgroundColor: pal.surfaceAlt,
        disabledForegroundColor: pal.textSubtle,
        minimumSize: const Size.fromHeight(54),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
      ),
      child: Text(label),
    );
  }

  Widget _googleButton(AuthProvider auth, String label) {
    final pal = context.palette;
    return OutlinedButton(
      onPressed: auth.signingIn ? null : _masukDenganGoogle,
      style: OutlinedButton.styleFrom(
        backgroundColor: pal.surface,
        foregroundColor: pal.text,
        disabledBackgroundColor: pal.surfaceAlt,
        disabledForegroundColor: pal.textMuted,
        minimumSize: const Size.fromHeight(54),
        side: BorderSide(color: pal.border),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (auth.signingIn)
            SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                color: pal.accent,
                strokeWidth: 2,
              ),
            )
          else
            Container(
              width: 24,
              height: 24,
              alignment: Alignment.center,
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
              child: const Text(
                'G',
                style: TextStyle(
                  color: Color(0xFF4285F4),
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          const SizedBox(width: 12),
          Text(
            auth.signingIn ? 'Memproses...' : label,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }

  Widget _dividerAtau() {
    final pal = context.palette;
    return Row(
      children: [
        Expanded(child: Divider(color: pal.border)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text(
            'atau',
            style: TextStyle(color: pal.textSubtle, fontSize: 12),
          ),
        ),
        Expanded(child: Divider(color: pal.border)),
      ],
    );
  }

  Widget _gantiTab({
    required String pertanyaan,
    required String aksi,
    required _AuthTab tujuan,
  }) {
    final pal = context.palette;
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(pertanyaan, style: TextStyle(color: pal.textMuted, fontSize: 12)),
        TextButton(
          onPressed: () => _pilihTab(tujuan),
          style: TextButton.styleFrom(
            foregroundColor: pal.accent,
            padding: const EdgeInsets.symmetric(horizontal: 4),
            minimumSize: const Size(0, 36),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: Text(
            aksi,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
          ),
        ),
      ],
    );
  }

  Widget _buildLoginForm(AuthProvider auth) {
    final pal = context.palette;
    return Form(
      key: _loginFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextFormField(
            controller: _loginEmail,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.email],
            autovalidateMode: AutovalidateMode.onUserInteraction,
            decoration: _decorasi(
              label: 'Email',
              hint: 'nama@email.com',
              icon: Icons.mail_outline,
            ),
            validator: _validasiEmail,
          ),
          const SizedBox(height: 12),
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
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: _bukaResetPassword,
              style: TextButton.styleFrom(
                foregroundColor: pal.accent,
                padding: const EdgeInsets.symmetric(horizontal: 4),
                minimumSize: const Size(0, 36),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: const Text(
                'Lupa password?',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
              ),
            ),
          ),
          const SizedBox(height: 4),
          _primaryButton(
            label: auth.signingIn ? 'Memproses...' : 'Masuk ke DIGI',
            onPressed: auth.signingIn ? null : _submitLoginEmail,
          ),
          const SizedBox(height: 18),
          _dividerAtau(),
          const SizedBox(height: 14),
          _googleButton(auth, 'Masuk dengan Google'),
          const SizedBox(height: 14),
          _gantiTab(
            pertanyaan: 'Belum punya akun?',
            aksi: 'Daftar sekarang.',
            tujuan: _AuthTab.daftar,
          ),
        ],
      ),
    );
  }

  Widget _buildRegisterForm(AuthProvider auth) {
    final pal = context.palette;
    return Form(
      key: _registerFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextFormField(
            controller: _registerName,
            keyboardType: TextInputType.name,
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.name],
            autovalidateMode: AutovalidateMode.onUserInteraction,
            decoration: _decorasi(
              label: 'Nama lengkap',
              hint: 'Nama kamu',
              icon: Icons.person_outline,
            ),
            validator: _validasiNama,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _registerEmail,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.email],
            autovalidateMode: AutovalidateMode.onUserInteraction,
            decoration: _decorasi(
              label: 'Email',
              hint: 'nama@email.com',
              icon: Icons.mail_outline,
            ),
            validator: _validasiEmail,
          ),
          const SizedBox(height: 12),
          _passwordField(
            controller: _registerPassword,
            label: 'Password',
            hint: 'Masukkan password',
            visible: _showRegisterPassword,
            onToggleVisible: () {
              setState(() => _showRegisterPassword = !_showRegisterPassword);
            },
            validator: _validasiPassword,
            helperText: 'Password minimal 8 karakter.',
            autofillHints: const [AutofillHints.newPassword],
          ),
          const SizedBox(height: 12),
          _passwordField(
            controller: _registerConfirmPassword,
            label: 'Konfirmasi password',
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
          const SizedBox(height: 4),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Checkbox(
                value: _agreeTerms,
                activeColor: pal.accent,
                checkColor: pal.onAccent,
                side: BorderSide(color: pal.border),
                visualDensity: VisualDensity.compact,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(4),
                ),
                onChanged: (value) {
                  setState(() {
                    _agreeTerms = value ?? false;
                    if (_agreeTerms) _termsError = null;
                  });
                },
              ),
              Expanded(
                child: GestureDetector(
                  onTap: () {
                    setState(() {
                      _agreeTerms = !_agreeTerms;
                      if (_agreeTerms) _termsError = null;
                    });
                  },
                  child: Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: Text.rich(
                      TextSpan(
                        style: TextStyle(
                          color: pal.textMuted,
                          fontSize: 12,
                          height: 1.4,
                        ),
                        children: [
                          const TextSpan(text: 'Saya menyetujui '),
                          TextSpan(
                            text: 'Terms of Service',
                            style: TextStyle(
                              color: pal.accent,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const TextSpan(text: ' dan '),
                          TextSpan(
                            text: 'Privacy Policy.',
                            style: TextStyle(
                              color: pal.accent,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          if (_termsError != null) ...[
            Padding(
              padding: const EdgeInsets.only(left: 4, top: 2),
              child: Text(
                _termsError!,
                style: TextStyle(color: pal.danger, fontSize: 11),
              ),
            ),
          ],
          const SizedBox(height: 8),
          _primaryButton(
            label: auth.signingIn ? 'Memproses...' : 'Buat Akun',
            onPressed: auth.signingIn ? null : _submitRegister,
          ),
          const SizedBox(height: 18),
          _dividerAtau(),
          const SizedBox(height: 14),
          _googleButton(auth, 'Daftar dengan Google'),
          const SizedBox(height: 14),
          _gantiTab(
            pertanyaan: 'Sudah punya akun?',
            aksi: 'Masuk sekarang.',
            tujuan: _AuthTab.masuk,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final pal = context.palette;
    final modeDaftar = _tab == _AuthTab.daftar;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Scaffold(
      backgroundColor: pal.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(24, 28, 24, 32 + bottomInset),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 430),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Center(
                    child: Image.asset(
                      'assets/brand/digi_app_icon_1024.png',
                      width: 76,
                      height: 76,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'DIGI',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: pal.accent,
                      fontSize: 12,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 3,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    modeDaftar ? 'Buat akun DIGI' : 'Selamat datang kembali!',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: pal.text,
                      fontSize: 27,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    modeDaftar
                        ? 'Daftar untuk memantau diskon dan wishlist game '
                              'favoritmu.'
                        : 'Masuk untuk memantau diskon dan wishlist game '
                              'favoritmu.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: pal.textMuted,
                      fontSize: 13,
                      height: 1.45,
                    ),
                  ),
                  const SizedBox(height: 24),
                  _segmentedControl(),
                  const SizedBox(height: 18),
                  if (auth.error != null) ...[
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: pal.surfaceAlt,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: pal.danger),
                      ),
                      child: Text(
                        auth.error!,
                        style: TextStyle(color: pal.danger, fontSize: 12),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                  if (modeDaftar)
                    _buildRegisterForm(auth)
                  else
                    _buildLoginForm(auth),
                  const SizedBox(height: 18),
                  Text(
                    'PLAY MORE. PAY LESS.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: pal.textSubtle,
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
