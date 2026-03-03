import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../config/app_config.dart';
import '../../core/services/providers.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return const Scaffold(body: Center(child: Text('Not signed in')));
    final fs = ref.watch(firestoreServiceProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('My Profile')),
      body: StreamBuilder(
        stream: fs.watchMyProfile(),
        builder: (context, profileSnap) {
          if (profileSnap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final profile = profileSnap.data;
          if (profile == null) return const Center(child: Text('Please complete profile setup.'));

          return Column(
            children: [
              ListTile(title: Text(profile.displayName), subtitle: Text(profile.discordHandle ?? 'No Discord handle')),
              ListTile(title: const Text('Breeder points'), trailing: Text('${profile.breederPoints}')),
              ListTile(title: const Text('Plant points'), trailing: Text('${profile.plantPoints}')),
              ListTile(title: const Text('Total points'), trailing: Text('${profile.totalPoints}')),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Wrap(
                  spacing: 8,
                  children: profile.awards.map((a) => Chip(label: Text(a))).toList(),
                ),
              ),
              FilledButton.tonalIcon(
                onPressed: () async {
                  final uri = Uri.parse(AppConfig.discordInviteUrl);
                  await launchUrl(uri, mode: LaunchMode.externalApplication);
                },
                icon: const Icon(Icons.open_in_new),
                label: const Text('Join Discord'),
              ),
              const Divider(),
              const Padding(
                padding: EdgeInsets.all(8.0),
                child: Text('My claims'),
              ),
              Expanded(
                child: StreamBuilder(
                  stream: fs.watchMyClaims(uid),
                  builder: (context, claimsSnap) {
                    final claims = claimsSnap.data ?? [];
                    if (claims.isEmpty) return const Center(child: Text('No claims yet'));
                    return ListView.builder(
                      itemCount: claims.length,
                      itemBuilder: (context, index) {
                        final c = claims[index];
                        return ListTile(
                          title: Text('${c.type.toUpperCase()}: ${c.details['title'] ?? ''}'),
                          subtitle: Text('Requested ${c.requestedPoints} | ${c.status}'),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
