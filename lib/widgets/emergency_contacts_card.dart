import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../services/auth_service.dart';
import '../services/location_service.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import 'edit_value_dialog.dart';
import 'section_card.dart';

class _Contact {
  const _Contact(this.key, this.title, this.icon, this.hint, this.keyboard);
  final String key;
  final String title;
  final IconData icon;
  final String hint;
  final TextInputType keyboard;
}

class EmergencyContactsCard extends StatelessWidget {
  const EmergencyContactsCard({super.key});

  static const _contacts = [
    _Contact('security', 'Call Security', Icons.local_police,
        'Phone number', TextInputType.phone),
    _Contact('adviser', 'Call Adviser', Icons.person, 'Phone number',
        TextInputType.phone),
    _Contact('email', 'Email Support', Icons.email, 'Email address',
        TextInputType.emailAddress),
    _Contact('sms', 'Send SOS SMS', Icons.sms, 'Phone number',
        TextInputType.phone),
  ];

  Future<void> _edit(BuildContext context, _Contact c) async {
    final result = await showEditValueDialog(
      context,
      title: c.title,
      initial: AppState.instance.contacts[c.key] ?? '',
      hint: c.hint,
      keyboardType: c.keyboard,
    );
    if (result != null) {
      await AppState.instance.setContact(c.key, result);
    }
  }

  void _toast(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _activate(BuildContext context, _Contact c) async {
    final state = AppState.instance;
    final value = state.contacts[c.key] ?? '';
    if (value.isEmpty) {
      await _edit(context, c);
      return;
    }

    // Protected action: ask for fingerprint when the switch is on.
    if (state.fingerprintEnabled) {
      final ok = await AuthService.authenticate('Confirm it is you: ${c.title}');
      if (!context.mounted) return;
      if (!ok) {
        _toast(context, 'Authentication failed.');
        return;
      }
      await state.recordLogin();
    }

    final Uri uri;
    if (c.key == 'email') {
      uri = Uri.parse(
          'mailto:$value?subject=${Uri.encodeComponent('Support request')}');
    } else if (c.key == 'sms') {
      var body = 'SOS! I need help.';
      try {
        final p = await LocationService.getCurrentPosition();
        body += ' My location: https://www.google.com/maps/search/'
            '?api=1&query=${p.latitude},${p.longitude}';
      } catch (_) {}
      uri = Uri.parse('sms:$value?body=${Uri.encodeComponent(body)}');
    } else {
      uri = Uri.parse('tel:$value');
    }

    final launched = await launchUrl(uri);
    if (!launched && context.mounted) {
      _toast(context, 'No app found to handle this action.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      padding: const EdgeInsets.fromLTRB(20, 20, 12, 8),
      child: ListenableBuilder(
        listenable: AppState.instance,
        builder: (context, _) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.only(bottom: 12),
                child: Text('Emergency Contacts',
                    style: TextStyle(fontSize: 20)),
              ),
              for (final c in _contacts)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(c.icon, color: AppColors.subtext, size: 28),
                  title: Text(c.title, style: const TextStyle(fontSize: 18)),
                  subtitle: Text(
                    (AppState.instance.contacts[c.key] ?? '').isEmpty
                        ? 'Tap to set'
                        : AppState.instance.contacts[c.key]!,
                    style: const TextStyle(fontSize: 15),
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.edit),
                    onPressed: () => _edit(context, c),
                  ),
                  onTap: () => _activate(context, c),
                ),
            ],
          );
        },
      ),
    );
  }
}
