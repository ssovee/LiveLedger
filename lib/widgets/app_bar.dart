import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';
import '../data/demo_store.dart';

class LedgerAppBar extends StatelessWidget implements PreferredSizeWidget {
  const LedgerAppBar({required this.store, required this.onNotifications, super.key});

  final DemoStore store;
  final VoidCallback onNotifications;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) => AppBar(
    title: Image.asset('assets/images/liveledger-logo.png', height: 38),
    actions: [
      TextButton.icon(
        onPressed: () => _chooseCompany(context),
        icon: const Icon(Icons.business_outlined, size: 18),
        label: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 104),
          child: Text(store.company, overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: ink, fontWeight: FontWeight.w600)),
        ),
      ),
      IconButton(
        tooltip: 'Notifications',
        onPressed: onNotifications,
        icon: Badge(
          isLabelVisible: store.unreadNotifications > 0,
          label: Text('${store.unreadNotifications}'),
          child: const Icon(Icons.notifications_none_rounded),
        ),
      ),
      const SizedBox(width: 6),
    ],
  );

  Future<void> _chooseCompany(BuildContext context) async {
    await showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      builder: (sheetContext) => ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.all(18),
        children: [
          const Text('Choose company', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 19)),
          const SizedBox(height: 10),
          for (final company in store.companies)
            ListTile(
              leading: const Icon(Icons.storefront, color: brandGreen),
              title: Text(company),
              trailing: store.company == company ? const Icon(Icons.check, color: brandGreen) : null,
              onTap: () { store.selectCompany(company); Navigator.pop(sheetContext); },
            ),
        ],
      ),
    );
  }
}
