import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'theme_cubit.dart';

/// App bar action that opens the theme picker.
class ThemePickerButton extends StatelessWidget {
  const ThemePickerButton({super.key});

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: 'Theme colour',
    icon: const Icon(Icons.palette_outlined),
    onPressed: () => showThemePicker(context),
  );
}

Future<void> showThemePicker(BuildContext context) => showModalBottomSheet<void>(
  context: context,
  showDragHandle: true,
  isScrollControlled: true,
  // The sheet lives in a new route: hand it the same cubit instance.
  builder: (_) =>
      BlocProvider.value(value: context.read<ThemeCubit>(), child: const ThemePickerSheet()),
);

class ThemePickerSheet extends StatelessWidget {
  const ThemePickerSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<ThemeCubit>().state;
    final cubit = context.read<ThemeCubit>();
    final text = Theme.of(context).textTheme;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Theme', style: text.titleLarge),
            const SizedBox(height: 16),
            Text('Colour', style: text.titleSmall),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                for (final p in kThemePalette)
                  _Swatch(
                    palette: p,
                    selected: p.color.toARGB32() == settings.seed.toARGB32(),
                    onTap: () => cubit.selectSeed(p.color),
                  ),
              ],
            ),
            const SizedBox(height: 24),
            Text('Mode', style: text.titleSmall),
            const SizedBox(height: 12),
            SegmentedButton<ThemeMode>(
              segments: const [
                ButtonSegment(
                  value: ThemeMode.light,
                  icon: Icon(Icons.light_mode_outlined),
                  label: Text('Light'),
                ),
                ButtonSegment(
                  value: ThemeMode.dark,
                  icon: Icon(Icons.dark_mode_outlined),
                  label: Text('Dark'),
                ),
                ButtonSegment(
                  value: ThemeMode.system,
                  icon: Icon(Icons.settings_suggest_outlined),
                  label: Text('System'),
                ),
              ],
              selected: {settings.mode},
              onSelectionChanged: (s) => cubit.selectMode(s.first),
            ),
            const SizedBox(height: 24),
            Text('Preview', style: text.titleSmall),
            const SizedBox(height: 12),
            const _Preview(),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(onPressed: cubit.reset, child: const Text('Reset to default')),
            ),
          ],
        ),
      ),
    );
  }
}

class _Swatch extends StatelessWidget {
  const _Swatch({required this.palette, required this.selected, required this.onTap});

  final PaletteColor palette;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    // Check mark readable on both light and dark swatches.
    final onColor = ThemeData.estimateBrightnessForColor(palette.color) == Brightness.dark
        ? Colors.white
        : Colors.black;
    return Semantics(
      button: true,
      selected: selected,
      label: '${palette.name} theme colour',
      excludeSemantics: true,
      child: Tooltip(
        message: palette.name,
        child: InkResponse(
          onTap: onTap,
          radius: 28,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: palette.color,
              shape: BoxShape.circle,
              border: Border.all(
                color: selected ? scheme.onSurface : scheme.outlineVariant,
                width: selected ? 3 : 1,
              ),
            ),
            child: selected ? Icon(Icons.check, color: onColor, size: 22) : null,
          ),
        ),
      ),
    );
  }
}

/// A few themed components so the user sees the result before closing.
class _Preview extends StatelessWidget {
  const _Preview();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Wrap(
          spacing: 12,
          runSpacing: 12,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            FilledButton(onPressed: () {}, child: const Text('Filled')),
            OutlinedButton(onPressed: () {}, child: const Text('Outlined')),
            const Chip(label: Text('Chip')),
            Icon(Icons.favorite, color: scheme.primary),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: scheme.primaryContainer,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text('Container', style: TextStyle(color: scheme.onPrimaryContainer)),
            ),
          ],
        ),
      ),
    );
  }
}
