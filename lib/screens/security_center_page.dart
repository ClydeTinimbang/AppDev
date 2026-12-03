import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import '../widgets/section_card.dart';

class SecurityCenterPage extends StatelessWidget {
  const SecurityCenterPage({super.key});

  void _toast(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _toggle(BuildContext context, bool value) async {
    final state = AppState.instance;
    if (value) {
      // Confirm the fingerprint works before turning protection on.
      final ok = await AuthService.authenticate('Verify to enable fingerprint login');
      if (!context.mounted) return;
      if (!ok) {
        _toast(context,
            'Could not verify. Make sure a fingerprint is enrolled on this phone.');
        return;
      }
      await state.recordLogin();
    }
    await state.setFingerprintEnabled(value);
  }

  Future<void> _test(BuildContext context) async {
    final ok = await AuthService.authenticate('Test authentication');
    if (!context.mounted) return;
    if (ok) {
      await AppState.instance.recordLogin();
      if (!context.mounted) return;
      _toast(context, 'Authentication successful.');
    } else {
      _toast(context, 'Authentication failed or was cancelled.');
    }
  }

  Widget _tile(IconData icon, String title, String subtitle, {Widget? trailing}) {
    return SectionCard(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      child: Row(
        children: [
          Icon(icon, color: AppColors.subtext, size: 28),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontSize: 18)),
                const SizedBox(height: 4),
                Text(subtitle,
                    style: const TextStyle(
                        fontSize: 15, color: AppColors.subtext)),
              ],
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Security Center')),
      body: ListenableBuilder(
        listenable: AppState.instance,
        builder: (context, _) {
          final state = AppState.instance;
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            children: [
              _tile(
                Icons.fingerprint,
                'Fingerprint Login',
                'Ask for fingerprint before protected actions',
                trailing: Switch(
                  value: state.fingerprintEnabled,
                  onChanged: (v) => _toggle(context, v),
                ),
              ),
              const SizedBox(height: 4),
              _tile(Icons.face, 'Face Authentication',
                  'Depends on the phone; not reported to apps'),
              const SizedBox(height: 4),
              _tile(Icons.access_time, 'Last Login Time',
                  formatDateTime(state.lastLogin)),
              const SizedBox(height: 4),
              _tile(
                Icons.verified_user,
                'Access Status',
                state.fingerprintEnabled
                    ? 'Protected (fingerprint login is on)'
                    : 'Not protected (fingerprint login is off)',
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: () => _test(context),
                icon: const Icon(Icons.fingerprint),
                label: const Text('Test Authentication'),
              ),
            ],
          );
        },
      ),
    );
  }
}
