import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

import '../date_range_preset.dart';

typedef TransactionDateFilterResult = ({
  DateRangePreset? preset,
  bool isCustom,
});

class TransactionDateFilterSheet extends StatelessWidget {
  const TransactionDateFilterSheet({
    super.key,
    this.selectedPreset,
    this.hasCustomRange = false,
  });

  final DateRangePreset? selectedPreset;
  final bool hasCustomRange;

  static const _shape = RoundedRectangleBorder(
    borderRadius: BorderRadius.all(Radius.circular(12)),
  );
  static const _minimumSize = Size.fromHeight(44);

  void _pop(BuildContext context, TransactionDateFilterResult result) =>
      Navigator.pop(context, result);

  Widget _buildPreset(BuildContext context, DateRangePreset preset) {
    void onPressed() => _pop(context, (preset: preset, isCustom: false));
    if (preset == selectedPreset) {
      return FilledButton.tonalIcon(
        onPressed: onPressed,
        icon: const Icon(Icons.check, size: 18),
        label: Text(preset.label),
        style: FilledButton.styleFrom(shape: _shape, minimumSize: _minimumSize),
      );
    }
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        shape: _shape,
        minimumSize: _minimumSize,
        foregroundColor: Theme.of(context).colorScheme.onSurface,
        side: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
      ),
      child: Text(preset.label),
    );
  }

  @override
  Widget build(BuildContext context) {
    const presets = DateRangePreset.values;
    final hasFilter = selectedPreset != null || hasCustomRange;
    void pickCustom() => _pop(context, (preset: null, isCustom: true));

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        child: Column(
          mainAxisSize: .min,
          crossAxisAlignment: .stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Filter by date',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                const Gap(12),
                TextButton(
                  onPressed: hasFilter
                      ? () => _pop(context, (preset: null, isCustom: false))
                      : null,
                  child: const Text('Clear filter'),
                ),
              ],
            ),
            const Gap(16),
            for (var i = 0; i < presets.length; i += 2) ...[
              if (i > 0) const Gap(8),
              Row(
                children: [
                  Expanded(child: _buildPreset(context, presets[i])),
                  const Gap(8),
                  Expanded(
                    child: i + 1 < presets.length
                        ? _buildPreset(context, presets[i + 1])
                        : const SizedBox.shrink(),
                  ),
                ],
              ),
            ],
            const Gap(16),
            if (hasCustomRange)
              FilledButton.tonalIcon(
                onPressed: pickCustom,
                icon: const Icon(Icons.date_range),
                label: const Text('Custom range'),
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                ),
              )
            else
              OutlinedButton.icon(
                onPressed: pickCustom,
                icon: const Icon(Icons.date_range_outlined),
                label: const Text('Custom range'),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
