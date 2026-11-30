import 'package:flutter/material.dart';

import '../../widgets/app_card.dart';

import '../../core/theme/app_theme.dart';
import '../../data/demo_store.dart';
import '../../widgets/screen_components.dart';
import '../features/advanced_features.dart';
import '../notifications/notifications_screen.dart';

class MoreScreen extends StatelessWidget {
  const MoreScreen({required this.store, required this.onNavigate, super.key});
  final DemoStore store;
  final ValueChanged<int> onNavigate;

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(18),
    children: [
      const Text(
        'Explore Livekeeping',
        style: TextStyle(fontSize: 23, fontWeight: FontWeight.w700),
      ),
      const SizedBox(height: 4),
      const Text(
        'Tools for your day-to-day business',
        style: TextStyle(color: muted),
      ),
      const SizedBox(height: 15),
      Wrap(
        spacing: 11,
        runSpacing: 11,
        children: [
          _FeatureCard(
            title: 'GST Invoices',
            subtitle: 'Create and share bills',
            icon: Icons.request_quote_outlined,
            onTap: () => _feature(context, 'GST invoices'),
          ),
          _FeatureCard(
            title: 'E-Way Bill',
            subtitle: 'Manage transport details',
            icon: Icons.local_shipping_outlined,
            onTap: () => _feature(context, 'E-Way Bill'),
          ),
          _FeatureCard(
            title: 'E-Invoice',
            subtitle: 'IRN and QR workflows',
            icon: Icons.qr_code_2,
            onTap: () => _feature(context, 'E-Invoice'),
          ),
          _FeatureCard(
            title: 'Data Backup',
            subtitle: 'Review backup history',
            icon: Icons.backup_outlined,
            onTap: () => _feature(context, 'Data Backup'),
          ),
          _FeatureCard(
            title: 'Reminders',
            subtitle: 'Follow up on dues',
            icon: Icons.notifications_active_outlined,
            onTap: () => _feature(context, 'Reminders'),
          ),
          _FeatureCard(
            title: 'Attendance',
            subtitle: 'Punch in and out',
            icon: Icons.fingerprint,
            onTap: () => _feature(context, 'Attendance'),
          ),
          _FeatureCard(
            title: 'Users & access',
            subtitle: 'Manage team access',
            icon: Icons.manage_accounts_outlined,
            onTap: () => _feature(context, 'Users & access'),
          ),
          _FeatureCard(
            title: 'Company settings',
            subtitle: 'Profile and preferences',
            icon: Icons.settings_outlined,
            onTap: () => _feature(context, 'Company settings'),
          ),
          _FeatureCard(
            title: 'Inventory',
            subtitle: 'Items, batches and godowns',
            icon: Icons.inventory_2_outlined,
            onTap: () => _feature(context, 'Inventory'),
          ),
          _FeatureCard(
            title: 'Physical stock',
            subtitle: 'Count and adjust stock',
            icon: Icons.fact_check_outlined,
            onTap: () => _feature(context, 'Physical Stock'),
          ),
          _FeatureCard(
            title: 'Stock journal',
            subtitle: 'Move stock between godowns',
            icon: Icons.swap_horiz_rounded,
            onTap: () => _feature(context, 'Stock Journal'),
          ),
          _FeatureCard(
            title: 'Checker / maker',
            subtitle: 'Review pending entries',
            icon: Icons.fact_check_outlined,
            onTap: () => _feature(context, 'Checker Maker'),
          ),
          _FeatureCard(
            title: 'Notifications',
            subtitle: 'Payments, sync and reminders',
            icon: Icons.notifications_none_rounded,
            onTap: () => openNotificationsScreen(context, store),
          ),
          _FeatureCard(
            title: 'Sales tracking',
            subtitle: 'Visits and field activity',
            icon: Icons.map_outlined,
            onTap: () => _feature(context, 'Sales Tracking'),
          ),
          _FeatureCard(
            title: 'Plan & trial',
            subtitle: 'Demo subscription details',
            icon: Icons.workspace_premium_outlined,
            onTap: () => _feature(context, 'Subscription'),
          ),
          _FeatureCard(
            title: 'Help & support',
            subtitle: 'Support options and FAQs',
            icon: Icons.support_agent_outlined,
            onTap: () => _feature(context, 'Support'),
          ),
        ],
      ),
      const SizedBox(height: 18),
      const DemoNotice(),
      const SizedBox(height: 12),
      ListTile(
        leading: const Icon(Icons.bar_chart_outlined),
        title: const Text('Accounting reports'),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => onNavigate(1),
      ),
      ListTile(
        leading: const Icon(Icons.people_outline),
        title: const Text('Parties and outstanding'),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => onNavigate(2),
      ),
    ],
  );

  void _feature(BuildContext context, String title) => Navigator.push(
    context,
    MaterialPageRoute<void>(
      builder: (_) => AdvancedFeatureScreen(title: title, store: store),
    ),
  );
}

class _FeatureCard extends StatelessWidget {
  const _FeatureCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });
  final String title, subtitle;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: (MediaQuery.sizeOf(context).width - 47) / 2,
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: AppCard(
        child: Padding(
          padding: const EdgeInsets.all(13),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppIconBadge(icon: icon, iconColor: brandGreen),
              const SizedBox(height: 12),
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: muted, fontSize: 10),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
