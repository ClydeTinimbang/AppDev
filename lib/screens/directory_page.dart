import 'package:flutter/material.dart';

import '../models/directory_user.dart';
import '../services/directory_service.dart';
import '../theme/app_theme.dart';
import '../widgets/section_card.dart';

class DirectoryPage extends StatefulWidget {
  const DirectoryPage({super.key});

  @override
  State<DirectoryPage> createState() => _DirectoryPageState();
}

class _DirectoryPageState extends State<DirectoryPage> {
  List<DirectoryUser> _users = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final users = await DirectoryService.fetchUsers();
      if (!mounted) return;
      setState(() => _users = users);
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = 'Could not load the directory.\n$e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Widget _chip(String text) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.blush, width: 1.5),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(text,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w500)),
      );

  @override
  Widget build(BuildContext context) {
    final companies = _users.map((u) => u.company).toSet().length;
    final emails = _users.map((u) => u.email).toSet().length;
    final contacts = _users.map((u) => u.phone).toSet().length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Online Directory'),
        actions: [
          IconButton(
            onPressed: _loading ? null : _load,
            icon: const Icon(Icons.sync),
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(_error!, textAlign: TextAlign.center),
                  ),
                )
              : ListView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                  children: [
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        _chip('Users: ${_users.length}'),
                        _chip('Companies: $companies'),
                        _chip('Emails: $emails'),
                        _chip('Contacts: $contacts'),
                      ],
                    ),
                    const SizedBox(height: 20),
                    for (final u in _users) ...[
                      SectionCard(
                        padding: const EdgeInsets.all(20),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CircleAvatar(
                              radius: 30,
                              backgroundColor: AppColors.blush,
                              child: Text('${u.id}',
                                  style: const TextStyle(
                                      fontSize: 24,
                                      color: AppColors.maroon)),
                            ),
                            const SizedBox(width: 20),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(u.name,
                                      style: const TextStyle(fontSize: 20)),
                                  const SizedBox(height: 6),
                                  Text('Email: ${u.email}',
                                      style: const TextStyle(
                                          fontSize: 16,
                                          color: AppColors.subtext)),
                                  Text('Phone: ${u.phone}',
                                      style: const TextStyle(
                                          fontSize: 16,
                                          color: AppColors.subtext)),
                                  Text('Company: ${u.company}',
                                      style: const TextStyle(
                                          fontSize: 16,
                                          color: AppColors.subtext)),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                  ],
                ),
    );
  }
}
