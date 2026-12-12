import 'package:flutter/material.dart';

import '../../core/router.dart';
import '../../core/theme.dart';
import '../../state/app_state.dart';
import '../../widgets/widgets.dart';

/// Layar pembuka: logo, slogan, ilustrasi, dan tombol mulai.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    app.bootstrap();
  }

  void _start() {
    // Sesi tersimpan (token masih berlaku) -> langsung ke beranda sesuai peran.
    if (app.loggedIn) {
      Navigator.of(context).pushReplacementNamed(AppRoutes.shell, arguments: app.isAdmin);
    } else {
      Navigator.of(context).pushReplacementNamed(AppRoutes.onboarding);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final tt = context.tt;
    return ListenableBuilder(
      listenable: app,
      builder: (context, _) => _body(context, c, tt),
    );
  }

  Widget _body(BuildContext context, Pal c, TextTheme tt) {
    return Scaffold(
      body: SafeArea(
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: const Duration(milliseconds: 700),
          curve: Curves.easeOut,
          builder: (context, v, child) => Opacity(
            opacity: v,
            child: Transform.translate(offset: Offset(0, (1 - v) * 16), child: child),
          ),
          child: Column(children: [
            Expanded(
              flex: 4,
              child: Center(
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  const AkLogo(width: 300),
                  const SizedBox(height: 12),
                  Text('Temukan. Akses. Berbagi.',
                      style: tt.titleMedium?.copyWith(color: c.text2)),
                ]),
              ),
            ),
            Expanded(
              flex: 4,
              child: Align(
                alignment: Alignment.bottomCenter,
                child: ExcludeSemantics(
                  child: Image.asset(sceneAsset(context, 'splash'),
                      fit: BoxFit.contain, width: double.infinity),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
              child: Column(children: [
                if (!app.ready)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                      const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2.5)),
                      const SizedBox(width: 10),
                      Text('Menghubungkan ke server...', style: tt.bodyMedium?.copyWith(color: c.text2)),
                    ]),
                  ),
                if (app.ready && app.offline) ...[
                  const InfoBanner(
                      'Server belum tersambung. Aplikasi berjalan dengan data demo (offline). Jalankan backend lalu coba lagi.',
                      icon: Icons.cloud_off_outlined),
                  AkButton('Coba sambungkan lagi',
                      kind: BtnKind.text, icon: Icons.refresh, onPressed: app.reconnect),
                  const SizedBox(height: 4),
                ],
                AkButton(app.loggedIn ? 'Lanjutkan sebagai ${app.name}' : 'Mulai Sekarang',
                    icon: Icons.arrow_forward_rounded, onPressed: app.ready ? _start : null),
              ]),
            ),
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text('Aplikasi peta fasilitas ramah disabilitas',
                  style: tt.bodySmall?.copyWith(color: c.text2)),
            ),
          ]),
        ),
      ),
    );
  }
}
