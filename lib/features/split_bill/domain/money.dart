import 'package:equatable/equatable.dart';

/// Money as integer paise. Never use double for currency.
///
/// Dart 3.13 primary constructor: the parameter list sits in the class
/// header. `final int paise` declares the field and the constructor in one
/// place. `const` goes before the class name, and the `this :` block adds an
/// initializer list (here an assert) without repeating the constructor.
class const Money(final int paise) extends Equatable {
  this : assert(paise >= 0, 'Money cannot be negative');

  static const zero = Money(0);

  Money operator +(Money other) => Money(paise + other.paise);

  /// ₹1,23,456.78 style (Indian digit grouping).
  String format() {
    final rupees = (paise ~/ 100).toString();
    final fraction = (paise % 100).toString().padLeft(2, '0');
    if (rupees.length <= 3) return '₹$rupees.$fraction';
    final head = rupees.substring(0, rupees.length - 3);
    final tail = rupees.substring(rupees.length - 3);
    final pairs = <String>[];
    for (var end = head.length; end > 0; end -= 2) {
      pairs.insert(0, head.substring(end - 2 < 0 ? 0 : end - 2, end));
    }
    return '₹${pairs.join(',')},$tail.$fraction';
  }

  @override
  List<Object?> get props => [paise];

  @override
  String toString() => format();
}
