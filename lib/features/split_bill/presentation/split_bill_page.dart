import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/sample_bill.dart';
import '../domain/participant.dart';
import '../domain/split_calculator.dart';
import 'split_bill_cubit.dart';

class SplitBillPage extends StatelessWidget {
  const SplitBillPage({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => SplitBillCubit(sampleTotal, sampleParticipants),
    child: const SplitBillView(),
  );
}

class SplitBillView extends StatelessWidget {
  const SplitBillView({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<SplitBillCubit>().state;
    final owed = state.owed;
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Split bill')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Dinner bill', style: textTheme.titleMedium),
          Text(state.total.format(), style: textTheme.headlineMedium),
          const SizedBox(height: 16),
          SegmentedButton<SplitMode>(
            segments: [
              for (final mode in SplitMode.values)
                ButtonSegment(value: mode, label: Text(mode.label)),
            ],
            selected: {state.mode},
            onSelectionChanged: (selection) =>
                context.read<SplitBillCubit>().selectMode(selection.first),
          ),
          const SizedBox(height: 8),
          for (final person in state.people)
            _ParticipantRow(
              person: person,
              amount: owed[person.id]!.format(),
              showShares: state.mode == SplitMode.shares,
            ),
          const Divider(),
          Text(
            'Allocated ${state.allocated.format()} of ${state.total.format()}',
            key: const Key('allocated'),
            style: textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }
}

class _ParticipantRow extends StatelessWidget {
  const _ParticipantRow({
    required this.person,
    required this.amount,
    required this.showShares,
  });

  final Participant person;
  final String amount;
  final bool showShares;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<SplitBillCubit>();
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(person.name),
      subtitle: showShares
          ? Row(
              children: [
                IconButton(
                  key: Key('remove-${person.id}'),
                  tooltip: 'Remove a share from ${person.name}',
                  icon: const Icon(Icons.remove_circle_outline),
                  onPressed: person.shares > 1
                      ? () => cubit.removeShare(person.id)
                      : null,
                ),
                Text(
                  '${person.shares} ${person.shares == 1 ? 'share' : 'shares'}',
                ),
                IconButton(
                  key: Key('add-${person.id}'),
                  tooltip: 'Add a share to ${person.name}',
                  icon: const Icon(Icons.add_circle_outline),
                  onPressed: () => cubit.addShare(person.id),
                ),
              ],
            )
          : null,
      trailing: Text(amount, key: Key('owed-${person.id}')),
    );
  }
}
