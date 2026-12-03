import 'package:flutter/material.dart';

import '../../widgets/app_fields.dart';
import '../../widgets/app_card.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/demo_message.dart';
import '../../data/demo_store.dart';
import '../../widgets/screen_components.dart';
import 'feature_components.dart';

class InvoiceDesignerScreen extends StatefulWidget {
  const InvoiceDesignerScreen({required this.store, super.key});
  final DemoStore store;

  @override
  State<InvoiceDesignerScreen> createState() => _InvoiceDesignerScreenState();
}

class _InvoiceDesignerScreenState extends State<InvoiceDesignerScreen> {
  final terms = TextEditingController(
    text: 'Goods once sold will not be taken back.',
  );

  @override
  void dispose() {
    terms.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FeaturePage(
    title: 'GST invoices',
    children: [
      const Text(
        'Choose a PDF style and the details shown on your demo invoice.',
        style: TextStyle(color: muted),
      ),
      const SizedBox(height: 14),
      AppDropdownField<String>(
        initialValue: widget.store.invoiceTemplate,
        decoration: const InputDecoration(labelText: 'Invoice template'),
        items: const ['Modern Green', 'Classic', 'Compact', 'Minimal']
            .map((name) => DropdownMenuItem(value: name, child: Text(name)))
            .toList(),
        onChanged: (value) => setState(
          () => widget.store.invoiceTemplate =
              value ?? widget.store.invoiceTemplate,
        ),
      ),
      const SizedBox(height: 8),
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: const Text('Show GST summary'),
        subtitle: const Text('Taxable value, CGST, SGST and total'),
        value: widget.store.showGstInInvoice,
        onChanged: (value) =>
            setState(() => widget.store.showGstInInvoice = value),
      ),
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: const Text('Show bank details'),
        value: widget.store.showBankDetails,
        onChanged: (value) =>
            setState(() => widget.store.showBankDetails = value),
      ),
      AppTextField(
        controller: terms,
        maxLines: 3,
        decoration: const InputDecoration(labelText: 'Invoice footer / terms'),
      ),
      const SizedBox(height: 14),
      SizedBox(
        width: double.infinity,
        child: FilledButton.icon(
          onPressed: () => _preview(context, terms.text),
          icon: const Icon(Icons.picture_as_pdf_outlined),
          label: const Text('Preview invoice'),
        ),
      ),
      const SizedBox(height: 12),
      const DemoNotice(
        message:
            'Demo mode: actions update only the sample data on this device.',
      ),
    ],
  );

  Future<void> _preview(
    BuildContext context,
    String footer,
  ) => showDialog<void>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('Invoice preview'),
      content: SizedBox(
        width: 400,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.store.company,
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 18),
            ),
            const Divider(),
            const Text('GST TAX INVOICE · INV-2406'),
            const SizedBox(height: 8),
            const Text('Shree Ganesh Stores'),
            const Text('LED Panel 18W   20 pcs     ₹ 18,600'),
            if (widget.store.showGstInInvoice)
              const Text('GST summary   CGST ₹ 1,116   SGST ₹ 1,116'),
            if (widget.store.showBankDetails)
              const Text('Bank: Demo Bank · A/C ending 2048'),
            const Divider(),
            Text(footer, style: const TextStyle(color: muted, fontSize: 11)),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext),
          child: const Text('Close'),
        ),
        FilledButton(
          onPressed: () {
            Navigator.pop(dialogContext);
            showDemoMessage(context, 'Invoice preview saved locally.');
          },
          child: const Text('Save template'),
        ),
      ],
    ),
  );
}

class EInvoiceScreen extends StatefulWidget {
  const EInvoiceScreen({required this.store, super.key});
  final DemoStore store;

  @override
  State<EInvoiceScreen> createState() => _EInvoiceScreenState();
}

class _EInvoiceScreenState extends State<EInvoiceScreen> {
  final address = TextEditingController(
    text: 'Plot 18, Sector 63, Noida, Uttar Pradesh 201301',
  );
  late VoucherRecord selectedVoucher = widget.store.vouchers.firstWhere(
    (voucher) => voucher.type == 'Sales',
    orElse: () => widget.store.vouchers.first,
  );
  bool generated = false;

