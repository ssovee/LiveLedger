import 'package:flutter/material.dart';

import '../../widgets/app_card.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/demo_message.dart';
import '../../data/demo_store.dart';
import '../../widgets/screen_components.dart';
import '../vouchers/voucher_form.dart';
import '../vouchers/vouchers_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({
    required this.store,
    required this.onNavigate,
    super.key,
  });
  final DemoStore store;
  final ValueChanged<int> onNavigate;

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.fromLTRB(18, 4, 18, 26),
    children: [
      Row(
        children: [
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Good morning, Aarav',
                  style: TextStyle(fontSize: 21, fontWeight: FontWeight.w700),
                ),
                SizedBox(height: 3),
                Text(
                  'Here’s your business at a glance',
                  style: TextStyle(color: muted, fontSize: 13),
                ),
              ],
            ),
          ),
          IconButton.filledTonal(
            tooltip: 'Choose date range',
            onPressed: () =>
                showDemoMessage(context, 'Showing this month · June 2026'),
            icon: const Icon(Icons.calendar_month_outlined),
          ),
        ],
      ),
      const SizedBox(height: 17),
      Row(
        children: [
          Expanded(
            child: MetricCard(
              title: 'Sales',
              value: '₹ 8,42,600',
              delta: '+12.8%',
              icon: Icons.trending_up,
              tint: const Color(0xFFEAF6E5),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: MetricCard(
              title: 'Purchases',
              value: '₹ 5,18,240',
              delta: '+4.2%',
              icon: Icons.shopping_bag_outlined,
              tint: const Color(0xFFFFF3E4),
            ),
          ),
        ],
      ),
      const SizedBox(height: 12),
      Row(
        children: [
          Expanded(
            child: MetricCard(
              title: 'Receivables',
              value: formatRupees(store.receivableTotal),
              delta: 'To collect',
              icon: Icons.call_received,
              tint: const Color(0xFFEAF2FF),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: MetricCard(
              title: 'Payables',
              value: formatRupees(store.payableTotal),
              delta: 'To pay',
              icon: Icons.call_made,
              tint: const Color(0xFFF3ECFF),
            ),
          ),
        ],
      ),
      const SizedBox(height: 18),
      SectionTitle(
        title: 'Sales overview',
        action: 'This month',
        onAction: () => showDemoMessage(context, 'Date filters are demo-only.'),
      ),
      const SizedBox(height: 10),
      AppCard(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Text(
                    '₹ 8,42,600',
                    style: TextStyle(fontSize: 23, fontWeight: FontWeight.w700),
                  ),
                  Spacer(),
                  Icon(Icons.circle, size: 8, color: brandGreen),
                  SizedBox(width: 5),
                  Text('Sales', style: TextStyle(color: muted, fontSize: 12)),
                ],
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 132,
                child: CustomPaint(
                  painter: TrendPainter(),
                  child: const SizedBox.expand(),
                ),
              ),
              const Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('01 Jun', style: TextStyle(color: muted, fontSize: 10)),
                  Text('08 Jun', style: TextStyle(color: muted, fontSize: 10)),
                  Text('15 Jun', style: TextStyle(color: muted, fontSize: 10)),
                  Text('22 Jun', style: TextStyle(color: muted, fontSize: 10)),
                  Text('30 Jun', style: TextStyle(color: muted, fontSize: 10)),
                ],
              ),
            ],
          ),
        ),
      ),
      const SizedBox(height: 20),
      const SectionTitle(title: 'Quick actions'),
      const SizedBox(height: 10),
      Wrap(
        spacing: 10,
        runSpacing: 10,
        children: [
          QuickAction(
            icon: Icons.add_shopping_cart,
            label: 'Sales',
            color: brandGreen,
            onTap: () => showVoucherForm(context, store, type: 'Sales'),
          ),
          QuickAction(
            icon: Icons.payments_outlined,
            label: 'Receipt',
            color: const Color(0xFF3687D9),
            onTap: () => showVoucherForm(context, store, type: 'Receipt'),
          ),
          QuickAction(
            icon: Icons.price_check_outlined,
            label: 'Payment',
            color: const Color(0xFFE29B2D),
            onTap: () => showVoucherForm(context, store, type: 'Payment'),
          ),
          QuickAction(
            icon: Icons.bar_chart_rounded,
            label: 'Reports',
            color: const Color(0xFF855BD1),
            onTap: () => onNavigate(1),
          ),
        ],
      ),
      const SizedBox(height: 20),
      SectionTitle(
        title: 'Outstanding',
        action: 'View all',
        onAction: () => onNavigate(2),
      ),
      const SizedBox(height: 9),
      AppCard(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Expanded(
                child: BalanceCell(
                  title: 'To receive',
                  value: formatRupees(store.receivableTotal),
                  icon: Icons.south_west_rounded,
                  tint: brandGreen,
                ),
              ),
              Container(width: 1, height: 50, color: const Color(0xFFE9ECE9)),
              Expanded(
                child: BalanceCell(
                  title: 'To pay',
                  value: formatRupees(store.payableTotal),
                  icon: Icons.north_east_rounded,
                  tint: const Color(0xFFE28B32),
                ),
              ),
            ],
          ),
        ),
      ),
      const SizedBox(height: 20),
      SectionTitle(
        title: 'Recent vouchers',
        action: 'See all',
        onAction: () => onNavigate(3),
      ),
      const SizedBox(height: 8),
      VoucherList(store: store, limit: 3),
      const SizedBox(height: 12),
      const DemoNotice(),
    ],
  );
}

