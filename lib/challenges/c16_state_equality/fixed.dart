import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'shared.dart';

/// FIX: value equality (Equatable, records, or a hand-written ==/hashCode).
/// Cubit skips an emit equal to the current state, and BlocBuilder can also
/// use `buildWhen` for finer control.
class BalanceStateFixed extends Equatable {
  const BalanceStateFixed(this.paise);
  final int paise;
  @override
  List<Object?> get props => [paise];
}

class BalanceCubitFixed extends Cubit<BalanceStateFixed> {
  BalanceCubitFixed() : super(const BalanceStateFixed(0));
  void poll(int paiseFromServer) => emit(BalanceStateFixed(paiseFromServer));
}

class BalanceFixed extends StatelessWidget {
  const BalanceFixed({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => BalanceCubitFixed()..poll(1245000),
    child: Builder(
      builder: (context) => Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          BlocBuilder<BalanceCubitFixed, BalanceStateFixed>(
            builder: (_, s) {
              if (kDebugMode) BalanceRowCounter.builds++;
              return Text('Balance: ${s.paise / 100}');
            },
          ),
          FilledButton(
            onPressed: () => context.read<BalanceCubitFixed>().poll(1245000),
            child: const Text('Poll (same balance)'),
          ),
        ],
      ),
    ),
  );
}
