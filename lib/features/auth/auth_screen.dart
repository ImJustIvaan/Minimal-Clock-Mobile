import 'package:flutter/material.dart';
import '../../core/services/authgear_service.dart';
import '../../core/services/tv_platform_service.dart';
import '../../shared/widgets/tv_focusable.dart';
import 'tv_pairing_screen.dart';

/// Password, magic link/OTP, Google, and Apple are all configured on
/// Authgear's own hosted login page — this app has no sign-in UI of its own
/// beyond this single "Continue" button.
class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  bool _loading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    TvPlatformService.isAndroidTv().then((isTv) {
      if (!mounted || !isTv) return;
      // A remote makes typing painful, so TVs go straight to the QR
      // sign-in flow instead of opening Authgear's hosted page.
      _openTvPairing();
    });
  }

  void _openTvPairing() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const TvPairingScreen()),
    );
  }

  Future<void> _continue() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await AuthgearService.instance.signIn();
    } catch (e) {
      if (mounted) setState(() => _error = 'Sign-in failed. Try again.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.onSurface;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'SIGN IN',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13,
                    letterSpacing: 4,
                    color: color.withOpacity(0.4),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'One account across the web, desktop, and this app.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 13, color: color.withOpacity(0.5)),
                ),
                const SizedBox(height: 40),
                if (_error != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: Text(
                      _error!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.redAccent, fontSize: 13),
                    ),
                  ),
                _PrimaryButton(
                  label: _loading ? '...' : 'Continue',
                  color: color,
                  onTap: _loading ? null : _continue,
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(child: Divider(color: color.withOpacity(0.12))),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Text('OR', style: TextStyle(color: color.withOpacity(0.3), fontSize: 11)),
                    ),
                    Expanded(child: Divider(color: color.withOpacity(0.12))),
                  ],
                ),
                const SizedBox(height: 24),
                OutlinedButton.icon(
                  onPressed: _loading ? null : _openTvPairing,
                  icon: Icon(Icons.qr_code, color: color.withOpacity(0.8)),
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: color.withOpacity(0.2)),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  label: Text('Sign in with QR code', style: TextStyle(color: color)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PrimaryButton extends StatelessWidget {
  final String label;
  final Color color;
  final VoidCallback? onTap;

  const _PrimaryButton({required this.label, required this.color, this.onTap});

  @override
  Widget build(BuildContext context) {
    return TvFocusable(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: onTap == null ? color.withOpacity(0.3) : color,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              color: Theme.of(context).colorScheme.surface,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}
