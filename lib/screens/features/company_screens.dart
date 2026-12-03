import 'package:flutter/material.dart';

import '../../widgets/demo_store_builder.dart';

import '../../widgets/app_fields.dart';
import '../../widgets/app_card.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/demo_message.dart';
import '../../data/demo_store.dart';
import '../../widgets/screen_components.dart';
import 'feature_components.dart';

class CompanySettingsScreen extends StatelessWidget {
  const CompanySettingsScreen({required this.store, super.key});
  final DemoStore store;

  @override
  Widget build(BuildContext context) => DemoStoreBuilder(
    store: store,
    builder: (context) => FeaturePage(
      title: 'Company settings',
      children: [
        SummaryCard(
          title: store.company,
          value: 'GSTIN 09ABCDE1234F1Z5',
          footnote: 'Financial year 2026–27 · Books maintained in demo mode',
          icon: Icons.business_outlined,
        ),
        const SizedBox(height: 12),
        AppCard(
          child: Column(
            children: [
              InfoRow(
                label: 'Data connector',
                value: 'Demo connector · Last sync ${store.lastSync}',
              ),
              const Divider(height: 1, indent: 16, endIndent: 16),
              const InfoRow(
                label: 'Accounting software',
                value: 'TallyPrime · Sample company',
              ),
              const Divider(height: 1, indent: 16, endIndent: 16),
              const InfoRow(label: 'Currency', value: 'INR · Indian Rupee'),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: () {
              store.syncNow();
              showDemoMessage(context, 'Demo company data refreshed.');
            },
            icon: const Icon(Icons.sync),
            label: const Text('Sync demo company'),
          ),
        ),
        const SizedBox(height: 9),
        OutlinedButton.icon(
          onPressed: () => _addCompany(context, store),
          icon: const Icon(Icons.add_business_outlined),
          label: const Text('Add another demo company'),
        ),
        const SizedBox(height: 12),
        const DemoNotice(
          message:
              'Demo mode: actions update only the sample data on this device.',
        ),
      ],
    ),
  );

  Future<void> _addCompany(BuildContext context, DemoStore store) async {
    final controller = TextEditingController();
    final value = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Add demo company'),
        content: AppTextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(labelText: 'Company name'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, controller.text),
            child: const Text('Add'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (value != null && value.trim().isNotEmpty) {
      store.addCompany(value);
      if (context.mounted) showDemoMessage(context, 'Demo company added.');
    }
  }
}

class SalesTrackingScreen extends StatefulWidget {
  const SalesTrackingScreen({required this.store, super.key});
  final DemoStore store;

  @override
  State<SalesTrackingScreen> createState() => _SalesTrackingScreenState();
}

class _SalesTrackingScreenState extends State<SalesTrackingScreen> {
  final visits = <String>[
    'Metro Lights · Yesterday, 2:40 PM',
    'Shree Ganesh Stores · 24 Jun, 11:15 AM',
  ];

  @override
  Widget build(BuildContext context) => FeaturePage(
    title: 'Sales tracking',
    children: [
      Container(
        height: 190,
        decoration: BoxDecoration(
          color: LedgerColors.positiveSurfaceAlt,
          borderRadius: BorderRadius.circular(18),
        ),
        child: const Stack(
          children: [
            Positioned(
              left: 22,
              top: 26,
              child: Icon(Icons.location_on, size: 30, color: brandGreen),
            ),
            Positioned(
              right: 34,
              bottom: 36,
              child: Icon(
                Icons.location_on,
                size: 30,
                color: LedgerColors.warning,
              ),
            ),
            Positioned(
              left: 86,
              top: 70,
              child: Icon(Icons.route, size: 54, color: LedgerColors.mutedGreenAlt),
            ),
            Positioned(
              left: 18,
              bottom: 14,
              child: Text(
                'Noida route · demo map',
                style: TextStyle(color: muted, fontSize: 11),
              ),
            ),
          ],
        ),
      ),
      const SizedBox(height: 12),
      SizedBox(
        width: double.infinity,
        child: FilledButton.icon(
          onPressed: _addVisit,
          icon: const Icon(Icons.add_location_alt_outlined),
          label: const Text('Record customer visit'),
        ),
      ),
      const SizedBox(height: 16),
      const SectionHeading('Visit history'),
      for (final visit in visits)
        AppCard(
          margin: const EdgeInsets.only(top: 8),
          child: ListTile(
            leading: const Icon(Icons.location_on_outlined, color: brandGreen),
            title: Text(visit.split(' · ').first),
            subtitle: Text(visit.split(' · ').last),
            trailing: const Icon(Icons.chevron_right),
          ),
        ),
      const SizedBox(height: 12),
      const DemoNotice(
        message:
            'Demo mode: actions update only the sample data on this device.',
      ),
    ],
  );

  Future<void> _addVisit() async {
    final controller = TextEditingController();
    final customer = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Record a customer visit'),
        content: AppTextField(
          controller: controller,
          decoration: const InputDecoration(labelText: 'Customer name'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, controller.text),
            child: const Text('Check in'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (customer != null && customer.trim().isNotEmpty) {
      setState(
        () => visits.insert(
          0,
          '${customer.trim()} · Just now · Noida (demo location)',
        ),
      );
    }
  }
}

class SubscriptionScreen extends StatelessWidget {
  const SubscriptionScreen({super.key});

  @override
  Widget build(BuildContext context) => FeaturePage(
    title: 'Plan & trial',
    children: [
      const SummaryCard(
        title: 'Demo trial',
        value: '7 days remaining',
        footnote: 'Sample plan · No payment is collected',
        icon: Icons.workspace_premium_outlined,
      ),
      const SizedBox(height: 12),
      const PlanCard(
        name: 'Growth',
        detail: 'Read-only access · reports, ledgers and reminders',
      ),
      const PlanCard(
        name: 'Pro',
        detail: 'Create and edit vouchers · GST sales bills',
      ),
      const PlanCard(
        name: 'Pro Plus',
        detail: 'E-way bill and e-invoice workflows',
      ),
      const SizedBox(height: 12),
      const DemoNotice(
        message:
            'Demo mode: actions update only the sample data on this device.',
      ),
    ],
  );
}

class SupportScreen extends StatelessWidget {
  const SupportScreen({super.key});

  @override
  Widget build(BuildContext context) => FeaturePage(
    title: 'Help & support',
    children: [
      const SummaryCard(
        title: 'How can we help?',
        value: 'Business support',
        footnote: 'Contact actions are disabled in this offline demo',
        icon: Icons.support_agent_outlined,
      ),
      const SizedBox(height: 12),
      AppCard(
        child: Column(
          children: [
            ListTile(
              leading: const Icon(Icons.phone_outlined, color: brandGreen),
              title: const Text('Call support'),
              subtitle: const Text('+91 83838 38383'),
              onTap: () =>
                  showDemoMessage(context, 'Calling is disabled in demo mode.'),
            ),
            const Divider(height: 1, indent: 16, endIndent: 16),
            ListTile(
              leading: const Icon(Icons.email_outlined, color: brandGreen),
              title: const Text('Email support'),
              subtitle: const Text('support@livekeeping.com'),
              onTap: () =>
                  showDemoMessage(context, 'Email is disabled in demo mode.'),
            ),
            const Divider(height: 1, indent: 16, endIndent: 16),
            const ListTile(
              leading: Icon(Icons.help_outline, color: brandGreen),
              title: Text('Frequently asked questions'),
              trailing: Icon(Icons.chevron_right),
            ),
          ],
        ),
      ),
      const SizedBox(height: 12),
      const DemoNotice(
        message:
            'Demo mode: actions update only the sample data on this device.',
      ),
    ],
  );
}
