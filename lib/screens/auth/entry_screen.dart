import 'package:flutter/material.dart';

import '../../widgets/app_fields.dart';

import '../../core/theme/app_theme.dart';

class DemoEntryScreen extends StatefulWidget {
  const DemoEntryScreen({required this.onEnter, super.key});
  final VoidCallback onEnter;

  @override
  State<DemoEntryScreen> createState() => _DemoEntryScreenState();
}

class _DemoEntryScreenState extends State<DemoEntryScreen> {
  final phone = TextEditingController();
  bool valid = false;

  @override
  void dispose() {
    phone.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 22, 24, 28),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: constraints.maxHeight > 50
                  ? constraints.maxHeight - 50
                  : 0,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Image.asset('assets/images/liveledger-logo.png', height: 66),
                const SizedBox(height: 14),
                ClipRRect(
                  borderRadius: BorderRadius.circular(24),
                  child: Image.asset(
                    'assets/images/onboarding.png',
                    height: 205,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(height: 24),
                const Text(
                  'Your business,\nwithin reach',
                  style: TextStyle(
                    fontSize: 29,
                    height: 1.2,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'View your books, track outstanding payments and stay on top of business from anywhere.',
                  style: TextStyle(color: muted, height: 1.55),
                ),
                const SizedBox(height: 23),
                const Text(
                  'Mobile number',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                AppTextField(
                  controller: phone,
                  keyboardType: TextInputType.phone,
                  maxLength: 10,
                  onChanged: (value) =>
                      setState(() => valid = value.trim().length == 10),
                  decoration: const InputDecoration(
                    counterText: '',
                    prefixText: '+91  ',
                    prefixStyle: TextStyle(
                      color: ink,
                      fontWeight: FontWeight.w600,
                    ),
                    hintText: 'Enter your mobile number',
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: FilledButton(
                    onPressed: valid ? () => _showOtp(context) : null,
                    child: const Text('Continue with OTP'),
                  ),
                ),
                Center(
                  child: TextButton.icon(
                    onPressed: widget.onEnter,
                    icon: const Icon(Icons.visibility_outlined, size: 18),
                    label: const Text('Explore offline demo'),
                  ),
                ),
                const Center(
                  child: Text(
                    'Demo only · OTP and data are not connected to a server',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: muted, fontSize: 11),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );

  Future<void> _showOtp(BuildContext context) async {
    final accepted = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => const OtpSheet(),
    );
    if (accepted == true && mounted) widget.onEnter();
  }
}

class OtpSheet extends StatefulWidget {
  const OtpSheet({super.key});

  @override
  State<OtpSheet> createState() => _OtpSheetState();
}

class _OtpSheetState extends State<OtpSheet> {
  final code = TextEditingController();

  @override
  void dispose() {
    code.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.fromLTRB(
      24,
      20,
      24,
      24 + MediaQuery.viewInsetsOf(context).bottom,
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Verify your number',
          style: TextStyle(fontSize: 21, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        const Text(
          'Enter any 6 digits to continue in this local demo.',
          style: TextStyle(color: muted),
        ),
        const SizedBox(height: 18),
        AppTextField(
          controller: code,
          keyboardType: TextInputType.number,
          maxLength: 6,
          decoration: const InputDecoration(
            counterText: '',
            hintText: '6-digit OTP',
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          height: 50,
          child: FilledButton(
            onPressed: () {
              if (code.text.trim().length == 6) Navigator.pop(context, true);
            },
            child: const Text('Verify and continue'),
          ),
        ),
      ],
    ),
  );
}
