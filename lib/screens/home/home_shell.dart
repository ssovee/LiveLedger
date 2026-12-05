import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../widgets/demo_store_builder.dart';

import '../../data/api/business_api_client.dart';
import '../../data/api/tally_data_service.dart';
import '../../data/demo_store.dart';
import '../../widgets/app_bar.dart';
import '../../widgets/bottom_navigation_bar.dart';
import '../features/inventory_screens.dart';
import '../dashboard/dashboard_screen.dart';
import '../more/more_screen.dart';
import '../collect/collect_screen.dart';
import '../reports/reports_screen.dart';
import 'home_search_screen.dart';
import '../vouchers/voucher_form.dart';
import '../vouchers/vouchers_screen.dart';
import '../ledgers/ledgers_screen.dart';

class DemoShell extends StatefulWidget {
  const DemoShell({
    required this.store,
    required this.apiClient,
    required this.onLogout,
    super.key,
  });

  final DemoStore store;
  final BusinessApiClient apiClient;
  final Future<void> Function() onLogout;

  @override
  State<DemoShell> createState() => _DemoShellState();
}

class _DemoShellState extends State<DemoShell> {
  int selected = 0;
  bool isHomeSearchOpen = false;
  bool isItemsSearchOpen = false;

  void goTo(int index) => setState(() {
    selected = index;
    isHomeSearchOpen = false;
    isItemsSearchOpen = false;
  });

  void _openItemsSearch() => setState(() => isItemsSearchOpen = true);

  void _navigateFromDrawer(int index) {
    Navigator.of(context).pop();
    goTo(index);
  }

  Future<void> _search() async {
    if (selected == 0) {
      setState(() => isHomeSearchOpen = true);
      return;
    }

    final destination = await showSearch<int?>(
      context: context,
      delegate: _BusinessSearchDelegate(widget.store),
    );
    if (destination != null && mounted) goTo(destination);
  }

  @override
  Widget build(BuildContext context) => DemoStoreBuilder(
    store: widget.store,
    builder: (context) => Scaffold(
      appBar:
          isHomeSearchOpen ||
              isItemsSearchOpen ||
              selected == 2 ||
              selected == 1 ||
              selected == 3 ||
              selected == 4 ||
              selected == 5
          ? null
          : LedgerAppBar(
              store: widget.store,
              onSearch: _search,
              onCreateBill: () =>
                  showVoucherForm(context, widget.store, type: 'Sales'),
            ),
      drawer: Drawer(
        width: MediaQuery.sizeOf(context).width * .93,
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        child: SafeArea(
          child: MoreScreen(
            store: widget.store,
            onNavigate: _navigateFromDrawer,
            onLogout: widget.onLogout,
          ),
        ),
      ),
      body: isHomeSearchOpen
          ? HomeSearchScreen(
              store: widget.store,
              onBack: () => setState(() => isHomeSearchOpen = false),
              onNavigate: goTo,
            )
          : isItemsSearchOpen
          ? Container(
              color: LedgerColors.surface,
              child: HomeSearchScreen(
                store: widget.store,
                onBack: () => setState(() => isItemsSearchOpen = false),
                onNavigate: goTo,
              ),
            )
          : IndexedStack(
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
                VouchersScreen(store: widget.store),
                CollectScreen(store: widget.store),
                LedgersScreen(store: widget.store),
                InventoryScreen(
                  store: widget.store,
                  pageTitle: 'Items',
                  onNavigate: goTo,
                  onOpenSummarySearch: _openItemsSearch,
                ),
                ReportsScreen(store: widget.store),
              ],
            ),
      floatingActionButton:
          (selected == 0 || selected == 1 || selected == 3 || selected == 4) &&
              !isHomeSearchOpen &&
              !isItemsSearchOpen
          ? FloatingActionButton.extended(
              heroTag: 'demoShellCreateEntries',
              onPressed: () => showVoucherForm(context, widget.store),
              icon: const Icon(Icons.add),
              backgroundColor: LedgerColors.ink,
              foregroundColor: LedgerColors.surface,
              label: const Text(
                'Create Entries',
                style: TextStyle(fontSize: 12, height: 1.1),
              ),
            )
          : null,
      bottomNavigationBar: LedgerBottomNavigationBar(
        selectedIndex: selected,
        onDestinationSelected: goTo,
      ),
    ),
  );
}

class _BusinessSearchDelegate extends SearchDelegate<int?> {
  _BusinessSearchDelegate(this.store);

  final DemoStore store;

  @override
  String? get searchFieldLabel => 'Search vouchers, parties, items';

  @override
  List<Widget> buildActions(BuildContext context) => [
    if (query.isNotEmpty)
      IconButton(
        tooltip: 'Clear search',
        onPressed: () => query = '',
        icon: const Icon(Icons.clear),
      ),
  ];

  @override
  Widget? buildLeading(BuildContext context) => IconButton(
    tooltip: 'Close search',
    onPressed: () => close(context, null),
    icon: const Icon(Icons.arrow_back),
  );

  @override
  Widget buildResults(BuildContext context) => _buildMatches(context);

  @override
  Widget buildSuggestions(BuildContext context) => _buildMatches(context);

  Widget _buildMatches(BuildContext context) {
    final term = query.trim().toLowerCase();
    if (term.isEmpty) {
      return const Center(child: Text('Search your business records'));
    }

    final results = <({String title, String subtitle, IconData icon, int tab})>[
      for (final voucher in store.vouchers)
        if ('${voucher.party} ${voucher.number} ${voucher.type}'
            .toLowerCase()
            .contains(term))
          (
            title: voucher.party,
            subtitle: '${voucher.type} · ${voucher.number}',
            icon: Icons.receipt_long_outlined,
            tab: 1,
          ),
      for (final party in store.parties)
        if ('${party.name} ${party.group}'.toLowerCase().contains(term))
          (
            title: party.name,
            subtitle: party.group,
            icon: Icons.people_outline,
            tab: 2,
          ),
      for (final item in store.items)
        if ('${item.name} ${item.code} ${item.category}'.toLowerCase().contains(
          term,
        ))
          (
            title: item.name,
            subtitle: '${item.code} · ${item.godown}',
            icon: Icons.inventory_2_outlined,
            tab: 4,
          ),
    ];

    if (results.isEmpty) {
      return const Center(child: Text('No matching records'));
    }
    return ListView.builder(
      itemCount: results.length,
      itemBuilder: (context, index) {
        final result = results[index];
        return ListTile(
          leading: Icon(result.icon),
          title: Text(result.title),
          subtitle: Text(result.subtitle),
          onTap: () => close(context, result.tab),
        );
      },
    );
  }
}
