import 'package:flutter/material.dart';

import '../../core/utils/demo_message.dart';
import '../../data/demo_store.dart';
import '../features/advanced_features.dart';
import '../notifications/notifications_screen.dart';
import '../companies/company_selection_screen.dart';
import '../vouchers/voucher_form.dart';

class MoreScreen extends StatefulWidget {
  const MoreScreen({
    required this.store,
    required this.onNavigate,
    required this.onLogout,
    super.key,
  });

  final DemoStore store;
  final ValueChanged<int> onNavigate;
  final Future<void> Function() onLogout;

  @override
  State<MoreScreen> createState() => _MoreScreenState();
}

class _MoreScreenState extends State<MoreScreen> {
  bool classicTheme = false;
  bool fingerprintLock = false;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(10, 4, 10, 0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            IconButton(
              tooltip: 'Close sidebar',
              onPressed: Navigator.of(context).pop,
              icon: const Icon(Icons.arrow_back),
            ),
            IconButton(
              tooltip: 'Home',
              onPressed: () => widget.onNavigate(0),
              icon: const Icon(Icons.home_rounded),
            ),
          ],
        ),
      ),
      Expanded(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(10, 4, 10, 18),
          children: [
            _buildProfileCard(context),
            const SizedBox(height: 12),
            _buildPlanCard(context),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _MetricCard(
                    icon: Icons.person_add_alt_1_outlined,
                    title: 'Purchase User',
                    value: '${widget.store.users.length} Users',
                    onTap: () => _openFeature('Users & access'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _MetricCard(
                    icon: Icons.chat_bubble_outline,
                    title: 'Buy Credits',
                    value: 'View balance',
                    onTap: () => _openFeature('SMS Credits'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _MenuSection(
              title: 'Explore',
              children: [
                _MenuRow(
                  icon: Icons.description_outlined,
                  title: 'My Created Vouchers',
                  onTap: () => widget.onNavigate(1),
                ),
                _MenuRow(
                  icon: Icons.add,
                  title: 'Create New Voucher',
                  onTap: () => showVoucherForm(context, widget.store),
                ),
                _MenuRow(
                  icon: Icons.local_shipping_outlined,
                  title: 'E-Way Bills',
                  onTap: () => _openFeature('E-Way Bill'),
                ),
                _MenuRow(
                  icon: Icons.receipt_long_outlined,
                  title: 'E-Invoices',
                  onTap: () => _openFeature('E-Invoice'),
                ),
                _MenuRow(
                  icon: Icons.card_giftcard_outlined,
                  title: 'Share Greetings',
                  onTap: () => _openFeature('Share Greetings'),
                ),
                _MenuRow(
                  icon: Icons.search,
                  title: 'Check GST Filings',
                  trailing: Icon(
                    Icons.workspace_premium_outlined,
                    color: Theme.of(context).colorScheme.tertiary,
                    size: 20,
                  ),
                  showDivider: false,
                  onTap: () => _openFeature('GST Search'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _MenuSection(
              title: 'My Account',
              children: [
                _MenuRow(
                  icon: Icons.apartment_outlined,
                  title: 'Companies',
                  onTap: _openCompanySelection,
                ),
                _MenuRow(
                  icon: Icons.search,
                  title: 'GST Search',
                  trailing: Icon(
                    Icons.workspace_premium_outlined,
                    color: Theme.of(context).colorScheme.tertiary,
                    size: 20,
                  ),
                  onTap: () => _openFeature('GST Search'),
                ),
                _MenuRow(
                  icon: Icons.people_outline,
                  title: 'Users',
                  onTap: () => _openFeature('Users & access'),
                ),
                _MenuRow(
                  icon: Icons.settings_outlined,
                  title: 'Configuration',
                  onTap: () => _openFeature('Company settings'),
                ),
                _MenuRow(
                  icon: Icons.bar_chart_outlined,
                  title: 'Monthly Business Reports',
                  onTap: () => widget.onNavigate(5),
                ),
                _MenuRow(
                  icon: Icons.notifications_active_outlined,
                  title: 'Manage Reminders',
                  onTap: () => _openFeature('Reminders'),
                ),
                _MenuRow(
                  icon: Icons.notifications_none_rounded,
                  title: 'Notifications',
                  onTap: () => openNotificationsScreen(context, widget.store),
                ),
                _MenuRow(
                  icon: Icons.sms_outlined,
                  title: 'SMS Credits',
                  trailing: Text(
                    'View',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                      fontSize: 11,
                    ),
                  ),
                  showDivider: false,
                  onTap: () => _openFeature('SMS Credits'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _MenuSection(
              title: 'Support',
              children: [
                _MenuRow(
                  icon: Icons.phone_outlined,
                  title: 'For Support, Contact Us',
                  trailing: Icon(
                    Icons.chevron_right,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                  onTap: () => showDemoMessage(
                    context,
                    'Contact your LiveLedger administrator for support.',
                  ),
                ),
                _MenuRow(
                  icon: Icons.headset_mic_outlined,
                  title: 'Request for Support',
                  onTap: () => _openFeature('Support Request'),
                ),
                _MenuRow(
                  icon: Icons.thumb_up_alt_outlined,
                  title: 'Write a Feedback',
                  onTap: () => _openFeature('Feedback'),
                ),
                _MenuRow(
                  icon: Icons.download_outlined,
                  title: 'Download Invoice',
                  showDivider: false,
                  onTap: () => _openFeature('Download Invoice'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _MenuSection(
              title: 'More',
              children: [
                _MenuSwitchRow(
                  icon: Icons.phone_android_outlined,
                  title: 'Classic Theme',
                  value: classicTheme,
                  onChanged: (value) => setState(() => classicTheme = value),
                ),
                _MenuSwitchRow(
                  icon: Icons.fingerprint,
                  title: 'Fingerprint Lock',
                  value: fingerprintLock,
                  onChanged: (value) => setState(() => fingerprintLock = value),
                ),
                _MenuRow(
                  icon: Icons.verified_user_outlined,
                  title: 'Privacy Policy',
                  onTap: () => _openFeature('Privacy Policy'),
                ),
                _MenuRow(
                  icon: Icons.article_outlined,
                  title: 'Terms of Use',
                  onTap: () => _openFeature('Terms of Use'),
                ),
                _MenuRow(
                  icon: Icons.share_outlined,
                  title: 'Share App',
                  onTap: () => showDemoMessage(
                    context,
                    'App sharing is not connected in this demo.',
                  ),
                ),
                _MenuRow(
                  icon: Icons.info_outline,
                  title: 'About Us',
                  onTap: () => _openFeature('About LiveLedger'),
                ),
                _MenuRow(
                  icon: Icons.logout,
                  title: 'Logout',
                  color: Theme.of(context).colorScheme.error,
                  showDivider: false,
                  onTap: _confirmLogout,
                ),
              ],
            ),
            const SizedBox(height: 16),
            Center(
              child: Text(
                'LIVE LEDGER  ·  BUSINESS WORKSPACE',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  letterSpacing: .3,
                ),
              ),
            ),
          ],
        ),
      ),
    ],
  );

  Widget _buildProfileCard(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final name = widget.store.users.isEmpty
        ? 'Business owner'
        : widget.store.users.first.name;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border.all(color: colors.outlineVariant),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 21,
                backgroundColor: colors.primaryContainer,
                child: Text(
                  name.characters.first.toUpperCase(),
                  style: TextStyle(
                    color: colors.onPrimaryContainer,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: InkWell(
                  onTap: () => _openFeature('Edit profile'),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Edit profile  ›',
                        style: TextStyle(
                          color: colors.onSurfaceVariant,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 5),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    'Current Plan',
                    style: TextStyle(
                      color: colors.onSurfaceVariant,
                      fontSize: 9,
                    ),
                  ),
                  Text(
                    'DEMO',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                  ),
                  Text('Valid while active', style: TextStyle(fontSize: 9)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          InkWell(
            onTap: () => _openFeature('Plan & trial'),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundColor: colors.primaryContainer,
                  child: Icon(
                    Icons.trending_up,
                    size: 19,
                    color: colors.primary,
                  ),
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Extend Validity',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        'Explore available plans',
                        style: TextStyle(
                          color: colors.onSurfaceVariant,
                          fontSize: 9,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: colors.secondaryContainer,
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: Text(
                    'See offers',
                    style: TextStyle(
                      color: colors.onSecondaryContainer,
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                Icon(Icons.chevron_right, color: colors.onSurface, size: 20),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlanCard(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Material(
      color: colors.surface,
      borderRadius: BorderRadius.circular(17),
      child: InkWell(
        onTap: () => _openFeature('Plan & trial'),
        borderRadius: BorderRadius.circular(17),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 17),
          child: Row(
            children: [
              Icon(Icons.workspace_premium_outlined, color: colors.tertiary),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  'Upgrade to Create Unlimited Vouchers',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
                ),
              ),
              Icon(Icons.chevron_right, color: colors.onSurface),
            ],
          ),
        ),
      ),
    );
  }

  void _openCompanySelection() => Navigator.of(context).push<void>(
    MaterialPageRoute<void>(
      builder: (_) => CompanySelectionScreen(store: widget.store),
    ),
  );

  Future<void> _confirmLogout() async {
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Log out?'),
        content: const Text(
          'You will need to verify your authenticator code again.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Log out'),
          ),
        ],
      ),
    );
    if (shouldLogout == true && mounted) {
      Navigator.of(context).pop();
      await widget.onLogout();
    }
  }

  void _openFeature(String title) => Navigator.push<void>(
    context,
    MaterialPageRoute<void>(
      builder: (_) => AdvancedFeatureScreen(title: title, store: widget.store),
    ),
  );
}

class _MenuSection extends StatelessWidget {
  const _MenuSection({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(17),
      ),
      padding: const EdgeInsets.fromLTRB(11, 12, 11, 5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 1),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleSmall
                      ?.copyWith(fontSize: 14, fontWeight: FontWeight.w500),
                ),
                const SizedBox(height: 3),
                Container(
                  width: 37,
                  height: 3,
                  decoration: BoxDecoration(
                    color: colors.primary,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 3),
          for (final child in children) child,
        ],
      ),
    );
  }
}

class _MenuRow extends StatelessWidget {
  const _MenuRow({
    required this.icon,
    required this.title,
    required this.onTap,
    this.trailing,
    this.color,
    this.showDivider = true,
  });

  final IconData icon;
  final String title;
  final VoidCallback onTap;
  final Widget? trailing;
  final Color? color;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final foreground = color ?? colors.onSurface;
    return InkWell(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minHeight: 47),
        padding: const EdgeInsets.symmetric(horizontal: 8),
        decoration: BoxDecoration(
          border: showDivider
              ? Border(
                  bottom: BorderSide(
                    color:
                        Theme.of(context).dividerTheme.color ??
                        colors.outlineVariant,
                  ),
                )
              : null,
        ),
        child: Row(
          children: [
            Icon(icon, size: 19, color: color ?? colors.onSurfaceVariant),
            const SizedBox(width: 13),
            Expanded(
              child: Text(
                title,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: foreground,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            trailing ??
                Icon(
                  Icons.chevron_right,
                  size: 20,
                  color: colors.onSurfaceVariant,
                ),
          ],
        ),
      ),
    );
  }
}

class _MenuSwitchRow extends StatelessWidget {
  const _MenuSwitchRow({
    required this.icon,
    required this.title,
    required this.value,
    required this.onChanged,
  });

  final IconData icon;
  final String title;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      constraints: const BoxConstraints(minHeight: 47),
      padding: const EdgeInsets.only(left: 8, right: 3),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color:
                Theme.of(context).dividerTheme.color ?? colors.outlineVariant,
          ),
        ),
      ),
      child: Row(
        children: [
          Icon(icon, size: 19, color: colors.onSurfaceVariant),
          const SizedBox(width: 13),
          Expanded(
            child: Text(
              title,
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(fontSize: 12, fontWeight: FontWeight.w500),
            ),
          ),
          Switch.adaptive(
            value: value,
            onChanged: onChanged,
            activeTrackColor: colors.primary,
          ),
        ],
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.icon,
    required this.title,
    required this.value,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Material(
      color: colors.surface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 10),
          child: Row(
            children: [
              CircleAvatar(
                radius: 19,
                backgroundColor: colors.secondaryContainer,
                child: Icon(icon, size: 18, color: colors.onSecondaryContainer),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall
                          ?.copyWith(fontSize: 10),
                    ),
                    Text(
                      value,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: colors.primary,
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
