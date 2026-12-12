import 'package:flutter/material.dart';

import '../../core/router.dart';
import '../../core/theme.dart';
import '../../services/repository.dart';
import '../../state/app_state.dart';
import '../../widgets/widgets.dart';

// ======================= MASUK / DAFTAR =======================

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _email = TextEditingController(text: 'user@aksesku.test');
  final _pass = TextEditingController();
  final _name = TextEditingController();
  bool _register = false, _show = false, _loading = false, _admin = false;
  String? _banner, _emailErr, _passErr;

  @override
  void dispose() {
    _email.dispose();
    _pass.dispose();
    _name.dispose();
    super.dispose();
  }

  void _setRole(bool admin) {
    if (admin == _admin) return;
    setState(() {
      _admin = admin;
      _register = false;
      _banner = _emailErr = _passErr = null;
      _email.text = admin ? 'admin@aksesku.test' : 'user@aksesku.test';
      _pass.clear();
    });
  }

  Future<void> _submit() async {
    final mail = _email.text.trim();
    String? e1, e2;
    if (_register && !mail.contains('@')) {
      e1 = 'Tulis email dengan benar, contoh: nama@email.com';
    } else if (mail.length < 3) {
      e1 = 'Tulis email atau username Anda.';
    }
    if (_pass.text.length < 8) {
      e2 = 'Kata sandi minimal 8 karakter. Tambahkan ${8 - _pass.text.length} karakter lagi.';
    }
    if (e1 != null || e2 != null) {
      setState(() {
        _emailErr = e1;
        _passErr = e2;
        _banner = _register ? null : 'Email/username atau kata sandi salah. Periksa lagi, lalu coba masuk.';
      });
      return;
    }
    setState(() {
      _loading = true;
      _banner = _emailErr = _passErr = null;
    });
    try {
      if (_register) {
        await app.register(_name.text, mail, _pass.text);
      } else {
        await app.signIn(mail, _pass.text, admin: _admin);
      }
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _banner = e.message;
      });
      return;
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _banner = 'Terjadi kesalahan. Coba lagi.';
      });
      return;
    }
    if (!mounted) return;
    Navigator.of(context).pushNamedAndRemoveUntil(
        AppRoutes.shell, (r) => false,
        arguments: app.isAdmin);
  }

  void _guest() {
    app.guest();
    Navigator.of(context).pushNamedAndRemoveUntil(
        AppRoutes.shell, (r) => false,
        arguments: false);
  }

  void _forgot() {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: ctx.c.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Lupa kata sandi?', style: ctx.tt.titleLarge),
        content: Text(
            'Fitur atur ulang kata sandi lewat email belum tersedia di versi ini. Hubungi admin AksesKu untuk mengatur ulang kata sandi Anda.',
            style: ctx.tt.bodyLarge),
        actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Mengerti'))],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final tt = context.tt;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListView(padding: const EdgeInsets.fromLTRB(24, 16, 24, 24), children: [
              const SizedBox(height: 8),
              const Center(child: AkLogo(markOnly: true, width: 84)),
              const SizedBox(height: 16),
              Center(
                child: Semantics(
                  header: true,
                  child: Text(_register ? 'Daftar ke AksesKu' : (_admin ? 'Masuk sebagai Admin' : 'Masuk ke AksesKu'),
                      textAlign: TextAlign.center, style: tt.headlineMedium),
                ),
              ),
              const SizedBox(height: 4),
              Center(
                child: Text(
                    _register
                        ? 'Buat akun agar bisa berkontribusi.'
                        : (_admin ? 'Khusus pengelola: verifikasi data dan tangani laporan.' : 'Selamat datang kembali!'),
                    textAlign: TextAlign.center,
                    style: tt.bodyLarge?.copyWith(color: c.text2)),
              ),
              const SizedBox(height: 16),
              if (!_register)
                SegmentedButton<bool>(
                  showSelectedIcon: false,
                  segments: const [
                    ButtonSegment(value: false, icon: Icon(Icons.person_outline), label: Text('Pengguna')),
                    ButtonSegment(value: true, icon: Icon(Icons.admin_panel_settings_outlined), label: Text('Admin')),
                  ],
                  selected: {_admin},
                  onSelectionChanged: (v) => _setRole(v.first),
                ),
              const SizedBox(height: 16),
              if (app.offline) ...[
                const InfoBanner(
                    'Server tidak terhubung, aplikasi memakai data demo (offline). Kata sandi bebas, minimal 8 karakter.',
                    icon: Icons.cloud_off_outlined),
                const SizedBox(height: 16),
              ],
              if (_banner != null) ...[
                InfoBanner(_banner!, icon: Icons.error_outline, error: true),
                const SizedBox(height: 16),
              ],
              if (_register) ...[
                AkField(label: 'Nama', controller: _name, hint: 'Nama kamu'),
                const SizedBox(height: 16),
              ],
              AkField(
                  label: _register ? 'Email' : 'Email atau Username',
                  controller: _email,
                  hint: _register ? 'nama@email.com' : 'nama@email.com atau username',
                  keyboardType: TextInputType.emailAddress,
                  error: _emailErr),
              const SizedBox(height: 16),
              AkField(
                label: 'Password',
                controller: _pass,
                obscure: !_show,
                hint: 'Minimal 8 karakter',
                error: _passErr,
                suffix: IconButton(
                  tooltip: _show ? 'Sembunyikan kata sandi' : 'Tampilkan kata sandi',
                  icon: Icon(_show ? Icons.visibility_off_outlined : Icons.visibility_outlined),
                  onPressed: () => setState(() => _show = !_show),
                ),
              ),
              const SizedBox(height: 24),
              AkButton(_register ? 'Daftar' : (_admin ? 'Masuk sebagai Admin' : 'Masuk'),
                  icon: _admin && !_register ? Icons.admin_panel_settings_outlined : null,
                  loading: _loading,
                  onPressed: _submit),
              const SizedBox(height: 16),
              Row(children: [
                Expanded(child: Divider(color: c.border)),
                Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Text('atau', style: tt.bodyMedium?.copyWith(color: c.text2))),
                Expanded(child: Divider(color: c.border)),
              ]),
              const SizedBox(height: 16),
              if (!_admin)
                AkButton(_register ? 'Sudah punya akun? Masuk' : 'Daftar Akun',
                    kind: BtnKind.outline,
                    onPressed: () => setState(() {
                          _register = !_register;
                          _banner = _emailErr = _passErr = null;
                        })),
              const SizedBox(height: 8),
              if (!_register)
                Center(child: AkButton('Lupa Password?', kind: BtnKind.text, expand: false, onPressed: _forgot)),
              if (!_admin)
                Center(child: AkButton('Lihat peta tanpa masuk', kind: BtnKind.text, expand: false, onPressed: _guest)),
              const SizedBox(height: 8),
              AkCard(
                color: c.primaryTint,
                borderColor: c.primaryTint,
                child: Text(
                    app.offline
                        ? 'Mode demo offline: akun user@aksesku.test (pengguna) atau admin@aksesku.test (admin), kata sandi bebas minimal 8 karakter.'
                        : (_admin
                            ? 'Akun admin demo: admin@aksesku.test / admin12345'
                            : 'Akun pengguna demo: user@aksesku.test / user12345'),
                    style: tt.bodyMedium),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}
