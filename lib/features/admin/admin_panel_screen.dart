import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/models/claim.dart';
import '../../core/services/providers.dart';

class AdminPanelScreen extends ConsumerStatefulWidget {
  const AdminPanelScreen({super.key});

  @override
  ConsumerState<AdminPanelScreen> createState() => _AdminPanelScreenState();
}

class _AdminPanelScreenState extends ConsumerState<AdminPanelScreen> {
  String _filter = '';
  final _title = TextEditingController();
  final _body = TextEditingController();

  @override
  void dispose() {
    _title.dispose();
    _body.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final fs = ref.watch(firestoreServiceProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Admin Panel')),
      body: StreamBuilder(
        stream: fs.watchMyProfile(),
        builder: (context, profileSnap) {
          final isAdmin = profileSnap.data?.isAdmin ?? false;
          if (!isAdmin) return const Center(child: Text('Admins only'));
          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(8),
                child: Row(
                  children: [
                    const Text('Filter: '),
                    DropdownButton<String>(
                      value: _filter,
                      items: const [
                        DropdownMenuItem(value: '', child: Text('All')),
                        DropdownMenuItem(value: 'breeding', child: Text('Breeding')),
                        DropdownMenuItem(value: 'plant', child: Text('Plant')),
                      ],
                      onChanged: (v) => setState(() => _filter = v ?? ''),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: StreamBuilder<List<Claim>>(
                  stream: fs.watchPendingClaims(type: _filter.isEmpty ? null : _filter),
                  builder: (context, snapshot) {
                    final claims = snapshot.data ?? [];
                    if (claims.isEmpty) return const Center(child: Text('No pending claims'));
                    return ListView.builder(
                      itemCount: claims.length,
                      itemBuilder: (context, index) {
                        final claim = claims[index];
                        return ListTile(
                          title: Text('${claim.type}: ${claim.details['title'] ?? ''}'),
                          subtitle: Text('Requested ${claim.requestedPoints} | ${claim.proof['link'] ?? ''}'),
                          onTap: () => _showReviewDialog(context, claim),
                        );
                      },
                    );
                  },
                ),
              ),
              const Divider(),
              Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  children: [
                    const Text('Post announcement'),
                    TextField(controller: _title, decoration: const InputDecoration(labelText: 'Title')),
                    TextField(controller: _body, decoration: const InputDecoration(labelText: 'Body')),
                    FilledButton(
                      onPressed: () async {
                        final adminUid = FirebaseAuth.instance.currentUser!.uid;
                        await fs.postAnnouncement(title: _title.text.trim(), body: _body.text.trim(), adminUid: adminUid);
                        if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Posted')));
                      },
                      child: const Text('Post'),
                    ),
                  ],
                ),
              )
            ],
          );
        },
      ),
    );
  }

  Future<void> _showReviewDialog(BuildContext context, Claim claim) async {
    final finalPointsController = TextEditingController(text: claim.requestedPoints.toString());
    final reasonController = TextEditingController();

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Review ${claim.details['title'] ?? ''}'),
        content: SingleChildScrollView(
          child: Column(
            children: [
              Text('Type: ${claim.type}'),
              Text('Proof: ${claim.proof['link'] ?? '-'}'),
              TextField(controller: finalPointsController, decoration: const InputDecoration(labelText: 'Final points')),
              TextField(controller: reasonController, decoration: const InputDecoration(labelText: 'Reject reason')),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () async {
              final adminUid = FirebaseAuth.instance.currentUser!.uid;
              await ref.read(firestoreServiceProvider).rejectClaim(
                    claimId: claim.id,
                    adminUid: adminUid,
                    reason: reasonController.text.trim(),
                  );
              if (context.mounted) Navigator.pop(context);
            },
            child: const Text('Reject'),
          ),
          FilledButton(
            onPressed: () async {
              final adminUid = FirebaseAuth.instance.currentUser!.uid;
              final points = int.tryParse(finalPointsController.text.trim()) ?? 0;
              await ref.read(firestoreServiceProvider).approveClaim(claim: claim, adminUid: adminUid, finalPoints: points);
              if (context.mounted) Navigator.pop(context);
            },
            child: const Text('Approve'),
          ),
        ],
      ),
    );
  }
}
