import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../data/demo_store.dart';
import '../screens/companies/company_selection_screen.dart';

class LedgerAppBar extends StatelessWidget implements PreferredSizeWidget {
  const LedgerAppBar({
    required this.store,
    required this.onSearch,
    required this.onCreateBill,
    super.key,
  });

  final DemoStore store;
  final VoidCallback onSearch;
  final VoidCallback onCreateBill;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight + 4);

  @override
  Widget build(BuildContext context) => AppBar(
    titleSpacing: 0,
    title: TextButton(
      onPressed: () => Navigator.of(context).push<void>(
        MaterialPageRoute<void>(
          builder: (_) => CompanySelectionScreen(store: store),
        ),
      ),
      style: TextButton.styleFrom(
        foregroundColor: ink,
        padding: EdgeInsets.zero,
        alignment: Alignment.centerLeft,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: Text(
                  store.company.toUpperCase(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: ink,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const Icon(Icons.expand_more, size: 18),
            ],
          ),
          Text(
            'Synced ${store.lastSync}',
            style: const TextStyle(color: muted, fontSize: 10),
          ),
        ],
      ),
    ),
    actions: [
      IconButton(
        tooltip: 'Search',
        onPressed: onSearch,
        icon: const Icon(Icons.search_rounded),
      ),
      TextButton(
        onPressed: onCreateBill,
        style: TextButton.styleFrom(
          foregroundColor: ink,
          padding: const EdgeInsets.symmetric(horizontal: 8),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Create Bill', style: TextStyle(fontWeight: FontWeight.w600)),
            Icon(Icons.chevron_right, size: 18),
          ],
        ),
      ),
      const SizedBox(width: 4),
    ],
  );
}
