import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme/app_theme.dart';
import '../../data/auth/auth_session_store.dart';
import '../../data/auth/business_auth_service.dart';
import '../../widgets/app_fields.dart';

class DemoEntryScreen extends StatefulWidget {
  const DemoEntryScreen({
    required this.onAuthenticated,
    required this.onExploreDemo,
    required this.persistSession,
    super.key,
  });

  final ValueChanged<BusinessAuthSession> onAuthenticated;
  final VoidCallback onExploreDemo;
  final Future<void> Function(BusinessAuthSession) persistSession;

  @override
  State<DemoEntryScreen> createState() => _DemoEntryScreenState();
}

class _DemoEntryScreenState extends State<DemoEntryScreen> {
  final phone = TextEditingController();
  final authService = BusinessAuthService();
  String? errorMessage;
  bool isLoading = false;

  bool get validPhone => RegExp(r'^\d{10}$').hasMatch(phone.text.trim());

  @override
  void dispose() {
    phone.dispose();
    authService.close();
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
                  textInputAction: TextInputAction.done,
                  maxLength: 10,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  onChanged: (_) => setState(() {
                    errorMessage = null;
                  }),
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
                if (errorMessage != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    errorMessage!,
                    style: const TextStyle(color: LedgerColors.error),
                  ),
                ],
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: FilledButton(
                    onPressed: validPhone && !isLoading
                        ? _startTotpSignIn
                        : null,
                    child: isLoading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Verify authenticator code'),
                  ),
                ),
                Center(
                  child: TextButton.icon(
                    onPressed: isLoading ? null : widget.onExploreDemo,
                    icon: const Icon(Icons.visibility_outlined, size: 18),
                    label: const Text('Explore offline demo'),
                  ),
                ),
                const Center(
                  child: Text(
                    'Enter the current code from your authenticator app.',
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

  Future<void> _startTotpSignIn() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });
    try {
      final session = await showModalBottomSheet<BusinessAuthSession>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        builder: (_) => _TotpVerificationForm(
          authService: authService,
          mobile: '+91${phone.text.trim()}',
          persistSession: widget.persistSession,
        ),
      );
      if (session != null && mounted) widget.onAuthenticated(session);
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }
}

class _TotpVerificationForm extends StatefulWidget {
  const _TotpVerificationForm({
    required this.authService,
    required this.mobile,
    required this.persistSession,
  });

  final BusinessAuthService authService;
  final String mobile;
  final Future<void> Function(BusinessAuthSession) persistSession;

  @override
  State<_TotpVerificationForm> createState() => _TotpVerificationFormState();
}

class _TotpVerificationFormState extends State<_TotpVerificationForm> {
  final code = TextEditingController();
  String? errorMessage;
  bool isVerifying = false;

  @override
  void dispose() {
    code.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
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
          'Verify authenticator',
          style: TextStyle(fontSize: 21, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        Text(
          'Enter the current 6-digit code for ${widget.mobile}.',
          style: const TextStyle(color: muted),
        ),
        const SizedBox(height: 18),
        AppTextField(
          controller: code,
          keyboardType: TextInputType.number,
          textInputAction: TextInputAction.done,
          textAlign: TextAlign.center,
          maxLength: 6,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          onChanged: (_) => setState(() => errorMessage = null),
          decoration: const InputDecoration(
            counterText: '',
            hintText: '6-digit code',
          ),
        ),
        if (errorMessage != null) ...[
          const SizedBox(height: 8),
          Text(errorMessage!, style: const TextStyle(color: LedgerColors.error)),
        ],
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          height: 50,
          child: FilledButton(
            onPressed: code.text.trim().length == 6 && !isVerifying
                ? _verifyCode
                : null,
            child: isVerifying
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Verify and continue'),
          ),
        ),
      ],
    ),
  );

  Future<void> _verifyCode() async {
    setState(() {
      isVerifying = true;
      errorMessage = null;
    });
    try {
      final session = await widget.authService.verify(
        mobile: widget.mobile,
        clientApp: 'liveledger',
        code: code.text.trim(),
      );
      await widget.persistSession(session);
      if (mounted) Navigator.pop(context, session);
    } on AuthSessionPersistenceException catch (error) {
      if (mounted) setState(() => errorMessage = error.message);
    } on BusinessAuthException catch (error) {
      if (mounted) setState(() => errorMessage = error.message);
    } finally {
      if (mounted) setState(() => isVerifying = false);
    }
  }
}
