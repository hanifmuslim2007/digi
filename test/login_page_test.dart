import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:digi/config/app_theme.dart';
import 'package:digi/config/brand_colors.dart';
import 'package:digi/pages/login_page.dart';
import 'package:digi/providers/auth_provider.dart';
import 'package:digi/widgets/diskon_game_logo.dart';

class _FakeAuthProvider extends AuthProvider {
  _FakeAuthProvider({this.loginResult = true, this.registerResult = true});

  final bool loginResult;
  final bool registerResult;

  int loginCalls = 0;
  int registerCalls = 0;
  int googleCalls = 0;
  int resetCalls = 0;
  String? lastResetEmail;
  String? lastRegisterName;
  String? lastRegisterEmail;

  @override
  Future<void> initialize() async {}

  @override
  Future<bool> signInWithEmail({
    required String email,
    required String password,
  }) async {
    loginCalls++;
    return loginResult;
  }

  @override
  Future<bool> registerWithEmail({
    required String name,
    required String email,
    required String password,
  }) async {
    registerCalls++;
    lastRegisterName = name;
    lastRegisterEmail = email;
    return registerResult;
  }

  @override
  Future<bool> signInWithGoogle() async {
    googleCalls++;
    return loginResult;
  }

  @override
  Future<bool> sendPasswordReset(String email) async {
    resetCalls++;
    lastResetEmail = email;
    return true;
  }
}

Widget _wrapLogin({
  required _FakeAuthProvider auth,
  bool initialRegister = false,
  ThemeMode themeMode = ThemeMode.light,
  EdgeInsets viewInsets = EdgeInsets.zero,
}) {
  return ChangeNotifierProvider<AuthProvider>.value(
    value: auth,
    child: MaterialApp(
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode,
      builder: (context, child) {
        final mq = MediaQuery.of(context);
        return MediaQuery(
          data: mq.copyWith(viewInsets: viewInsets),
          child: child!,
        );
      },
      home: LoginPage(initialRegister: initialRegister),
    ),
  );
}

void main() {
  testWidgets('login mode shows DiGi logo, Google only (no Facebook), and no T&C', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final auth = _FakeAuthProvider();
    await tester.pumpWidget(_wrapLogin(auth: auth));
    await tester.pumpAndSettle();

    final logo = tester.widget<DiskonGameLogo>(find.byType(DiskonGameLogo));
    expect(logo.onDark, isFalse);
    expect(logo.wordmarkColor, DiskonGameColors.white);
    expect(logo.darkMarkBorderColor, isNull);
    expect(
      find.image(const AssetImage('assets/brand/digi_mark_320.png')),
      findsOneWidget,
    );
    expect(find.textContaining('Selamat Datang'), findsOneWidget);
    expect(find.text('Email'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
    expect(find.text('Lupa password?'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Masuk'), findsOneWidget);
    expect(
      find.widgetWithText(OutlinedButton, 'Masuk dengan Google'),
      findsOneWidget,
    );
    expect(find.textContaining('Facebook'), findsNothing);
    expect(find.textContaining('Terms'), findsNothing);
    expect(find.byType(Checkbox), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('sign up mode omits T&C checklist and Facebook, submits directly', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final auth = _FakeAuthProvider(registerResult: true);
    await tester.pumpWidget(_wrapLogin(auth: auth, initialRegister: true));
    await tester.pumpAndSettle();

    expect(find.textContaining('Buat Akun'), findsWidgets);
    expect(find.text('Nama Lengkap'), findsOneWidget);
    expect(find.text('Email'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
    expect(find.text('Konfirmasi Password'), findsOneWidget);
    expect(find.byType(Checkbox), findsNothing);
    expect(find.textContaining('Terms'), findsNothing);
    expect(find.textContaining('Facebook'), findsNothing);
    expect(
      find.widgetWithText(OutlinedButton, 'Daftar dengan Google'),
      findsOneWidget,
    );

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Hanif');
    await tester.enterText(fields.at(1), 'hanif@example.com');
    await tester.enterText(fields.at(2), 'secret123');
    await tester.enterText(fields.at(3), 'secret123');

    final submitBtn = find.widgetWithText(FilledButton, 'Buat Akun');
    await tester.ensureVisible(submitBtn);
    await tester.tap(submitBtn);
    await tester.pumpAndSettle();

    expect(auth.registerCalls, 1);
    expect(auth.lastRegisterName, 'Hanif');
    expect(auth.lastRegisterEmail, 'hanif@example.com');
    // Kembali ke mode Masuk setelah pendaftaran berhasil.
    expect(find.widgetWithText(FilledButton, 'Masuk'), findsOneWidget);
  });

  testWidgets('interactive validation, toggle, reset dialog, tab switch, Google', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final auth = _FakeAuthProvider(loginResult: false);
    await tester.pumpWidget(_wrapLogin(auth: auth));
    await tester.pumpAndSettle();

    // Validasi form kosong.
    await tester.tap(find.widgetWithText(FilledButton, 'Masuk'));
    await tester.pump();
    expect(find.text('Email wajib diisi'), findsOneWidget);
    expect(find.text('Password wajib diisi'), findsOneWidget);
    expect(auth.loginCalls, 0);

    // Toggle visibility password.
    final toggleBtn = find.byTooltip('Tampilkan password');
    expect(toggleBtn, findsOneWidget);
    await tester.tap(toggleBtn);
    await tester.pump();
    expect(find.byTooltip('Sembunyikan password'), findsOneWidget);

    // Dialog lupa password.
    await tester.tap(find.text('Lupa password?'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsOneWidget);
    await tester.enterText(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(TextField),
      ),
      'reset@example.com',
    );
    await tester.tap(find.text('Kirim tautan'));
    await tester.pumpAndSettle();
    expect(auth.resetCalls, 1);
    expect(auth.lastResetEmail, 'reset@example.com');
    expect(find.byType(SnackBar), findsOneWidget);

    // Tunggu SnackBar selesai sebelum mengetuk link di dasar layar.
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();

    // Tombol Google.
    final googleBtn = find.widgetWithText(
      OutlinedButton,
      'Masuk dengan Google',
    );
    await tester.ensureVisible(googleBtn);
    await tester.tap(googleBtn);
    await tester.pump();
    expect(auth.googleCalls, 1);

    // Beralih ke Daftar lewat link bawah dan kembali ke Masuk.
    final daftarLink = find.widgetWithText(TextButton, 'Daftar');
    await tester.ensureVisible(daftarLink);
    await tester.tap(daftarLink);
    await tester.pumpAndSettle();
    expect(find.text('Nama Lengkap'), findsOneWidget);

    final masukLink = find.widgetWithText(TextButton, 'Masuk');
    await tester.ensureVisible(masukLink);
    await tester.tap(masukLink);
    await tester.pumpAndSettle();
    expect(find.text('Lupa password?'), findsOneWidget);
  });

  testWidgets('no overflow across breakpoints, dark theme, and open keyboard', (
    tester,
  ) async {
    addTearDown(tester.view.reset);
    const sizes = [
      Size(320, 480),
      Size(390, 844),
      Size(640, 320),
      Size(800, 1280),
    ];

    for (final size in sizes) {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;

      for (final isRegister in [false, true]) {
        await tester.pumpWidget(
          _wrapLogin(
            auth: _FakeAuthProvider(),
            initialRegister: isRegister,
            themeMode: ThemeMode.dark,
            viewInsets: const EdgeInsets.only(bottom: 240),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(DiskonGameLogo), findsOneWidget);
        expect(tester.takeException(), isNull, reason: 'overflow at $size');
      }
    }
  });
}
