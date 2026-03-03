import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../config/app_config.dart';
import '../../core/services/providers.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final fs = ref.watch(firestoreServiceProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Announcements'),
        actions: [
          StreamBuilder(
            stream: fs.watchMyProfile(),
            builder: (context, snapshot) {
              final isAdmin = snapshot.data?.isAdmin ?? false;
              if (!isAdmin) return const SizedBox.shrink();
              return IconButton(onPressed: () => context.push('/admin'), icon: const Icon(Icons.admin_panel_settings));
            },
          ),
          IconButton(
            onPressed: () => ref.read(authServiceProvider).signOut(),
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: StreamBuilder(
        stream: fs.watchAnnouncements(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final docs = snapshot.data?.docs ?? [];
          if (docs.isEmpty) {
            return Center(child: Text('Welcome to ${AppConfig.clubName}. No announcements yet.'));
          }
          return ListView.builder(
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final a = docs[index].data();
              final pinned = a['pinned'] == true;
              return ListTile(
                leading: Icon(pinned ? Icons.push_pin : Icons.campaign_outlined),
                title: Text((a['title'] as String?) ?? ''),
                subtitle: Text((a['body'] as String?) ?? ''),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.go('/submit-claim'),
        icon: const Icon(Icons.add),
        label: const Text('Submit claim'),
      ),
    );
  }
}
