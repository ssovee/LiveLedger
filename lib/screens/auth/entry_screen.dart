import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:qr_flutter/qr_flutter.dart';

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
                    style: const TextStyle(color: Colors.red),
                  ),
                ],
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: FilledButton(
                    onPressed: validPhone && !isLoading
                        ? _startTotpSetup
                        : null,
                    child: isLoading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Set up authenticator'),
                  ),
                ),
                Center(
                  child: TextButton(
                    onPressed: validPhone && !isLoading
                        ? _startTotpSignIn
                        : null,
                    child: const Text('Already set up? Sign in with a code'),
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
                    'No SMS is sent. You will need an authenticator app.',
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

  Future<void> _startTotpSetup() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });
    try {
      final enrollment = await authService.setup(
        mobile: '+91${phone.text.trim()}',
        clientApp: 'liveledger',
      );
      if (!mounted) return;
      final session = await showModalBottomSheet<BusinessAuthSession>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        builder: (_) => _TotpSetupSheet(
          authService: authService,
          enrollment: enrollment,
          persistSession: widget.persistSession,
        ),
      );
      if (session != null && mounted) widget.onAuthenticated(session);
    } on AuthenticatorAlreadyEnrolledException {
      if (mounted) await _startTotpSignIn();
    } on BusinessAuthException catch (error) {
      if (mounted) setState(() => errorMessage = error.message);
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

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

class _TotpSetupSheet extends StatefulWidget {
  const _TotpSetupSheet({
    required this.authService,
    required this.enrollment,
    required this.persistSession,
    super.key,
  });

  final BusinessAuthService authService;
  final TotpEnrollment enrollment;
  final Future<void> Function(BusinessAuthSession) persistSession;

  @override
  State<_TotpSetupSheet> createState() => _TotpSetupSheetState();
}

class _TotpSetupSheetState extends State<_TotpSetupSheet> {
  bool hasScannedQr = false;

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
          'Set up your authenticator',
          style: TextStyle(fontSize: 21, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 8),
        Text(
          hasScannedQr
              ? 'Enter the current code for ${widget.enrollment.mobile}. Setup expires in ${widget.enrollment.expiresIn ~/ 60} minutes.'
              : 'Scan this QR code with your authenticator app to add ${widget.enrollment.mobile}. Setup expires in ${widget.enrollment.expiresIn ~/ 60} minutes.',
          style: const TextStyle(color: muted),
        ),
        const SizedBox(height: 8),
        const Text(
          'Keep your setup key private. No SMS is sent and this does not verify phone ownership.',
          style: TextStyle(color: muted, fontSize: 12),
        ),
        const SizedBox(height: 18),
        if (hasScannedQr) _buildVerificationStep() else _buildQrStep(),
      ],
    ),
  );

  Widget _buildQrStep() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Center(
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
          ),
          child: QrImageView(
            data: widget.enrollment.otpauthUri,
            version: QrVersions.auto,
            size: 220,
            semanticsLabel: 'Authenticator setup QR code',
          ),
        ),
      ),
      const SizedBox(height: 12),
      _CredentialCard(
        label: 'Manual setup key',
        value: widget.enrollment.secret,
      ),
      const SizedBox(height: 16),
      SizedBox(
        height: 50,
        child: FilledButton(
          onPressed: () => setState(() => hasScannedQr = true),
          child: const Text("I've scanned the QR code"),
        ),
      ),
    ],
  );

  Widget _buildVerificationStep() => _TotpVerificationForm(
    authService: widget.authService,
    mobile: widget.enrollment.mobile,
    persistSession: widget.persistSession,
    onBack: () => setState(() => hasScannedQr = false),
  );
}

class _TotpVerificationForm extends StatefulWidget {
  const _TotpVerificationForm({
    required this.authService,
    required this.mobile,
    required this.persistSession,
    this.onBack,
    super.key,
  });

  final BusinessAuthService authService;
  final String mobile;
  final Future<void> Function(BusinessAuthSession) persistSession;
  final VoidCallback? onBack;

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
          Text(errorMessage!, style: const TextStyle(color: Colors.red)),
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
        if (widget.onBack != null)
          Center(
            child: TextButton.icon(
              onPressed: isVerifying ? null : widget.onBack,
              icon: const Icon(Icons.arrow_back, size: 18),
              label: const Text('Back to QR code'),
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

class _CredentialCard extends StatelessWidget {
  const _CredentialCard({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
              IconButton(
                tooltip: 'Copy $label',
                onPressed: () async {
                  await Clipboard.setData(ClipboardData(text: value));
                  if (context.mounted) {
                    ScaffoldMessenger.of(context)
                        .showSnackBar(SnackBar(content: Text('$label copied')));
                  }
                },
                icon: const Icon(Icons.copy_outlined, size: 18),
              ),
            ],
          ),
          SelectableText(value, style: const TextStyle(fontSize: 12)),
        ],
      ),
    ),
  );
}
