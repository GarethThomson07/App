import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/services/providers.dart';

class LeaderboardsScreen extends ConsumerWidget {
  const LeaderboardsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final fs = ref.watch(firestoreServiceProvider);

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Leaderboards'),
          bottom: const TabBar(tabs: [Tab(text: 'Breeding'), Tab(text: 'Plants'), Tab(text: 'Overall')]),
        ),
        body: TabBarView(
          children: [
            _LeaderboardList(queryType: 'breeding', field: 'breederPoints', fs: fs),
            _LeaderboardList(queryType: 'plant', field: 'plantPoints', fs: fs),
            _LeaderboardList(queryType: 'overall', field: 'totalPoints', fs: fs),
          ],
        ),
      ),
    );
  }
}

class _LeaderboardList extends StatelessWidget {
  const _LeaderboardList({required this.queryType, required this.field, required this.fs});

  final String queryType;
  final String field;
  final dynamic fs;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: fs.leaderboardQuery(queryType).snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        final docs = snapshot.data?.docs ?? [];
        return ListView.builder(
          itemCount: docs.length,
          itemBuilder: (context, index) {
            final d = docs[index].data();
            return ListTile(
              leading: CircleAvatar(child: Text('${index + 1}')),
              title: Text((d['displayName'] as String?) ?? 'Unknown'),
              trailing: Text('${d[field] ?? 0} pts'),
            );
          },
        );
      },
    );
  }
}
