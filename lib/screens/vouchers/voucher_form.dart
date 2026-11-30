import 'package:flutter/material.dart';

import '../../widgets/app_fields.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/demo_message.dart';
import '../../data/demo_store.dart';

Future<void> showVoucherForm(
  BuildContext context,
  DemoStore store, {
  String? type,
}) async {
  final voucher = await showModalBottomSheet<VoucherRecord>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => VoucherForm(store: store, initialType: type),
  );
  if (voucher != null) {
    store.addVoucher(voucher);
    if (context.mounted) {
      showDemoMessage(context, '${voucher.type} voucher saved locally.');
    }
  }
}

class VoucherForm extends StatefulWidget {
  const VoucherForm({required this.store, this.initialType, super.key});
  final DemoStore store;
  final String? initialType;

  @override
  State<VoucherForm> createState() => _VoucherFormState();
}

class _VoucherFormState extends State<VoucherForm> {
  final party = TextEditingController();
  final amount = TextEditingController();
  final quantity = TextEditingController(text: '1');
  final shippingAddress = TextEditingController();
  final narration = TextEditingController();
  late String type = widget.initialType ?? 'Sales';
  late ItemRecord selectedItem = widget.store.items.first;
  late String unit = selectedItem.unit;
  late String godown = selectedItem.godown;
  late String batch = selectedItem.batch;
  double taxRate = 18;
  String paymentMode = 'Bank transfer';
  double get unitFactor => switch (unit) {
    'box' => 10,
    'carton' => 100,
    'dozen' => 12,
    _ => 1,
  };
  bool get usesItems =>
      !{'Receipt', 'Payment', 'Journal', 'Contra'}.contains(type);
  bool get usesShipping =>
      {'Sales', 'Sales Order', 'Delivery Note', 'Quotation'}.contains(type);