  @override
  void dispose() {
    address.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FeaturePage(
    title: 'E-Invoice',
    children: [
      const ComplianceBanner(
        icon: Icons.qr_code_2,
        title: 'Create from a sales voucher',
        subtitle: 'The preview uses demo values. No IRP request is sent.',
      ),
      const SizedBox(height: 14),
      AppDropdownField<VoucherRecord>(
        initialValue: selectedVoucher,
        decoration: const InputDecoration(labelText: 'Sales voucher'),
        items: widget.store.vouchers
            .where((voucher) => voucher.type == 'Sales')
            .map(
              (voucher) => DropdownMenuItem(
                value: voucher,
                child: Text(
                  '${voucher.number} · ${voucher.party}',
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            )
            .toList(),
        onChanged: (value) => setState(() {
          selectedVoucher = value ?? selectedVoucher;
          generated = false;
        }),
      ),
      const SizedBox(height: 8),
      const InfoRow(label: 'GSTIN', value: '09ABCDE1234F1Z5'),
      const SizedBox(height: 12),
      AppTextField(
        controller: address,
        maxLines: 2,
        decoration: const InputDecoration(
          labelText: 'Editable shipping address',
        ),
      ),
      const SizedBox(height: 12),
      if (!generated)
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: () => setState(() => generated = true),
            icon: const Icon(Icons.bolt),
            label: const Text('Generate e-invoice preview'),
          ),
        )
      else ...[
        AppCard(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.verified, color: brandGreen),
                    SizedBox(width: 8),
                    Text(
                      'Demo IRN generated',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  'IRN: DEMO-IRN-${selectedVoucher.number}',
                  style: const TextStyle(fontFamily: 'monospace'),
                ),
                const SizedBox(height: 9),
                const Center(
                  child: Icon(Icons.qr_code_2, size: 90, color: ink),
                ),
                Text(
                  address.text,
                  style: const TextStyle(color: muted, fontSize: 11),
                ),
              ],
            ),
          ),
        ),
        OutlinedButton.icon(
          onPressed: () =>
              showDemoMessage(context, 'Demo PDF is ready to share.'),
          icon: const Icon(Icons.ios_share),
          label: const Text('Share PDF'),
        ),
        TextButton(
          onPressed: () => setState(() => generated = false),
          child: const Text('Cancel demo e-invoice'),
        ),
      ],
      const SizedBox(height: 12),
      const DemoNotice(
        message:
            'Demo mode: actions update only the sample data on this device.',
      ),
    ],
  );
}

class EWayBillScreen extends StatefulWidget {
  const EWayBillScreen({required this.store, super.key});
  final DemoStore store;

  @override
  State<EWayBillScreen> createState() => _EWayBillScreenState();
}

class _EWayBillScreenState extends State<EWayBillScreen> {
  final vehicle = TextEditingController();
  final distance = TextEditingController(text: '42');
  late VoucherRecord selectedVoucher = widget.store.vouchers.firstWhere(
    (voucher) => voucher.type == 'Sales',
    orElse: () => widget.store.vouchers.first,
  );
  bool generated = false;

  @override
  void dispose() {
    vehicle.dispose();
    distance.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FeaturePage(
    title: 'E-Way Bill',
    children: [
      const ComplianceBanner(
        icon: Icons.local_shipping_outlined,
        title: 'Create from a sales voucher',
        subtitle: 'Pre-filled demo details can be edited before preview.',
      ),
      const SizedBox(height: 14),
      AppDropdownField<VoucherRecord>(
        initialValue: selectedVoucher,
        decoration: const InputDecoration(labelText: 'Sales voucher'),
        items: widget.store.vouchers
            .where((voucher) => voucher.type == 'Sales')
            .map(
              (voucher) => DropdownMenuItem(
                value: voucher,
                child: Text(
                  '${voucher.number} · ${voucher.party}',
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            )
            .toList(),
        onChanged: (value) => setState(() {
          selectedVoucher = value ?? selectedVoucher;
          generated = false;
        }),
      ),
      const SizedBox(height: 10),
      AppTextField(
        controller: vehicle,
        textCapitalization: TextCapitalization.characters,
        decoration: const InputDecoration(
          labelText: 'Vehicle number',
          hintText: 'UP 16 AB 1234',
        ),
      ),
      const SizedBox(height: 10),
      AppTextField(
        controller: distance,
        keyboardType: TextInputType.number,
        decoration: const InputDecoration(labelText: 'Approx. distance (km)'),
      ),
      const SizedBox(height: 10),
      const InfoRow(label: 'Transporter', value: 'Demo Logistics'),
      const SizedBox(height: 14),
      if (!generated)
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: () => setState(() => generated = true),
            icon: const Icon(Icons.bolt),
            label: const Text('Generate e-way bill preview'),
          ),
        )
      else ...[
        AppCard(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'DEMO E-WAY BILL · EWB-${selectedVoucher.number}',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                Text(
                  'Vehicle: ${vehicle.text.isEmpty ? 'UP 16 AB 1234' : vehicle.text.toUpperCase()}',
                ),
                Text('Distance: ${distance.text} km'),
                const Text('Valid until: Tomorrow, 11:59 PM'),
                const SizedBox(height: 12),
                Container(
                  height: 105,
                  decoration: BoxDecoration(
                    color: LedgerColors.positiveSurfaceLight,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Center(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.location_on, color: brandGreen),
                        Text('  Noida  ────────  Ghaziabad  ──  Delhi'),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        OutlinedButton.icon(
          onPressed: () => showDemoMessage(
            context,
            'Demo e-way bill PDF is ready to share.',
          ),
          icon: const Icon(Icons.ios_share),
          label: const Text('Share e-way bill'),
        ),
      ],
      const SizedBox(height: 12),
      const DemoNotice(
        message:
            'Demo mode: actions update only the sample data on this device.',
      ),
    ],
  );
}
