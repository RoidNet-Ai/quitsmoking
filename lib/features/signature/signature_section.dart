import 'package:material_ui/material_ui.dart';

import '../../core/l10n/digits.dart';
import '../../core/state/app_state.dart';

/// The smoke-free counter: days since the first clean entry, money kept, and
/// the health milestones already passed. Only this app has it.
class SignatureSection extends StatelessWidget {
  const SignatureSection({super.key, required this.state});

  final AppState state;

  @override
  Widget build(BuildContext context) {
    final lang = state.lang;
    final entries = state.displayEntries;
    final clean = entries.where((e) => ((e.values['cigarettes'] as num?)?.toInt() ?? 1) == 0).toList();
    final lastSmoked = entries.where((e) => ((e.values['cigarettes'] as num?)?.toInt() ?? 0) > 0);
    final days = clean.length;
    final money = entries.fold<double>(
        0, (sum, e) => sum + ((e.values['saved'] as num?)?.toDouble() ?? 0));
    final scheme = Theme.of(context).colorScheme;
    final milestones = <List<String>>[
      ['20 min', lang == 'ar' ? 'النبض والضغط يعودان لطبيعتهما' : 'Pulse and pressure normalise'],
      ['12 h', lang == 'ar' ? 'أول أكسيد الكربون يخرج من الدم' : 'Carbon monoxide clears'],
      ['48 h', lang == 'ar' ? 'الذوق والشم يبدآن بالعودة' : 'Taste and smell start returning'],
      ['2 w', lang == 'ar' ? 'الدوران يتحسن والمشي يصبح أسهل' : 'Circulation improves, walking easier'],
      ['1 y', lang == 'ar' ? 'خطر الجلطة القلبية ينخفض للنصف' : 'Heart attack risk halves'],
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          lang == 'ar' ? 'أيام بلا تدخين' : 'Smoke-free days',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              lat(days),
              style: Theme.of(context).textTheme.displaySmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: scheme.primary,
                  ),
            ),
            const SizedBox(width: 10),
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(
                '${lang == 'ar' ? 'يوم' : 'days'} · ${lang == 'ar' ? 'وفرت' : 'kept'} ${lat(money.round())}',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ),
          ],
        ),
        if (lastSmoked.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              lang == 'ar'
                  ? 'آخر يوم سجّلت فيه سيجارة: ${latDate(lastSmoked.first.date)}'
                  : 'Last day with a cigarette logged: ${latDate(lastSmoked.first.date)}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
        const SizedBox(height: 12),
        for (final milestone in milestones)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(
              children: [
                Icon(Icons.check_circle_outline, size: 18, color: scheme.primary),
                const SizedBox(width: 8),
                SizedBox(
                  width: 54,
                  child: Text(milestone[0],
                      style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12)),
                ),
                Expanded(
                  child: Text(milestone[1],
                      style: Theme.of(context).textTheme.bodySmall),
                ),
              ],
            ),
          ),
        const SizedBox(height: 6),
        Text(
          lang == 'ar'
              ? 'العدّاد يعتمد على تسجيلاتك، لا على وعد. سجّل يومك كل مساء.'
              : 'The counter runs on your log, not on a promise. Log every evening.',
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}
