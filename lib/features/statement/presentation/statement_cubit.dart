import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../domain/transaction.dart';

enum StatementFilter {
  all('All'),
  debits('Debits'),
  credits('Credits');

  const StatementFilter(this.label);
  final String label;

  bool accepts(Txn txn) => switch (this) {
    StatementFilter.all => true,
    StatementFilter.debits => txn.type == TxnType.debit,
    StatementFilter.credits => txn.type == TxnType.credit,
  };
}

class StatementState extends Equatable {
  const StatementState({required this.all, this.filter = StatementFilter.all});

  final List<Txn> all;
  final StatementFilter filter;

  List<Txn> get visible => all.where(filter.accepts).toList();

  /// Net movement of the visible rows: credits minus debits, in paise.
  int get netPaise => visible.fold(
    0,
    (sum, t) => sum + (t.type == TxnType.credit ? t.paise : -t.paise),
  );

  /// Read by screen readers through the status role, so keep it a full sentence.
  String get summary {
    final count = visible.length;
    final noun = switch (filter) {
      StatementFilter.all => count == 1 ? 'transaction' : 'transactions',
      StatementFilter.debits => count == 1 ? 'debit' : 'debits',
      StatementFilter.credits => count == 1 ? 'credit' : 'credits',
    };
    return '$count $noun, net ${formatInr(netPaise)}';
  }

  StatementState copyWith({StatementFilter? filter}) =>
      StatementState(all: all, filter: filter ?? this.filter);

  @override
  List<Object?> get props => [all, filter];
}

class StatementCubit extends Cubit<StatementState> {
  StatementCubit(List<Txn> transactions)
    : super(StatementState(all: transactions));

  void select(StatementFilter filter) {
    if (filter != state.filter) emit(state.copyWith(filter: filter));
  }
}
