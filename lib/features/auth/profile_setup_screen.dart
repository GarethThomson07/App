import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/services/providers.dart';

class ProfileSetupScreen extends ConsumerStatefulWidget {
  const ProfileSetupScreen({super.key});

  @override
  ConsumerState<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends ConsumerState<ProfileSetupScreen> {
  final _displayName = TextEditingController();
  final _discordHandle = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _displayName.dispose();
    _discordHandle.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    if (_displayName.text.trim().isEmpty) return;
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    setState(() => _loading = true);
    try {
      await ref.read(firestoreServiceProvider).createMemberProfile(
            uid: uid,
            displayName: _displayName.text.trim(),
            discordHandle: _discordHandle.text.trim().isEmpty ? null : _discordHandle.text.trim(),
          );
      if (mounted) context.go('/');
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Could not save profile: $e')));
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Complete profile')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(controller: _displayName, decoration: const InputDecoration(labelText: 'Display name')),
            TextField(controller: _discordHandle, decoration: const InputDecoration(labelText: 'Discord handle (optional)')),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _loading ? null : _saveProfile,
              child: Text(_loading ? 'Saving...' : 'Save profile'),
            ),
          ],
        ),
      ),
    );
  }
}
