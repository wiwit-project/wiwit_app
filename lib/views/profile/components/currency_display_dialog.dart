import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../shared/providers/currency_display_provider.dart';
import '../../../shared/providers/user_profile_provider.dart';
import '../../../shared/utils/format_utils.dart';

/// Settings dialog to choose currency presentation
class CurrencyDisplayDialog extends ConsumerWidget {
  const CurrencyDisplayDialog({super.key});

  static const _exampleCents = 123450;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(currencyDisplayProvider).value;
    final base = ref.watch(baseCurrencyProvider);

    return SimpleDialog(
      title: const Text('Currency'),
      children: [
        RadioGroup<CurrencyDisplay>(
          groupValue: selected,
          onChanged: (picked) {
            if (picked == null) return;

            ref.read(currencyDisplayProvider.notifier).setDisplay(picked);
            Navigator.pop(context);
          },
          child: Column(
            mainAxisSize: .min,
            children: [
              for (final display in CurrencyDisplay.values)
                RadioListTile<CurrencyDisplay>(
                  value: display,
                  title: Text(display == .symbol ? 'Symbol' : 'Code'),
                  subtitle: base == null
                      ? null
                      : Text(
                          '${currencyPrefix(base, display)}'
                          '${formatAmount(_exampleCents)}',
                        ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