  @override
  void dispose() {
    party.dispose();
    amount.dispose();
    quantity.dispose();
    shippingAddress.dispose();
    narration.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.fromLTRB(
      20,
      20,
      20,
      20 + MediaQuery.viewInsetsOf(context).bottom,
    ),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Create voucher',
            style: TextStyle(fontSize: 21, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 14),
          AppDropdownField<String>(
            initialValue: type,
            decoration: const InputDecoration(labelText: 'Voucher type'),
            items: [
              for (final item in demoVoucherTypes)
                DropdownMenuItem(value: item, child: Text(item)),
            ],
            onChanged: (value) => setState(() => type = value ?? type),
          ),
          const SizedBox(height: 12),
          AppTextField(
            controller: party,
            decoration: const InputDecoration(
              labelText: 'Party name',
              hintText: 'Enter party',
            ),
          ),
          if (usesItems) ...[
            const SizedBox(height: 12),
            AppDropdownField<ItemRecord>(
              initialValue: selectedItem,
              decoration: const InputDecoration(labelText: 'Item'),
              items: [
                for (final item in widget.store.items)
                  DropdownMenuItem(value: item, child: Text(item.name)),
              ],
              onChanged: (value) => setState(() {
                selectedItem = value ?? selectedItem;
                unit = selectedItem.unit;
                godown = selectedItem.godown;
                batch = selectedItem.batch;
                final qty = double.tryParse(quantity.text) ?? 1;
                amount.text = (selectedItem.rate * qty * unitFactor)
                    .toStringAsFixed(2);
              }),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: AppTextField(
                    controller: quantity,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(labelText: 'Quantity'),
                  ),
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: AppDropdownField<String>(
                    initialValue: unit,
                    decoration: const InputDecoration(labelText: 'Unit'),
                    items: {unit, 'box', 'carton', 'dozen'}
                        .map(
                          (value) => DropdownMenuItem(
                            value: value,
                            child: Text(value),
                          ),
                        )
                        .toList(),
                    onChanged: (value) => setState(() => unit = value ?? unit),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: AppDropdownField<String>(
                    initialValue: godown,
                    decoration: const InputDecoration(labelText: 'Godown'),
                    items:
                        {
                              godown,
                              'Main Godown',
                              'Sector 18 Store',
                              'Noida Warehouse',
                            }
                            .map(
                              (value) => DropdownMenuItem(
                                value: value,
                                child: Text(
                                  value,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            )
                            .toList(),
                    onChanged: (value) =>
                        setState(() => godown = value ?? godown),
                  ),
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: AppDropdownField<String>(
                    initialValue: batch,
                    decoration: const InputDecoration(labelText: 'Batch / lot'),
                    items: {batch, 'LOT-26A', 'LOT-26B', 'LOT-26C'}
                        .map(
                          (value) => DropdownMenuItem(
                            value: value,
                            child: Text(value),
                          ),
                        )
                        .toList(),
                    onChanged: (value) =>
                        setState(() => batch = value ?? batch),
                  ),
                ),
              ],
            ),
          ],
          if (usesShipping) ...[
            const SizedBox(height: 12),
            AppTextField(
              controller: shippingAddress,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Shipping address',
                hintText: 'Edit delivery address',
              ),
            ),
          ],
          if ({'Receipt', 'Payment', 'Contra'}.contains(type)) ...[
            const SizedBox(height: 12),
            AppDropdownField<String>(
              initialValue: paymentMode,
              decoration: const InputDecoration(labelText: 'Payment mode'),
              items: const ['Cash', 'Bank transfer', 'UPI', 'Cheque']
                  .map(
                    (value) =>
                        DropdownMenuItem(value: value, child: Text(value)),
                  )
                  .toList(),
              onChanged: (value) =>
                  setState(() => paymentMode = value ?? paymentMode),
            ),
          ],
          const SizedBox(height: 12),
          AppTextField(
            controller: narration,
            maxLines: 2,
            decoration: const InputDecoration(
              labelText: 'Notes / narration',
              hintText: 'Optional details',
            ),
          ),
          const SizedBox(height: 12),
          AppTextField(
            controller: amount,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              labelText: 'Amount',
              prefixText: '₹ ',
              hintText: '0.00',
            ),
          ),
          if (usesItems) ...[
            const SizedBox(height: 10),
            AppDropdownField<double>(
              initialValue: taxRate,
              decoration: const InputDecoration(labelText: 'GST rate'),
              items: const [0.0, 5.0, 12.0, 18.0, 28.0]
                  .map(
                    (value) => DropdownMenuItem(
                      value: value,
                      child: Text('${value.toStringAsFixed(0)}%'),
                    ),
                  )
                  .toList(),
              onChanged: (value) => setState(() => taxRate = value ?? taxRate),
            ),
            const SizedBox(height: 7),
            Text(
              'Smart suggestion · ${selectedItem.name} at ${formatRupees(selectedItem.rate)} per ${selectedItem.unit}. ${unit == selectedItem.unit ? '' : '1 $unit = ${unitFactor.toStringAsFixed(0)} ${selectedItem.unit}. '}Estimated GST: ${formatRupees((double.tryParse(amount.text) ?? 0) * taxRate / 100)}',
              style: const TextStyle(color: muted, fontSize: 10),
            ),
          ],
          const SizedBox(height: 12),
          const Text(
            'This saves a sample entry on this device only.',
            style: TextStyle(color: muted, fontSize: 11),
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: FilledButton(
              onPressed: _save,
              child: const Text('Save voucher'),
            ),
          ),
        ],
      ),
    ),
  );

  void _save() {
    final value = double.tryParse(amount.text.trim());
    final qty = double.tryParse(quantity.text.trim()) ?? 1;
    final reducesStock = {'Sales', 'Delivery Note'}.contains(type);
    if (party.text.trim().isEmpty ||
        value == null ||
        value <= 0 ||
        qty <= 0 ||
        (reducesStock && qty * unitFactor > selectedItem.quantity)) {
      showDemoMessage(
        context,
        'Check the party, amount and available item quantity.',
      );
      return;
    }
    Navigator.pop(
      context,
      VoucherRecord(
        type,
        '$type-${DateTime.now().millisecondsSinceEpoch % 10000}',
        party.text.trim(),
        value,
        'Just now',
        item: usesItems ? selectedItem.name : 'General entry',
        quantity: qty,
        unit: unit,
        godown: godown,
        batch: batch,
        shippingAddress: shippingAddress.text.trim(),
        gstRate: taxRate,
        unitFactor: unitFactor,
        paymentMode: {'Receipt', 'Payment', 'Contra'}.contains(type)
            ? paymentMode
            : '',
        narration: narration.text.trim(),
      ),
    );
  }
}
