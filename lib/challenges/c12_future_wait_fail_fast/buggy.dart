import 'package:flutter/material.dart';

import 'shared.dart';

/// BUG: "the whole home screen is an error page when one widget fails".
/// `Future.wait` fails as soon as ONE future fails, so the balance and recent
/// transactions that loaded fine are thrown away.
Future<List<Section>> loadDashboardBuggy() async {
  final results = await Future.wait([loadBalance(), loadOffers(), loadRecent()]);
  return [
    SectionData('Balance', results[0]),
    SectionData('Offers', results[1]),
    SectionData('Recent', results[2]),
  ];
}

class DashboardBuggy extends StatelessWidget {
  const DashboardBuggy({super.key});

  @override
  Widget build(BuildContext context) => const _DashboardView(load: loadDashboardBuggy);
}

class _DashboardView extends StatefulWidget {
  const _DashboardView({required this.load});
  final Future<List<Section>> Function() load;

  @override
  State<_DashboardView> createState() => _DashboardViewState();
}

class _DashboardViewState extends State<_DashboardView> {
  late final Future<List<Section>> _future = widget.load();

  @override
  Widget build(BuildContext context) => FutureBuilder<List<Section>>(
    future: _future,
    builder: (_, s) {
      if (s.hasError) return const Center(child: Text('Error: could not load the dashboard'));
      if (!s.hasData) return const Center(child: CircularProgressIndicator());
      return ListView(children: [for (final x in s.data!) ListTile(title: Text(x.title))]);
    },
  );
}
