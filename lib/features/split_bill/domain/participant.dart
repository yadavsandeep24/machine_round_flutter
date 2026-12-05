import 'package:equatable/equatable.dart';

/// AFTER (Dart 3.13): one header declares the fields, the const constructor,
/// a named parameter with a default, and the validation.
///
/// `factory fromJson(...)` uses the 3.13 concise constructor syntax: no need
/// to repeat the class name (`factory Participant.fromJson`).
class const Participant(
  final String id,
  final String name, {
  final int shares = 1,
}) extends Equatable {
  this : assert(shares > 0, 'A participant needs at least one share');

  factory fromJson(Map<String, Object?> json) => Participant(
    json['id']! as String,
    json['name']! as String,
    shares: (json['shares'] as int?) ?? 1,
  );

  Participant withShares(int value) => Participant(id, name, shares: value);

  @override
  List<Object?> get props => [id, name, shares];
}
