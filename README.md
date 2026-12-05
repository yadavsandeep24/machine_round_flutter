# Latest feature: Primary constructors (Flutter / Dart, Dart 3.13, 12 Aug 2026)

## What's new

Dart 3.13 made **primary constructors** stable. You write the constructor's parameter list in the class header. A parameter marked `final` or `var` declares a field too. So a data class with three fields is one header line instead of fields + constructor + `this.x` repeated.

Related pieces that ship with it:

- `const` goes before the class name: `class const Money(final int paise)`.
- A `this : ...` block in the body adds an initializer list (asserts, `super(...)` calls) and/or a constructor body.
- Enums can use the header form too: `enum SplitMode(final String label) { ... }`.
- Concise in-body constructors: `factory fromJson(...)` and `new(...)` without repeating the class name.
- A class with an empty body can end with `;`.
- New lints with fixes: `use_declaring_parameters`, `unnecessary_type_name_in_constructor`, `empty_container_bodies`, and more.

Dart 3.12 shipped the feature as an experimental preview (it needed `--enable-experiment=primary-constructors`). Dart 3.12 also made private named parameters stable (`{required this._name}`).

Sources:

- [Announcing Dart 3.13](https://dart.dev/blog/announcing-dart-3-13) (dart.dev blog, 12 Aug 2026)
- [Primary constructors](https://dart.dev/language/primary-constructors) (Dart language docs, updated 1 Dec 2026)
- [Constructors: concise `new` / `factory` syntax](https://dart.dev/language/constructors) (Dart language docs)
- [Announcing Dart 3.12](https://dart.dev/blog/announcing-dart-3-12) (dart.dev blog, 20 May 2026: preview and private named parameters)

## Why it matters

Bloc apps have many small immutable classes: states, events, domain models. Each field used to be written three times: the field, `this.field` in the constructor, and the `props` list. That is boilerplate, and it is easy to add a field and forget the constructor.

Use primary constructors for value-like classes: models, Bloc states and events, small services with injected dependencies, enums with fields.

Do not force it when:

- The class needs several generative constructors. A class with a primary constructor can only add factory or redirecting constructors.
- A field must be `late` or `external`. Declare those in the body.
- The constructor needs heavy logic. A normal constructor in the body is easier to read.
- The package must support language versions below 3.13.

## Before vs after

```dart
// Before (Dart 3.12 and older)
class LegacyParticipant extends Equatable {
  const LegacyParticipant(this.id, this.name, {this.shares = 1})
    : assert(shares > 0);

  factory LegacyParticipant.fromJson(Map<String, Object?> json) => ...;

  final String id;
  final String name;
  final int shares;

  @override
  List<Object?> get props => [id, name, shares];
}

// After (Dart 3.13)
class const Participant(
  final String id,
  final String name, {
  final int shares = 1,
}) extends Equatable {
  this : assert(shares > 0);

  factory fromJson(Map<String, Object?> json) => ...;

  @override
  List<Object?> get props => [id, name, shares];
}
```

A Cubit whose constructor arguments are only needed to build the first state:

```dart
// Before
class SplitBillCubit extends Cubit<SplitState> {
  SplitBillCubit(Money total, List<Participant> people)
    : super(SplitState(total: total, people: people));
}

// After: plain parameters (no final/var) create no fields
class SplitBillCubit(Money total, List<Participant> people)
    extends Cubit<SplitState> {
  this : super(SplitState(total: total, people: people));
}
```

## How this branch uses it

The home route is a **split bill** screen: a ₹4,999.00 bill split equally or by shares, with exact paise.

- `lib/features/split_bill/domain/money.dart`: `class const Money(final int paise)` with a `this :` assert and Indian digit grouping.
- `lib/features/split_bill/domain/participant.dart`: the new form, with a named default and a concise `factory fromJson`.
- `lib/features/split_bill/domain/legacy_participant.dart`: the same model written the old way, for comparison.
- `lib/features/split_bill/domain/split_calculator.dart`: `enum SplitMode(final String label)` and the largest-remainder split, so parts always add up to the total.
- `lib/features/split_bill/presentation/split_bill_cubit.dart`: `SplitState` with a primary constructor, and a Cubit that calls `super` from the `this :` block.
- `lib/features/split_bill/presentation/split_bill_page.dart`: mode toggle, share steppers, and an "Allocated X of Y" check.
- `test/features/split_bill/primary_constructor_test.dart`: old vs new give the same fields, defaults, `fromJson`, const canonicalisation and asserts; split maths.
- `test/features/split_bill/split_bill_cubit_test.dart`: initial state, mode switch, share changes, the one-share minimum.
- `test/features/split_bill/split_bill_page_test.dart`: widget tests for both modes and the steppers.

## Interview talking points

- "A primary constructor moves the parameter list into the class header. `final` or `var` on a parameter declares the field, so each field is written once."
- "Parameters without `final`/`var` do not create fields. I use that in the Cubit: the arguments only build the initial state in `this : super(...)`."
- "`const` goes before the class name. The rules are the same as a normal const constructor: all fields final, initializers must be constant."
- "It is a compile-time feature. The generated constructor is identical, so `const` canonicalisation, asserts and Equatable behave the same. My tests check old vs new side by side."
- "For money I still use integer paise and a largest-remainder split, so the parts always add up to the bill."
- "Migration is gradual: raise the SDK lower bound to 3.13, then use the IDE refactor 'Convert to primary constructor' or the `use_declaring_parameters` lint fix file by file."

Likely follow-ups:

- **Can I still have named constructors?** Yes, factory and redirecting ones (`factory fromJson(...)`). You cannot add a second non-redirecting generative constructor.
- **How is this different from records?** Records are anonymous and structural, with no methods or identity type. A primary-constructor class is a nominal type with methods, `extends`, and its own `==` (here via Equatable).
- **Does it replace freezed?** It removes the constructor and field boilerplate. It does not generate `copyWith`, `==`/`hashCode`, or JSON. You still need Equatable or code generation for those.

## Gotchas and compatibility

- Needs **language version 3.13** or higher. On 3.12 it is behind `--enable-experiment=primary-constructors`.
- `final` and `var` on parameters are now reserved for declaring parameters. On other parameters (functions, methods, in-body constructors) they are an error (`extraneous_modifier`). Run `dart fix`.
- `late` and `external` are not allowed on declaring parameters.
- A `const` primary constructor cannot have a `{ }` body block in `this`. Only an initializer list ending in `;`.
- Only one `this` block per class, with no `async` or `=>` body.
- The formatter style is tied to the language version, so raising the SDK bound can reformat files when you run `dart format`.

Changes made in this branch:

- `pubspec.yaml`: `environment.sdk` raised from `^3.8.1` to `^3.13.0`.
- Added `material_ui: ^1.12.0` and switched `package:flutter/material.dart` imports to `package:material_ui/material_ui.dart`. Flutter 3.47 deprecated the old import, and `flutter analyze` reports it on Flutter 3.50.
- Built and tested with Flutter 3.50.1 / Dart 3.14.0. The branch starts from the local `01-minimal`, which includes the Flutter 3.50 Android/Gradle and `pubspec.lock` upgrade commits.

## Run it

```bash
git checkout latest/2026-12-05-primary-constructors
flutter pub get
flutter analyze
flutter test
flutter run
```
