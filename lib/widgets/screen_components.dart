import 'package:flutter/material.dart';

import '../core/theme/app_theme.dart';

class SectionTitle extends StatelessWidget {
  const SectionTitle({
    required this.title,
    this.action,
    this.onAction,
    super.key,
  });
  final String title;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Text(
          title,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
      ),
      if (action != null)
        TextButton(
          onPressed: onAction,
          style: TextButton.styleFrom(visualDensity: VisualDensity.compact),
          child: Text(action!),
        ),
    ],
  );
}

class QuickAction extends StatelessWidget {
  const QuickAction({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
    super.key,
  });
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(14),
    child: Container(
      width: (MediaQuery.sizeOf(context).width - 57) / 2,
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
      decoration: BoxDecoration(
        color: LedgerColors.surface,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          AppIconBadge(
            icon: icon,
            radius: 16,
            backgroundColor: color.withValues(alpha: .12),
            iconColor: color,
            iconSize: 17,
          ),
          const SizedBox(width: 9),
          Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12),
          ),
        ],
      ),
    ),
  );
}

class AppIconBadge extends StatelessWidget {
  const AppIconBadge({
    super.key,
    required this.icon,
    required this.iconColor,
    this.backgroundColor = LedgerColors.positiveSurface,
    this.radius = 20,
    this.iconSize = 24,
  });

  final IconData icon;
  final Color iconColor;
  final Color backgroundColor;
  final double radius;
  final double iconSize;

  @override
  Widget build(BuildContext context) => CircleAvatar(
    radius: radius,
    backgroundColor: backgroundColor,
    child: Icon(icon, color: iconColor, size: iconSize),
  );
}

class DemoNotice extends StatelessWidget {
  const DemoNotice({
    super.key,
    this.message = 'Offline demo data. This app is not connected to Livekeeping services or Tally.',
    this.icon = Icons.info_outline,
  });

  final String message;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: LedgerColors.positiveSurfacePale,
      borderRadius: BorderRadius.circular(14),
    ),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: brandGreen, size: 18),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            message,
            style: TextStyle(
              fontSize: 11,
              color: LedgerColors.mutedGreen,
              height: 1.4,
            ),
          ),
        ),
      ],
    ),
  );
}

class BalanceCell extends StatelessWidget {
  const BalanceCell({
    super.key,
    required this.title,
    required this.value,
    required this.icon,
    required this.tint,
  });
  final String title, value;
  final IconData icon;
  final Color tint;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 6),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 16, color: tint),
            const SizedBox(width: 5),
            Text(title, style: const TextStyle(color: muted, fontSize: 11)),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          value,
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 17),
        ),
      ],
    ),
  );
}
