import 'package:flutter/material.dart';

import '../../core/router.dart';
import '../../core/theme.dart';
import '../../widgets/widgets.dart';

class _Onb {
  final String image, title, body;
  const _Onb(this.image, this.title, this.body);
}

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});
  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _pc = PageController();
  int _i = 0;

  static const _pages = [
    _Onb('onboarding_1', 'Akses untuk Semua Orang',
        'Temukan fasilitas ramah disabilitas di sekitar Anda dengan mudah: ramp, lift, toilet khusus, dan guiding block.'),
    _Onb('onboarding_2', 'Informasi Terverifikasi',
        'Setiap fasilitas punya status verifikasi admin, kondisi terkini, dan tanggal terakhir dicek, jadi Anda tahu sebelum berangkat.'),
    _Onb('onboarding_3', 'Bantu Sesama, Cukup Satu Layar',
        'Tambahkan tempat baru atau laporkan fasilitas yang rusak. Admin memeriksanya agar data tetap bisa dipercaya.'),
  ];

  @override
  void dispose() {
    _pc.dispose();
    super.dispose();
  }

  void _toLogin() => Navigator.of(context).pushReplacementNamed(AppRoutes.login);

  void _next() {
    if (_i < _pages.length - 1) {
      _pc.nextPage(duration: const Duration(milliseconds: 280), curve: Curves.easeOut);
    } else {
      _toLogin();
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final tt = context.tt;
    final last = _i == _pages.length - 1;
    return Scaffold(
      body: SafeArea(
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 8, 0),
            child: Row(children: [
              const AkLogo(width: 120),
              const Spacer(),
              if (!last) AkButton('Lewati', kind: BtnKind.text, expand: false, onPressed: _toLogin),
            ]),
          ),
          Expanded(
            child: PageView.builder(
              controller: _pc,
              itemCount: _pages.length,
              onPageChanged: (v) => setState(() => _i = v),
              itemBuilder: (ctx, i) {
                final p = _pages[i];
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(children: [
                    Expanded(
                      child: ExcludeSemantics(
                        child: Image.asset(sceneAsset(ctx, p.image), fit: BoxFit.contain),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Semantics(
                      header: true,
                      child: Text(p.title,
                          textAlign: TextAlign.center, style: tt.displaySmall),
                    ),
                    const SizedBox(height: 12),
                    Text(p.body,
                        textAlign: TextAlign.center,
                        style: tt.bodyLarge?.copyWith(color: c.text2)),
                  ]),
                );
              },
            ),
          ),
          const SizedBox(height: 16),
          Semantics(
            label: 'Halaman ${_i + 1} dari ${_pages.length}',
            child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              for (var i = 0; i < _pages.length; i++)
                AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  width: i == _i ? 32 : 10,
                  height: 10,
                  decoration: BoxDecoration(
                      color: i == _i ? c.primary : c.borderStrong,
                      borderRadius: BorderRadius.circular(5)),
                ),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
            child: AkButton(last ? 'Mulai' : 'Lanjut',
                icon: last ? Icons.check_rounded : Icons.arrow_forward_rounded,
                onPressed: _next),
          ),
        ]),
      ),
    );
  }
}
