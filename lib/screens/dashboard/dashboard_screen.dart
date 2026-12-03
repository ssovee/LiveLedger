import 'dart:async';

import 'package:flutter/material.dart';

import '../../widgets/app_card.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/demo_message.dart';
import '../../data/api/tally_data_service.dart';
import '../../data/demo_store.dart';
import '../../widgets/screen_components.dart';
import '../vouchers/voucher_form.dart';
import '../vouchers/vouchers_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({
    required this.store,
    required this.onNavigate,
    this.tallyDataService,
    super.key,
  });
  final DemoStore store;
  final ValueChanged<int> onNavigate;
  final TallyDataService? tallyDataService;

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  static const _tallyTable = 'mst_ledger';
  static const _tallyPageSize = 5;
  static const _tallyCompanyId = '454d7fb1-bd2f-45de-a6e8-9868ca066ee2';

  List<TallyDataRecord> _tallyRecords = [];
  int _tallyTotal = 0;
  int _tallyPage = 0;
  String? _tallyError;
  String? _tallyResponseJson;
  bool _isLoadingTally = false;
  bool _isLoadingMoreTally = false;

  @override
  void initState() {
    super.initState();
    if (widget.tallyDataService != null) {
      unawaited(_loadTallyData(reset: true));
    }
  }

  Future<void> _loadTallyData({required bool reset}) async {
    final service = widget.tallyDataService;
    if (service == null || _isLoadingTally || _isLoadingMoreTally) return;

    final page = reset ? 1 : _tallyPage + 1;
    setState(() {
      _tallyError = null;
      if (reset) {
        _isLoadingTally = true;
        _tallyRecords = [];
        _tallyTotal = 0;
        _tallyPage = 0;
        _tallyResponseJson = null;
      } else {
        _isLoadingMoreTally = true;
      }
    });

    try {
      final result = await service.readTable(
        dataType: _tallyTable,
        page: page,
        limit: _tallyPageSize,
        companyId: _tallyCompanyId,
      );
      if (!mounted) return;
      setState(() {
        _tallyRecords = reset
            ? result.items
            : [..._tallyRecords, ...result.items];
        _tallyTotal = result.total;
        _tallyPage = result.page;
        _tallyResponseJson = result.responseJson;
      });
    } on TallyDataException catch (error) {
      if (!mounted) return;
      setState(() => _tallyError = error.message);
    } finally {
      if (mounted) {
        setState(() {
          _isLoadingTally = false;
          _isLoadingMoreTally = false;
        });
      }
    }
  }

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
              value: formatRupees(widget.store.receivableTotal),
              delta: 'To collect',
              icon: Icons.call_received,
              tint: const Color(0xFFEAF2FF),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: MetricCard(
              title: 'Payables',
              value: formatRupees(widget.store.payableTotal),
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
            onTap: () => showVoucherForm(context, widget.store, type: 'Sales'),
          ),
          QuickAction(
            icon: Icons.payments_outlined,
            label: 'Receipt',
            color: const Color(0xFF3687D9),
            onTap: () =>
                showVoucherForm(context, widget.store, type: 'Receipt'),
          ),
          QuickAction(
            icon: Icons.price_check_outlined,
            label: 'Payment',
            color: const Color(0xFFE29B2D),
            onTap: () =>
                showVoucherForm(context, widget.store, type: 'Payment'),
          ),
          QuickAction(
            icon: Icons.bar_chart_rounded,
            label: 'Reports',
            color: const Color(0xFF855BD1),
            onTap: () => widget.onNavigate(1),
          ),
        ],
      ),
      const SizedBox(height: 20),
      SectionTitle(
        title: 'Outstanding',
        action: 'View all',
        onAction: () => widget.onNavigate(2),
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
                  value: formatRupees(widget.store.receivableTotal),
                  icon: Icons.south_west_rounded,
                  tint: brandGreen,
                ),
              ),
              Container(width: 1, height: 50, color: const Color(0xFFE9ECE9)),
              Expanded(
                child: BalanceCell(
                  title: 'To pay',
                  value: formatRupees(widget.store.payableTotal),
                  icon: Icons.north_east_rounded,
                  tint: const Color(0xFFE28B32),
                ),
              ),
            ],
          ),
        ),
      ),
      const SizedBox(height: 20),
      if (widget.tallyDataService != null) ...[
        _buildTallyDataSection(),
        const SizedBox(height: 12),
      ] else ...[
        SectionTitle(
          title: 'Recent vouchers',
          action: 'See all',
          onAction: () => widget.onNavigate(3),
        ),
        const SizedBox(height: 8),
        VoucherList(store: widget.store, limit: 3),
        const SizedBox(height: 12),
      ],
      DemoNotice(
        message: widget.tallyDataService == null
            ? 'Offline demo data. This app is not connected to Livekeeping services or Tally.'
            : 'Dashboard summaries are demo data. Tally ledger data is live.',
      ),
    ],
  );

  Widget _buildTallyDataSection() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        children: [
          const Expanded(
            child: Text(
              'Tally ledger data',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
          ),
          IconButton(
            tooltip: 'Refresh Tally data',
            onPressed: _isLoadingTally || _isLoadingMoreTally
                ? null
                : () => unawaited(_loadTallyData(reset: true)),
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      AppCard(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (_isLoadingTally && _tallyRecords.isEmpty)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(16),
                    child: CircularProgressIndicator(),
                  ),
                )
              else if (_tallyError != null && _tallyRecords.isEmpty)
                _TallyDataMessage(
                  message: _tallyError!,
                  actionLabel: 'Try again',
                  onAction: () => unawaited(_loadTallyData(reset: true)),
                )
              else if (_tallyRecords.isEmpty)
                const _TallyDataMessage(
                  message: 'No Tally ledgers have been synced yet.',
                )
              else ...[
                Text(
                  'Showing ${_tallyRecords.length} of $_tallyTotal · $_tallyTable',
                  style: const TextStyle(color: muted, fontSize: 11),
                ),
                const SizedBox(height: 5),
                for (final record in _tallyRecords)
                  _TallyRecordTile(record: record),
                if (_tallyError != null) ...[
                  const SizedBox(height: 8),
                  _TallyDataMessage(
                    message: _tallyError!,
                    actionLabel: 'Retry',
                    onAction: () => unawaited(_loadTallyData(reset: false)),
                  ),
                ] else if (_tallyRecords.length < _tallyTotal) ...[
                  const SizedBox(height: 8),
                  Center(
                    child: TextButton(
                      onPressed: _isLoadingMoreTally
                          ? null
                          : () => unawaited(_loadTallyData(reset: false)),
                      child: _isLoadingMoreTally
                          ? const SizedBox(
                              height: 18,
                              width: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('Load more'),
                    ),
                  ),
                ],
              ],
              if (_tallyResponseJson != null) ...[
                const SizedBox(height: 12),
                const Divider(),
                const SizedBox(height: 4),
                const Text(
                  'Latest API response · JSON',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                Container(
                  height: 220,
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF4F6F4),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: SingleChildScrollView(
                    key: const Key('tally-json-scrollbox'),
                    child: SelectableText(
                      _tallyResponseJson!,
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        fontSize: 11,
                        height: 1.45,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    ],
  );
}

class _TallyRecordTile extends StatelessWidget {
  const _TallyRecordTile({required this.record});

  final TallyDataRecord record;

  @override
  Widget build(BuildContext context) {
    final title = _displayTitle(record);
    final summary = record.data.entries
        .where((entry) => entry.value is String || entry.value is num)
        .take(3)
        .map((entry) => '${entry.key}: ${entry.value}')
        .join(' · ');
    return ListTile(
      contentPadding: EdgeInsets.zero,
      dense: true,
      leading: const Icon(Icons.receipt_long_outlined, color: brandGreen),
      title: Text(
        title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
      ),
      subtitle: Text(
        summary.isEmpty ? record.externalId : summary,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontSize: 11, color: muted),
      ),
    );
  }

  String _displayTitle(TallyDataRecord record) {
    for (final key in const [
      'voucher_number',
      'voucher_no',
      'number',
      'name',
    ]) {
      final value = record.data[key];
      if (value is String && value.isNotEmpty) return value;
      if (value is num) return value.toString();
    }
    return record.externalId;
  }
}

class _TallyDataMessage extends StatelessWidget {
  const _TallyDataMessage({
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(message, style: const TextStyle(color: muted, fontSize: 12)),
      if (actionLabel != null)
        Align(
          alignment: Alignment.centerRight,
          child: TextButton(onPressed: onAction, child: Text(actionLabel!)),
        ),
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
