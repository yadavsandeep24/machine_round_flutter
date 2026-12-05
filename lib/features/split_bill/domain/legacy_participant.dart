import 'package:equatable/equatable.dart';

/// BEFORE (Dart 3.12 and older): the same model written the classic way.
/// Each field name appears three times (field, `this.x`, props) and the class
/// name appears in every constructor. Kept only for the before-vs-after test.
class LegacyParticipant extends Equatable {
  const LegacyParticipant(this.id, this.name, {this.shares = 1})
    : assert(shares > 0, 'A participant needs at least one share');

  factory LegacyParticipant.fromJson(Map<String, Object?> json) =>
      LegacyParticipant(
        json['id']! as String,
        json['name']! as String,
        shares: (json['shares'] as int?) ?? 1,
      );

  final String id;
  final String name;
  final int shares;

  @override
  List<Object?> get props => [id, name, shares];
}
