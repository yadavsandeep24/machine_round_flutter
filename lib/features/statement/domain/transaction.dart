import 'package:equatable/equatable.dart';

enum TxnType { debit, credit }

class Txn extends Equatable {
  const Txn({
    required this.id,
    required this.date,
    required this.description,
    required this.paise,
    required this.type,
  });

  final String id;
  final DateTime date;
  final String description;

  /// Money as integer paise: never use double for currency.
  final int paise;
  final TxnType type;

  @override
  List<Object?> get props => [id, date, description, paise, type];
}

/// ₹1,23,456.78 style (Indian digit grouping), from paise.
String formatInr(int paise) {
  final rupees = (paise.abs() ~/ 100).toString();
  final fraction = (paise.abs() % 100).toString().padLeft(2, '0');
  final grouped = rupees.length <= 3
      ? rupees
      : '${_groupPairs(rupees.substring(0, rupees.length - 3))},${rupees.substring(rupees.length - 3)}';
  return '${paise < 0 ? '-' : ''}₹$grouped.$fraction';
}

String _groupPairs(String digits) {
  final buffer = StringBuffer();
  final head = digits.length % 2;
  if (head == 1) buffer.write(digits[0]);
  for (var i = head; i < digits.length; i += 2) {
    if (buffer.isNotEmpty) buffer.write(',');
    buffer.write(digits.substring(i, i + 2));
  }
  return buffer.toString();
}

const _months = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

String formatShortDate(DateTime date) =>
    '${date.day} ${_months[date.month - 1]}';
