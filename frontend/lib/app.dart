import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/router.dart';
import 'core/theme.dart';
import 'state/app_state.dart';

/// Lebar maksimum "bingkai ponsel" saat dibuka di web/desktop.
const double kPhoneMaxWidth = 460;

/// Agar geser dengan mouse/trackpad (web & desktop) berfungsi seperti sentuhan di ponsel.
class AppScrollBehavior extends MaterialScrollBehavior {
  const AppScrollBehavior();
  @override
  Set<PointerDeviceKind> get dragDevices => {
        PointerDeviceKind.touch,
        PointerDeviceKind.mouse,
        PointerDeviceKind.stylus,
        PointerDeviceKind.trackpad,
      };
}

class AksesKuApp extends StatelessWidget {
  const AksesKuApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: app,
      builder: (context, _) => MaterialApp(
        title: 'AksesKu',
        debugShowCheckedModeBanner: false,
        theme: buildTheme(Brightness.light),
        darkTheme: buildTheme(Brightness.dark),
        themeMode: app.themeMode,
        scrollBehavior: const AppScrollBehavior(),
        locale: const Locale('id', 'ID'),
        supportedLocales: const [Locale('id', 'ID')],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        initialRoute: AppRoutes.splash,
        onGenerateRoute: AppRouter.onGenerate,
        builder: (ctx, child) {
          final mq = MediaQuery.of(ctx);
          // Ukuran huruf mengikuti sistem, dibatasi 100%-200%.
          var data = mq.copyWith(
              textScaler:
                  mq.textScaler.clamp(minScaleFactor: 1.0, maxScaleFactor: 2.0));
          Widget body = child ?? const SizedBox.shrink();
          // Di layar lebar (web/desktop/tablet) tampilkan aplikasi sebagai kolom ponsel di tengah.
          if (mq.size.width > kPhoneMaxWidth + 40) {
            final p = ctx.c;
            data = data.copyWith(size: Size(kPhoneMaxWidth, mq.size.height));
            body = ColoredBox(
              color: p.surfaceAlt,
              child: Center(
                child: Container(
                  width: kPhoneMaxWidth,
                  decoration: BoxDecoration(
                    border: Border.symmetric(
                        vertical: BorderSide(color: p.border, width: 1)),
                    boxShadow: const [
                      BoxShadow(
                          color: Color(0x33000000), blurRadius: 24, offset: Offset(0, 4)),
                    ],
                  ),
                  child: ClipRect(child: body),
                ),
              ),
            );
          }
          return MediaQuery(data: data, child: body);
        },
      ),
    );
  }
}
