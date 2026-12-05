import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../domain/money.dart';
import '../domain/participant.dart';
import '../domain/split_calculator.dart';

/// Immutable state with a primary constructor. Named, required and defaulted
/// parameters work the same way they do in a normal constructor.
class const SplitState({
  required final Money total,
  required final List<Participant> people,
  final SplitMode mode = SplitMode.equal,
}) extends Equatable {
  Map<String, Money> get owed => splitBill(total, people, mode);

  /// Proof for the UI that rounding never loses or invents a paisa.
  Money get allocated => owed.values.fold(Money.zero, (a, b) => a + b);

  SplitState copyWith({List<Participant>? people, SplitMode? mode}) =>
      SplitState(
        total: total,
        people: people ?? this.people,
        mode: mode ?? this.mode,
      );

  @override
  List<Object?> get props => [total, people, mode];
}

/// `total` and `people` are plain (non-declaring) parameters: they create no
/// fields. They are only used in the `this :` initializer list to build the
/// initial state for `super`.
class SplitBillCubit(Money total, List<Participant> people)
    extends Cubit<SplitState> {
  this : super(SplitState(total: total, people: people));

  void selectMode(SplitMode mode) {
    if (mode != state.mode) emit(state.copyWith(mode: mode));
  }

  void addShare(String id) => _updateShares(id, 1);

  /// A person never drops below one share.
  void removeShare(String id) => _updateShares(id, -1);

  void _updateShares(String id, int delta) {
    final index = state.people.indexWhere((p) => p.id == id);
    if (index < 0) return;
    final person = state.people[index];
    final next = person.shares + delta;
    if (next < 1) return;
    final people = [...state.people]..[index] = person.withShares(next);
    emit(state.copyWith(people: people));
  }
}
