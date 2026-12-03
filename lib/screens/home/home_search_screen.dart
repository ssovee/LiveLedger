import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../data/demo_store.dart';
import '../../widgets/common_search_screen.dart';

class HomeSearchScreen extends StatefulWidget {
  const HomeSearchScreen({
    required this.store,
    required this.onBack,
    required this.onNavigate,
    super.key,
  });

  final DemoStore store;
  final VoidCallback onBack;
  final ValueChanged<int> onNavigate;

  @override
  State<HomeSearchScreen> createState() => _HomeSearchScreenState();
}

class _HomeSearchScreenState extends State<HomeSearchScreen> {
  final search = TextEditingController();
  String query = '';
  String category = 'All';

  static const categories = ['All', 'Ledgers', 'Vouchers', 'Items'];

  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final results = _searchResults();

    return CommonSearchScreen(
      controller: search,
      hintText: 'Search ledgers, vouchers, items',
      onBack: widget.onBack,
      onChanged: (value) => setState(() => query = value.trim()),
      categories: categories,
      selectedCategory: category,
      onCategorySelected: (value) => setState(() => category = value),
      results: query.isEmpty
          ? const SizedBox.expand()
          : results.isEmpty
          ? Center(
              child: Text(
                'No matching records',
                style: TextStyle(color: colors.onSurfaceVariant),
              ),
            )
          : ListView.separated(
              itemCount: results.length,
              separatorBuilder: (context, index) =>
                  Divider(height: 1, indent: 64, color: colors.outlineVariant),
              itemBuilder: (context, index) {
                final result = results[index];
                return ListTile(
                  leading: Icon(result.icon, color: colors.primary),
                  title: Text(result.title),
                  subtitle: Text(result.subtitle),
                  onTap: () => widget.onNavigate(result.destination),
                );
              },
            ),
    );
  }

  List<_HomeSearchResult> _searchResults() {
    final term = query.toLowerCase();
    if (term.isEmpty) return [];

    final results = <_HomeSearchResult>[];
    if (category == 'All' || category == 'Ledgers') {
      for (final party in widget.store.parties) {
        if ('${party.name} ${party.group}'.toLowerCase().contains(term)) {
          results.add(
            _HomeSearchResult(
              title: party.name,
              subtitle: '${party.group} · ${formatRupees(party.amount)}',
              icon: Icons.menu_book_outlined,
              destination: 3,
            ),
          );
        }
      }
    }

    if (category == 'All' || category == 'Vouchers') {
      for (final voucher in widget.store.vouchers) {
        if ('${voucher.party} ${voucher.number} ${voucher.type}'
            .toLowerCase()
            .contains(term)) {
          results.add(
            _HomeSearchResult(
              title: voucher.party,
              subtitle: '${voucher.type} · ${voucher.number}',
              icon: Icons.receipt_long_outlined,
              destination: 1,
            ),
          );
        }
      }
    }

    if (category == 'All' || category == 'Items') {
      for (final item in widget.store.items) {
        if ('${item.name} ${item.code} ${item.category}'.toLowerCase().contains(
          term,
        )) {
          results.add(
            _HomeSearchResult(
              title: item.name,
              subtitle: '${item.code} · ${item.category}',
              icon: Icons.inventory_2_outlined,
              destination: 4,
            ),
          );
        }
      }
    }

    return results;
  }
}

class _HomeSearchResult {
  const _HomeSearchResult({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.destination,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final int destination;
}
