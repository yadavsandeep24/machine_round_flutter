# Latest platform features

One branch per day shows a recent Flutter / Dart feature, built on `01-minimal`, with tests and an interview-ready README. Each branch's README explains what is new, why it matters, a before vs after, and talking points.

Note: this machine has Flutter 3.32.5 / Dart 3.8.1, so features that need a newer SDK are skipped until the SDK is upgraded.

| Date | Branch | Feature | Source |
|---|---|---|---|
| 2026-11-27 | `latest/2026-11-27-null-aware-elements` | Dart 3.8 null-aware collection elements (`?expr`) for API query parameters and optional widget children | [What's new in Dart](https://dart.dev/resources/whats-new) (Dart 3.8, 20 May 2025) |
| 2026-11-28 | `latest/2026-11-28-expansible-controller` | Flutter 3.32 `Expansible` + `ExpansibleController` (payments help accordion: deep link, expand/collapse all; replaces deprecated `ExpansionTileController`) | [Deprecated ExpansionTileController](https://docs.flutter.dev/release/breaking-changes/expansion-tile-controller) (Flutter 3.32, 20 May 2025) |
| 2026-11-29 | `latest/2026-11-29-semantics-role` | Flutter 3.32 `SemanticsRole` (custom statement screen: chips as `tabBar`/`tab`, Row grid as `table`/`row`/`columnHeader`/`cell`, `status` summary; tests read the semantics tree and the debug role checks) | [What's new in Flutter 3.32](https://flutter.dev/blog/whats-new-in-flutter-3-32) (20 May 2025) |
| 2026-12-05 | `latest/2026-12-05-primary-constructors` | Dart 3.13 primary constructors (split-bill screen: `class const Money(final int paise)`, enum header fields, `this :` asserts and `super(...)` in a Cubit, concise `factory fromJson`; classic model for comparison; SDK bound `^3.13.0`, `package:material_ui`) | [Announcing Dart 3.13](https://dart.dev/blog/announcing-dart-3-13) (12 Aug 2026); [Primary constructors](https://dart.dev/language/primary-constructors) |
