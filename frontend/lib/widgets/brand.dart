import 'package:flutter/material.dart';

/// True jika tema gelap sedang aktif.
bool isDarkMode(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark;

/// Aset ilustrasi menurut tema, contoh: sceneAsset(context, 'splash').
String sceneAsset(BuildContext context, String name) =>
    'assets/images/$name${isDarkMode(context) ? '_dark' : ''}.png';

/// Logo AksesKu. [markOnly] true = hanya pin (ikon), false = pin + tulisan.
class AkLogo extends StatelessWidget {
  final double width;
  final bool markOnly;
  const AkLogo({super.key, this.width = 280, this.markOnly = false});

  @override
  Widget build(BuildContext context) {
    final dark = isDarkMode(context);
    final name = markOnly
        ? (dark ? 'logo_mark_dark' : 'logo_mark')
        : (dark ? 'logo_full_dark' : 'logo_full');
    return Semantics(
      label: 'AksesKu',
      image: true,
      child: ExcludeSemantics(
        child: Image.asset('assets/images/$name.png', width: width, fit: BoxFit.contain),
      ),
    );
  }
}
