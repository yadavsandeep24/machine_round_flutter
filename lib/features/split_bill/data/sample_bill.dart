import '../domain/money.dart';
import '../domain/participant.dart';

/// ₹4,999.00 does not divide by 3, so the demo shows the rounding rule.
const sampleTotal = Money(499900);

const sampleParticipants = [
  Participant('asha', 'Asha', shares: 2),
  Participant('ben', 'Ben'),
  Participant('chen', 'Chen'),
];
