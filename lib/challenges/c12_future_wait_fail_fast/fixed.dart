import 'package:flutter/material.dart';

import 'shared.dart';

/// FIX: make each section independent. Turn every future into a result that
/// cannot throw, then wait for all of them; each section shows its own data
/// or its own error (with its own Retry in a real app).
Future<Section> _section(String title, Future<String> Function() load) async {
  try {
    return SectionData(title, await load());
  } catch (_) {
    return SectionError(title, 'Could not load $title');
  }
}

Future<List<Section>> loadDashboardFixed() => Future.wait([
  _section('Balance', loadBalance),
  _section('Offers', loadOffers),
  _section('Recent', loadRecent),
]);

class DashboardFixed extends StatefulWidget {
  const DashboardFixed({super.key});

  @override
  State<DashboardFixed> createState() => _DashboardFixedState();
}

class _DashboardFixedState extends State<DashboardFixed> {
  late final Future<List<Section>> _future = loadDashboardFixed();

  @override
  Widget build(BuildContext context) => FutureBuilder<List<Section>>(
    future: _future,
    builder: (_, s) {
      if (!s.hasData) return const Center(child: CircularProgressIndicator());
      return ListView(
        children: [
          for (final x in s.data!)
            switch (x) {
              SectionData(:final title, :final value) => ListTile(
                title: Text(title),
                subtitle: Text(value),
              ),
              SectionError(:final title, :final message) => ListTile(
                title: Text(title),
                subtitle: Text(message, style: const TextStyle(color: Colors.red)),
              ),
            },
        ],
      );
    },
  );
}
