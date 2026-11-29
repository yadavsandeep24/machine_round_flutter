import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

import '../domain/transaction.dart';

/// A lightweight statement grid built from Rows (DataTable is heavy for a phone list).
///
/// Before Flutter 3.32 a screen reader saw this as loose text. With
/// `SemanticsRole.table / row / columnHeader / cell` it is announced as a table:
/// on the web it becomes role="table" etc., so users can move by row and column and
/// hear the header for each cell.
class StatementTable extends StatelessWidget {
  const StatementTable({super.key, required this.rows});

  final List<Txn> rows;

  static const _flex = [2, 5, 3];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      key: const Key('statement-table'),
      role: SemanticsRole.table,
      container: true,
      explicitChildNodes: true,
      child: Column(
        children: [
          _TableRow(
            key: const Key('statement-header'),
            cells: [
              for (final title in const ['Date', 'Description', 'Amount'])
                _Cell(
                  role: SemanticsRole.columnHeader,
                  child: Text(title, style: theme.textTheme.labelLarge),
                ),
            ],
          ),
          const Divider(height: 1),
          for (final txn in rows)
            _TableRow(
              key: Key('statement-row-${txn.id}'),
              cells: [
                _Cell(child: Text(formatShortDate(txn.date))),
                _Cell(child: Text(txn.description)),
                _Cell(
                  alignEnd: true,
                  child: Text(
                    '${txn.type == TxnType.credit ? '+' : '-'}${formatInr(txn.paise)}',
                    style: TextStyle(
                      color: txn.type == TxnType.credit
                          ? Colors.green.shade700
                          : null,
                    ),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _TableRow extends StatelessWidget {
  const _TableRow({super.key, required this.cells});

  final List<_Cell> cells;

  @override
  Widget build(BuildContext context) => Semantics(
    role: SemanticsRole.row,
    container: true,
    explicitChildNodes: true,
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          for (var i = 0; i < cells.length; i++)
            Expanded(flex: StatementTable._flex[i], child: cells[i]),
        ],
      ),
    ),
  );
}

class _Cell extends StatelessWidget {
  const _Cell({
    required this.child,
    this.role = SemanticsRole.cell,
    this.alignEnd = false,
  });

  final Widget child;
  final SemanticsRole role;
  final bool alignEnd;

  @override
  Widget build(BuildContext context) => Semantics(
    role: role,
    container: true,
    child: Align(
      alignment: alignEnd ? Alignment.centerRight : Alignment.centerLeft,
      child: child,
    ),
  );
}