class MetricCard extends StatelessWidget {
  const MetricCard({
    required this.title,
    required this.value,
    required this.delta,
    required this.icon,
    required this.tint,
    super.key,
  });
  final String title, value, delta;
  final IconData icon;
  final Color tint;

  @override
  Widget build(BuildContext context) => AppCard(
    child: Padding(
      padding: const EdgeInsets.all(13),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              AppIconBadge(
                icon: icon,
                radius: 15,
                backgroundColor: tint,
                iconColor: brandGreen,
                iconSize: 16,
              ),
              const Spacer(),
              const Icon(Icons.more_horiz, color: muted, size: 18),
            ],
          ),
          const SizedBox(height: 10),
          Text(title, style: const TextStyle(fontSize: 12, color: muted)),
          const SizedBox(height: 3),
          FittedBox(
            alignment: Alignment.centerLeft,
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 17),
            ),
          ),
          const SizedBox(height: 3),
          Text(
            delta,
            style: TextStyle(
              fontSize: 10,
              color: delta.startsWith('+') ? brandGreen : muted,
            ),
          ),
        ],
      ),
    ),
  );
}

class TrendPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final grid = Paint()
      ..color = const Color(0xFFEFF2EF)
      ..strokeWidth = 1;
    for (var row = 0; row < 4; row++) {
      final y = size.height * row / 3;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
    }
    const points = [
      0.72,
      0.63,
      0.68,
      0.45,
      0.52,
      0.39,
      0.48,
      0.31,
      0.37,
      0.20,
      0.29,
      0.17,
    ];
    final path = Path();
    for (var i = 0; i < points.length; i++) {
      final point = Offset(
        size.width * i / (points.length - 1),
        size.height * points[i],
      );
      if (i == 0) {
        path.moveTo(point.dx, point.dy);
      } else {
        path.lineTo(point.dx, point.dy);
      }
    }
    final area = Path.from(path)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(
      area,
      Paint()
        ..shader = LinearGradient(
          colors: [
            brandGreen.withValues(alpha: .20),
            brandGreen.withValues(alpha: .01),
          ],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(Offset.zero & size),
    );
    canvas.drawPath(
      path,
      Paint()
        ..color = brandGreen
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
