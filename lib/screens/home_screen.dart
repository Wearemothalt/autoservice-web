import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../models/app_user.dart';
import '../state/auth_notifier.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthNotifier>();
    final u = auth.user;

    Widget btn(String label, String path) => Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: () => context.go(path),
              child: Text(label),
            ),
          ),
        );

    return Scaffold(
      appBar: AppBar(
        title: Text(u?.displayName ?? 'Автосервис'),
        actions: [
          if (u != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Center(child: Text(u.role.label)),
            ),
          IconButton(
            tooltip: 'Выйти',
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await auth.logout();
              if (context.mounted) context.go('/login');
            },
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                btn('Заказ-наряды', '/orders'),
                btn('Автомобили', '/vehicles'),
                if (auth.isRole(Role.client))
                  btn('Мои записи на пост', '/appointments'),
                if (auth.isRole(Role.mechanic))
                  btn('Склад запчастей и услуги', '/catalog'),
                if (auth.isRole(Role.manager)) ...[
                  btn('Клиенты', '/customers'),
                  btn('Механики', '/mechanics'),
                  btn('Посты (боксы)', '/bays'),
                  btn('Отчёт по выручке', '/report'),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}