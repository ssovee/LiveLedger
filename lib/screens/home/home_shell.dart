import 'package:flutter/material.dart';

import '../../widgets/demo_store_builder.dart';

import '../../core/theme/app_theme.dart';
import '../../data/demo_store.dart';
import '../../widgets/screen_components.dart';
import '../dashboard/dashboard_screen.dart';
import '../features/advanced_features.dart';
import '../more/more_screen.dart';
import '../parties/parties_screen.dart';
import '../reports/reports_screen.dart';
import '../vouchers/voucher_form.dart';
import '../vouchers/vouchers_screen.dart';

class DemoShell extends StatefulWidget {
  const DemoShell({required this.store, super.key});
  final DemoStore store;

  @override
  State<DemoShell> createState() => _DemoShellState();
}

class _DemoShellState extends State<DemoShell> {
  int selected = 0;

  void goTo(int index) => setState(() => selected = index);

  @override
  Widget build(BuildContext context) => DemoStoreBuilder(
    store: widget.store,
    builder: (context) => Scaffold(
      appBar: AppBar(
        title: Image.asset('assets/images/liveledger-logo.png', height: 38),
        actions: [
          TextButton.icon(
            onPressed: () => _chooseCompany(context),
            icon: const Icon(Icons.business_outlined, size: 18),
            label: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 104),
              child: Text(
                widget.store.company,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: ink, fontWeight: FontWeight.w600),
              ),
            ),
          ),
          IconButton(
            tooltip: 'Notifications',
            onPressed: () => Navigator.push<void>(
              context,
              MaterialPageRoute<void>(
                builder: (_) => AdvancedFeatureScreen(
                  title: 'Notifications',
                  store: widget.store,
                ),
              ),
            ),
            icon: Badge(
              isLabelVisible: widget.store.unreadNotifications > 0,
              label: Text('${widget.store.unreadNotifications}'),
              child: const Icon(Icons.notifications_none_rounded),
            ),
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: IndexedStack(
        index: selected,
        children: [
          DashboardScreen(store: widget.store, onNavigate: goTo),
          ReportsScreen(),
          PartiesScreen(store: widget.store),
          VouchersScreen(store: widget.store),
          MoreScreen(store: widget.store, onNavigate: goTo),
        ],
      ),
      floatingActionButton: selected == 3
          ? FloatingActionButton.extended(
              onPressed: () => showVoucherForm(context, widget.store),
              icon: const Icon(Icons.add),
              label: const Text('Create'),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: selected,
        onDestinationSelected: goTo,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.space_dashboard_outlined),
            selectedIcon: Icon(Icons.space_dashboard),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.insert_chart_outlined),
            selectedIcon: Icon(Icons.insert_chart),
            label: 'Reports',
          ),
          NavigationDestination(
            icon: Icon(Icons.people_outline),
            selectedIcon: Icon(Icons.people),
            label: 'Parties',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long),
            label: 'Vouchers',
          ),
          NavigationDestination(
            icon: Icon(Icons.grid_view_outlined),
            selectedIcon: Icon(Icons.grid_view),
            label: 'More',
          ),
        ],
      ),
    ),
  );

  Future<void> _chooseCompany(BuildContext context) async {
    await showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      builder: (sheetContext) => ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.all(18),
        children: [
          const Text(
            'Choose company',
            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 19),
          ),
          const SizedBox(height: 10),
          for (final company in widget.store.companies)
            ListTile(
              leading: const AppIconBadge(
                icon: Icons.storefront,
                iconColor: brandGreen,
              ),
              title: Text(company),
              trailing: widget.store.company == company
                  ? const Icon(Icons.check, color: brandGreen)
                  : null,
              onTap: () {
                widget.store.selectCompany(company);
                Navigator.pop(sheetContext);
              },
            ),
        ],
      ),
    );
  }
}
