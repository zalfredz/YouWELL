import 'package:flutter/material.dart';
import 'package:youwell/application/app_auth_controller.dart';

/// Small, scrollable auth screens. No user data or raw OAuth errors in messages.
class AuthPage extends StatelessWidget {
  const AuthPage({
    super.key,
    required this.title,
    required this.message,
    this.busy = false,
    this.actions = const [],
  });
  final String title, message;
  final bool busy;
  final List<Widget> actions;
  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Icon(Icons.eco_rounded, size: 64),
                const SizedBox(height: 20),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 12),
                Text(message, textAlign: TextAlign.center),
                const SizedBox(height: 24),
                if (busy) const Center(child: CircularProgressIndicator()),
                for (final action in actions) ...[
                  const SizedBox(height: 12),
                  action,
                ],
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

class AuthStagePage extends StatelessWidget {
  const AuthStagePage({super.key, required this.auth});
  final AppAuthController auth;
  @override
  Widget build(BuildContext context) => switch (auth.stage) {
    AuthStage.loading => const AuthPage(
      title: 'Menyiapkan akun',
      message: 'Membuka progres pada perangkat ini.',
      busy: true,
    ),
    AuthStage.importChoice => AuthPage(
      title: 'Lanjutkan progresmu?',
      message:
          'Ada progres lama di HP ini. Gunakan dengan akun ini atau mulai baru. Salinan lama tetap tersimpan.',
      actions: [
        FilledButton(
          onPressed: () => auth.chooseLegacy(import: true),
          child: const Text('Gunakan progres lama'),
        ),
        OutlinedButton(
          onPressed: () => auth.chooseLegacy(import: false),
          child: const Text('Mulai baru di akun ini'),
        ),
        TextButton(onPressed: auth.signOut, child: const Text('Ganti akun')),
      ],
    ),
    AuthStage.signingIn => AuthPage(
      title: 'Lanjutkan di Google',
      message:
          'Pilih akun di browser. Jika dibatalkan, kamu bisa mencoba lagi.',
      busy: true,
      actions: [
        TextButton(
          onPressed: auth.signOut,
          child: const Text('Batalkan login'),
        ),
      ],
    ),
    _ => AuthPage(
      title: 'Selamat datang di YouWELL',
      message:
          auth.error ??
          'Lanjutkan progres di perangkatmu lewat akun Google. Komunitas tetap menggunakan alias; catatan pribadi tidak diunggah, dan foto Meal Snap dihapus dari server setelah diverifikasi.',
      actions: [
        FilledButton.icon(
          onPressed: auth.signIn,
          icon: const Icon(Icons.login_rounded),
          label: const Text('Masuk dengan Google'),
        ),
        if (auth.stage == AuthStage.error) ...[
          OutlinedButton(
            onPressed: auth.retry,
            child: const Text('Coba buka sesi lagi'),
          ),
          TextButton(
            onPressed: auth.signOut,
            child: const Text('Keluar dari sesi'),
          ),
        ],
      ],
    ),
  };
}
