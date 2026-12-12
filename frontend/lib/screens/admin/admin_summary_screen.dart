import 'package:flutter/material.dart';

import '../../core/theme.dart';
import '../../data/mock_data.dart';
import '../../state/app_state.dart';
import '../../widgets/widgets.dart';

// ======================= RINGKASAN =======================

class AdminSummaryScreen extends StatelessWidget {
  const AdminSummaryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: app,
      builder: (ctx, _) {
        final c = ctx.c;
        final tt = ctx.tt;
        final st = app.stats;
        final facilities = st?.facilities ?? kPlaces.fold<int>(0, (s, p) => s + p.facilities.length);
        final places = st?.places ?? kPlaces.length;
        final top = st != null
            ? st.top
            : <(String, int)>[
                ('Tunjungan Plaza', 6),
                ('RSUD Dr. Soetomo', 4),
                ('Stasiun Gubeng', 2),
                ('Taman Bungkul', 1),
              ];
        final topMax = top.fold<int>(1, (m, t) => t.$2 > m ? t.$2 : m);
        Widget stat(IconData i, String n, String l) => AkCard(
              child: Row(children: [
                IconTile(i),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(n, style: tt.headlineMedium),
                    Text(l, style: tt.bodyMedium?.copyWith(color: c.text2)),
                  ]),
                ),
              ]),
            );
        return Scaffold(
          body: SafeArea(
            bottom: false,
            child: ListView(padding: const EdgeInsets.all(16), children: [
              Text('Ringkasan', style: tt.headlineMedium),
              const SizedBox(height: 16),
              stat(Icons.place_outlined, '$places', 'Tempat terdata'),
              const SizedBox(height: 12),
              stat(Icons.accessible, '$facilities', 'Fasilitas tercatat'),
              const SizedBox(height: 12),
              stat(Icons.flag_outlined, '${app.openReports}', 'Laporan terbuka'),
              const SizedBox(height: 24),
              Text('Tempat paling banyak dilaporkan', style: tt.titleLarge),
              const SizedBox(height: 12),
              AkCard(
                child: Column(children: [
                  for (final t in top)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Row(children: [
                          Expanded(child: Text(t.$1, style: tt.bodyLarge)),
                          Text('${t.$2} laporan', style: tt.labelMedium),
                        ]),
                        const SizedBox(height: 6),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(5),
                          child: LinearProgressIndicator(
                              value: t.$2 / topMax,
                              minHeight: 10,
                              color: c.primary,
                              backgroundColor: c.surfaceAlt),
                        ),
                      ]),
                    ),
                ]),
              ),
            ]),
          ),
        );
      },
    );
  }
}

