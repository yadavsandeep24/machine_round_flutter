# Latest feature: `SemanticsRole` — fine-grained semantics roles (Flutter, 3.32, 20 May 2025)

## What's new

Flutter 3.32 added a `role` parameter to `Semantics` and the `SemanticsRole` enum (in `dart:ui`, re-exported by `package:flutter/semantics.dart`).

A role tells assistive technology *what kind of thing* a node is, not only its label. Roles in this SDK include `tab`, `tabBar`, `tabPanel`, `table`, `row`, `columnHeader`, `cell`, `dialog`, `alertDialog`, `radioGroup`, `menu`, `list`, `listItem`, `status`, `alert`.

Two parts matter:
- **Platform mapping**: on the web, roles become ARIA roles (`role="tablist"`, `role="table"`, ...), so screen readers offer tab and table navigation.
- **Debug validation**: in debug builds Flutter checks the semantics tree against each role's rules and throws a `FlutterError` when they are broken (for example "A tab needs selected states", "A tab must have a tap action", "Children of Table must have the row role").

Framework widgets (`TabBar`, `DataTable`, dialogs, menus) now set roles themselves. Custom widgets must set them by hand, which is what this branch shows.

Sources:
- [What's new in Flutter 3.32](https://flutter.dev/blog/whats-new-in-flutter-3-32) — Flutter blog, 20 May 2025 (section "Introducing finely-grained semantics roles").
- [Flutter 3.32.0 release notes](https://docs.flutter.dev/release/release-notes/release-notes-3.32.0) — docs.flutter.dev, May 2025.
- [`SemanticsRole` API](https://api.flutter.dev/flutter/dart-ui/SemanticsRole.html) — api.flutter.dev.
- [Menu semantics roles migration](https://docs.flutter.dev/release/breaking-changes/menu-semantics-roles) — docs.flutter.dev.
- Checked locally: `packages/flutter/lib/src/semantics/semantics.dart` (`_DebugSemanticsRoleChecks`) in the Flutter 3.32.5 SDK on this machine.

This machine has Flutter 3.32.5 / Dart 3.8.1, so newer Flutter features are skipped until the SDK is upgraded.

## Why it matters

- FinTech apps are covered by accessibility law in many markets (for example the European Accessibility Act, in force since June 2025). Statements, filters and payment steps must be usable with a screen reader.
- Designers rarely want a stock `TabBar` or `DataTable`. Custom chips and grids look right but, before 3.32, a screen reader saw them as loose buttons and text. You faked it with labels like "Debits, tab, 2 of 3".
- Roles give real semantics, and the debug checks catch broken trees in widget tests, before a user does.
- Use it for: custom tab bars and segmented controls, custom tables/grids, custom dialogs, status lines that change after an action.
- Do not use it when a framework widget already fits (`TabBar`, `DataTable`, `AlertDialog` set roles for you), and do not add a role you cannot satisfy: the debug checks will fail.

## Before vs after

```dart
// Before: a fake "tab" built from labels and flags
Semantics(
  button: true,
  selected: isSelected,
  label: '${filter.label}, tab, ${index + 1} of 3',
  child: ChoiceChip(...),
)
// A grid of Rows: read as unrelated text, no row/column navigation.
```

```dart
// After (Flutter 3.32): real roles, validated in debug builds
Semantics(
  role: SemanticsRole.tabBar,
  container: true,
  explicitChildNodes: true,
  child: Row(children: [
    Semantics(
      role: SemanticsRole.tab,
      container: true,
      selected: isSelected,          // required by the tab role
      label: filter.label,
      onTap: () => onSelected(filter), // required by the tab role
      child: ExcludeSemantics(child: ChoiceChip(...)),
    ),
  ]),
)

Semantics(role: SemanticsRole.table, container: true, explicitChildNodes: true,
  child: Column(children: [
    Semantics(role: SemanticsRole.row, container: true, explicitChildNodes: true,
      child: Row(children: [Semantics(role: SemanticsRole.cell, container: true, child: Text('27 Nov')), ...])),
  ]))
```

## How this branch uses it

An account statement screen: filter chips (All / Debits / Credits), a status line ("3 debits, net -₹4,648.50") and a compact Date / Description / Amount grid.

- `lib/features/statement/presentation/filter_tabs.dart` — custom chips exposed as `tabBar` + `tab` roles; the tab node owns label and tap.
- `lib/features/statement/presentation/statement_table.dart` — a Row-based grid exposed as `table` / `row` / `columnHeader` / `cell`.
- `lib/features/statement/presentation/statement_page.dart` — wires the cubit; `status` role on the summary; `tabPanel` around the grid.
- `lib/features/statement/presentation/statement_cubit.dart` — filter state, visible rows, net total and the spoken summary.
- `lib/features/statement/domain/transaction.dart` — `Txn` (integer paise), Indian-grouping `formatInr`, short date.
- `lib/features/statement/data/sample_transactions.dart` — sample rows.
- `lib/core/router/app_router.dart` — home route is now the statement page.
- `test/features/statement/statement_page_test.dart` — reads the semantics tree: roles, selected state, tap action, table shape and cell labels; filtering; and a deliberately broken tab that the debug checks reject.
- `test/features/statement/statement_cubit_test.dart` — filtering, totals, summary text, `formatInr`.

## Interview talking points

- "Labels say *what it says*; roles say *what it is*. A custom chip row with `tabBar` and `tab` roles is announced and navigated as tabs."
- "Roles come with contracts. A tab needs a selected state and a tap action; a table may only contain rows; a row only cells or headers. Flutter checks this in debug and throws."
- "Those checks caught a real bug while I built this: `ChoiceChip` creates its own semantics node, so the tap action was on a child, not on the tab. Fix: the tab node owns `label` and `onTap`, and the chip is wrapped in `ExcludeSemantics`."
- "`container: true` creates the node; `explicitChildNodes: true` on table, row and tab bar keeps children as separate nodes instead of merging them into one label."
- "I test accessibility like behaviour: `ensureSemantics()`, then `tester.getSemantics(finder).getSemanticsData()` for role, flags and actions. No golden files needed."
- "Prefer framework widgets when they fit; they already set roles. Roles are for the custom design-system components every big app has."

**Likely follow-ups**

1. *Does this change TalkBack and VoiceOver on phones?* — The richest mapping in 3.32 is on the web (ARIA roles). On Android and iOS the existing flags (selected, button, header) still drive most announcements, so keep setting them. The debug validation helps on every platform.
2. *Why not just use `DataTable`?* — It is heavy for a phone list and hard to style. A Row-based grid with roles keeps the design and still gives table navigation.
3. *How would you stop regressions?* — Widget tests on the semantics tree (as here), `meetsGuideline(textContrastGuideline)` and tap-target guidelines, and running tests with semantics on so the role checks run in CI.

## Gotchas and compatibility

- **Versions**: Flutter 3.32+ (Dart 3.8+). This repo: Flutter 3.32.5, Dart 3.8.1.
- **Import**: `SemanticsRole` is not exported by `package:flutter/material.dart` in 3.32; add `import 'package:flutter/semantics.dart';`.
- **Checks run only in debug and only when semantics are on** (a screen reader is active, or `ensureSemantics()` in tests). Turn semantics on in widget tests or the checks never run.
- **`status` / `alert` must not also be a `liveRegion`**; the check rejects that combination.
- **Some roles have no checks yet** (`searchBox`, `form`, `progressBar`, ...); using them throws "Missing checks for role" in debug in this SDK. Stick to roles that are implemented.
- **Merging**: without `container: true` a `Semantics` widget merges into its parent and the role can be lost.
- **Dependency bumps in this branch**: none.

## Run it

```bash
git checkout latest/2026-11-29-semantics-role
flutter pub get
flutter analyze
flutter test
flutter run
```
