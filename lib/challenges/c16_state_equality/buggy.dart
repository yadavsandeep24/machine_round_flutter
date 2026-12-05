import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'shared.dart';

/// State WITHOUT value equality: two states with the same data are "different"
/// objects, so Bloc emits every time and BlocBuilder rebuilds every time.
class BalanceStateBuggy {
  const BalanceStateBuggy(this.paise);
  final int paise;
}

/// SLOW: "the balance card flickers / rebuilds every 5 seconds even though the
/// balance didn't change". Polling emits an equal-but-new state each time.
class BalanceCubitBuggy extends Cubit<BalanceStateBuggy> {
  BalanceCubitBuggy() : super(const BalanceStateBuggy(0));
  void poll(int paiseFromServer) => emit(BalanceStateBuggy(paiseFromServer));
}

class BalanceBuggy extends StatelessWidget {
  const BalanceBuggy({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => BalanceCubitBuggy()..poll(1245000),
    child: Builder(
      builder: (context) => Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          BlocBuilder<BalanceCubitBuggy, BalanceStateBuggy>(
            builder: (_, s) {
              if (kDebugMode) BalanceRowCounter.builds++;
              return Text('Balance: ${s.paise / 100}');
            },
          ),
          FilledButton(
            onPressed: () => context.read<BalanceCubitBuggy>().poll(1245000),
            child: const Text('Poll (same balance)'),
          ),
        ],
      ),
    ),
  );
}
