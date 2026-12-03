import 'package:flutter/material.dart';

import '../../widgets/demo_store_builder.dart';

import '../../data/api/business_api_client.dart';
import '../../data/api/tally_data_service.dart';
import '../../data/demo_store.dart';
import '../../widgets/app_bar.dart';
import '../../widgets/bottom_navigation_bar.dart';
import '../notifications/notifications_screen.dart';
import '../dashboard/dashboard_screen.dart';
import '../more/more_screen.dart';
import '../parties/parties_screen.dart';
import '../reports/reports_screen.dart';
import '../vouchers/voucher_form.dart';
import '../vouchers/vouchers_screen.dart';

class DemoShell extends StatefulWidget {
  const DemoShell({required this.store, required this.apiClient, super.key});

  final DemoStore store;
  final BusinessApiClient apiClient;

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
      appBar: LedgerAppBar(
        store: widget.store,
        onNotifications: () => openNotificationsScreen(context, widget.store),
      ),
      body: IndexedStack(
        index: selected,
        children: [
          DashboardScreen(
            store: widget.store,
            onNavigate: goTo,
            tallyDataService: widget.apiClient.sessionProvider() == null
                ? null
                : TallyDataService(
                    client: widget.apiClient,
                    baseUri: widget.apiClient.baseUri,
                  ),
          ),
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
      bottomNavigationBar: LedgerBottomNavigationBar(
        selectedIndex: selected,
        onDestinationSelected: goTo,
      ),
    ),
  );
}
