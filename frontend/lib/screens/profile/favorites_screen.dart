import 'package:flutter/material.dart';

import '../../core/router.dart';
import '../../core/theme.dart';
import '../../data/models.dart';
import '../../data/mock_data.dart';
import '../../state/app_state.dart';
import '../../widgets/widgets.dart';

// ======================= FAVORIT =======================

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: app,
      builder: (ctx, _) {
        final c = ctx.c;
        final favs = app.loggedIn
            ? kPlaces.where((p) => app.favorites.contains(p.id)).toList()
            : <Place>[];
        return Scaffold(
          body: SafeArea(
            bottom: false,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Favorit', style: ctx.tt.headlineMedium),
                  Text(app.loggedIn ? '${favs.length} tempat tersimpan' : 'Belum masuk',
                      style: ctx.tt.bodyMedium?.copyWith(color: c.text2)),
                ]),
              ),
              Expanded(
                child: favs.isEmpty
                    ? EmptyState(
                        icon: app.loggedIn ? Icons.favorite_border : Icons.lock_outline,
                        title: app.loggedIn ? 'Belum ada favorit' : 'Masuk untuk menyimpan favorit',
                        body: app.loggedIn
                            ? 'Ketuk ikon hati di halaman tempat untuk menyimpannya di sini.'
                            : 'Favoritmu akan tersimpan di akun dan bisa dibuka kapan saja.',
                        action: app.loggedIn ? null : 'Masuk',
                        onAction: app.loggedIn
                            ? null
                            : () => Navigator.of(ctx).pushNamed(AppRoutes.login))
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                        itemCount: favs.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 12),
                        itemBuilder: (_, i) => PlaceCard(
                          place: favs[i],
                          onTap: () => Navigator.of(ctx)
                              .pushNamed(AppRoutes.place, arguments: favs[i]),
                        ),
                      ),
              ),
            ]),
          ),
        );
      },
    );
  }
}

