import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/sample_transactions.dart';
import '../domain/transaction.dart';
import 'filter_tabs.dart';
import 'statement_cubit.dart';
import 'statement_table.dart';

class StatementPage extends StatelessWidget {
  const StatementPage({super.key, this.transactions});

  final List<Txn>? transactions;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => StatementCubit(transactions ?? sampleTransactions),
    child: const _StatementView(),
  );
}

class _StatementView extends StatelessWidget {
  const _StatementView();

  @override
  Widget build(BuildContext context) {
    final state = context.watch<StatementCubit>().state;
    return Scaffold(
      appBar: AppBar(title: const Text('Statement')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          FilterTabs(
            selected: state.filter,
            onSelected: context.read<StatementCubit>().select,
          ),
          const SizedBox(height: 12),
          // SemanticsRole.status: advisory info that changes after a user action.
          // Do NOT also set liveRegion: Flutter's debug checks reject status + liveRegion.
          Semantics(
            key: const Key('statement-summary'),
            role: SemanticsRole.status,
            container: true,
            child: Text(
              state.summary,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          const SizedBox(height: 12),
          Semantics(
            key: const Key('statement-panel'),
            role: SemanticsRole.tabPanel,
            container: true,
            explicitChildNodes: true,
            child: state.visible.isEmpty
                ? const Padding(
                    padding: EdgeInsets.all(24),
                    child: Text('No transactions'),
                  )
                : StatementTable(rows: state.visible),
          ),
        ],
      ),
    );
  }
}
