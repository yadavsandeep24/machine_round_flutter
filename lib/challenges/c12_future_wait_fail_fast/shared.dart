/// Three dashboard sections; the offers service is down.
Future<String> loadBalance() async => '₹12,450';
Future<String> loadOffers() async => throw Exception('offers service down');
Future<String> loadRecent() async => '3 new transactions';

/// One section's outcome: data or an error message.
sealed class Section {
  const Section(this.title);
  final String title;
}

final class SectionData extends Section {
  const SectionData(super.title, this.value);
  final String value;
}

final class SectionError extends Section {
  const SectionError(super.title, this.message);
  final String message;
}
