import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../item_sets/presentation/pages/item_sets_page.dart';
import '../../../items/presentation/pages/items_page.dart';
import '../../../media/presentation/pages/media_page.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  static const _pages = [
    ItemsPage(),
    ItemSetsPage(),
    MediaPage(),
  ];

  String _titleForIndex(int index) {
    switch (index) {
      case 0:
        return 'nav.items'.tr();
      case 1:
        return 'nav.item_sets'.tr();
      case 2:
        return 'nav.media'.tr();
      default:
        return 'common.app_name'.tr();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_titleForIndex(_index)),
        actions: [
          IconButton(
            tooltip: 'search.title'.tr(),
            icon: const Icon(Icons.search),
            onPressed: () => context.pushNamed(AppRoutes.search),
          ),
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'logout') {
                context
                    .read<AuthBloc>()
                    .add(const AuthLogoutRequested());
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem<String>(
                value: 'logout',
                child: Row(
                  children: [
                    const Icon(Icons.logout, size: 20),
                    const SizedBox(width: 12),
                    Text('common.logout'.tr()),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: IndexedStack(index: _index, children: _pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.article_outlined),
            selectedIcon: const Icon(Icons.article),
            label: 'nav.items'.tr(),
          ),
          NavigationDestination(
            icon: const Icon(Icons.collections_bookmark_outlined),
            selectedIcon: const Icon(Icons.collections_bookmark),
            label: 'nav.item_sets'.tr(),
          ),
          NavigationDestination(
            icon: const Icon(Icons.perm_media_outlined),
            selectedIcon: const Icon(Icons.perm_media),
            label: 'nav.media'.tr(),
          ),
        ],
      ),
    );
  }
}
