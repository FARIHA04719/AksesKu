import 'package:flutter/material.dart';

import '../state/app_state.dart';
import '../widgets/widgets.dart';
import 'admin/admin_queue_screen.dart';
import 'admin/admin_reports_screen.dart';
import 'admin/admin_summary_screen.dart';
import 'home/home_screen.dart';
import 'profile/favorites_screen.dart';
import 'profile/profile_screen.dart';
import 'reports/reports_screen.dart';

class Shell extends StatefulWidget {
  final bool admin;
  const Shell({super.key, required this.admin});
  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  int _i = 0;
  void _go(int i) {
    setState(() => _i = i);
    // Ambil data terbaru dari server setiap pindah tab (antrean, laporan, favorit, dst).
    if (app.repo.isRemote) app.refresh();
  }

  @override
  Widget build(BuildContext context) {
    final admin = widget.admin;
    final pages = <Widget>[
      if (admin) ...[
        const AdminQueueScreen(),
        const AdminReportsScreen(),
        const AdminSummaryScreen(),
      ] else ...[
        const HomeScreen(),
        const FavoritesScreen(),
        const ReportsScreen(),
      ],
      ProfileScreen(onGoTab: _go),
    ];
    final items = admin
        ? <(IconData, String)>[
            (Icons.inbox_outlined, 'Antrean'),
            (Icons.flag_outlined, 'Laporan'),
            (Icons.bar_chart, 'Ringkasan'),
            (Icons.person_outline, 'Profil'),
          ]
        : <(IconData, String)>[
            (Icons.map_outlined, 'Peta'),
            (Icons.favorite_border, 'Favorit'),
            (Icons.flag_outlined, 'Laporan'),
            (Icons.person_outline, 'Profil'),
          ];
    return Scaffold(
      body: IndexedStack(index: _i, children: pages),
      bottomNavigationBar: AkNavBar(items: items, index: _i, onTap: _go),
    );
  }
}
