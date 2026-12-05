import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'shared.dart';

/// FIX: `context.read` in callbacks (no subscription), `context.watch` /
/// `context.select` / `BlocBuilder` only in build, as LOW in the tree as
/// possible so a change rebuilds the smallest subtree.
class CounterFixed extends StatelessWidget {
  const CounterFixed({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => CounterCubit(),
    child: Builder(
      builder: (context) => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            BlocBuilder<CounterCubit, int>(builder: (_, count) => Text('Count: $count')),
            FilledButton(
              onPressed: () => context.read<CounterCubit>().increment(),
              child: const Text('+'),
            ),
          ],
        ),
      ),
    ),
  );
}
