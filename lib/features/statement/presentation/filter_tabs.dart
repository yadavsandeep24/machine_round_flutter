import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

import 'statement_cubit.dart';

/// A custom segmented control that screen readers announce as a real tab bar.
///
/// Flutter 3.32 `Semantics(role: ...)`: the parent gets [SemanticsRole.tabBar], each
/// pill gets [SemanticsRole.tab]. In debug builds Flutter validates the tree: a tab
/// needs a selected state and a tap action, and a tab bar may only contain tabs.
class FilterTabs extends StatelessWidget {
  const FilterTabs({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final StatementFilter selected;
  final ValueChanged<StatementFilter> onSelected;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Semantics(
      key: const Key('filter-tab-bar'),
      role: SemanticsRole.tabBar,
      container: true,
      explicitChildNodes: true,
      child: Row(
        spacing: 8,
        children: [
          for (final filter in StatementFilter.values)
            Semantics(
              key: Key('filter-tab-${filter.name}'),
              role: SemanticsRole.tab,
              container: true,
              selected: filter == selected,
              label: filter.label,
              onTap: () => onSelected(filter),
              // ChoiceChip builds its own semantics node (a button with its own tap).
              // Left alone, the tap lands on a child node and the debug check fails with
              // "A tab must have a tap action". So the tab node owns label + tap.
              child: ExcludeSemantics(
                child: ChoiceChip(
                  label: Text(filter.label),
                  selected: filter == selected,
                  showCheckmark: false,
                  selectedColor: colors.primaryContainer,
                  onSelected: (_) => onSelected(filter),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
