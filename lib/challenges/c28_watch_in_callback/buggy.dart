import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'shared.dart';

/// BUG: tapping "+" throws "Tried to listen to a value exposed with provider,
/// from outside of the widget tree". `context.watch` subscribes the widget to
/// changes; that only makes sense while building, not inside a callback.
class CounterBuggy extends StatelessWidget {
  const CounterBuggy({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => CounterCubit(),
    child: Builder(
      builder: (context) => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Count: ${context.watch<CounterCubit>().state}'),
            FilledButton(
              onPressed: () => context.watch<CounterCubit>().increment(), // watch in a callback
              child: const Text('+'),
            ),
          ],
        ),
      ),
    ),
  );
}
