import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../core/l10n/arabic.dart';
import '../../core/l10n/digits.dart';
import '../../core/state/app_state.dart';

/// One point on the recovery timeline: how long after the last cigarette it
/// happens, and what happens.
class RecoveryPoint {
  const RecoveryPoint(this.en, this.ar, this.after);

  final String en;
  final String ar;
  final Duration after;

  String text(bool arabic) => arabic ? ar : en;
}

/// The timeline is fixed and public: the times come from the NHS and the CDC
/// stopping-smoking pages, not from us. What the app does is place the person
/// on it.
const List<RecoveryPoint> recoveryPoints = [
  RecoveryPoint('Pulse and blood pressure settle back to normal', 'النبض وضغط الدم يعودان إلى طبيعتهما', Duration(minutes: 20)),
  RecoveryPoint('Carbon monoxide in the blood halves', 'أول أكسيد الكربون في الدم ينخفض للنصف', Duration(hours: 8)),
  RecoveryPoint('Carbon monoxide is near normal and oxygen is back up', 'أول أكسيد الكربون يقترب من الطبيعي والأكسجين يعود', Duration(hours: 12)),
  RecoveryPoint('The heart attack risk starts to fall', 'خطر الجلطة القلبية يبدأ بالانخفاض', Duration(hours: 24)),
  RecoveryPoint('Nerve endings regrow: taste and smell improve', 'النهايات العصبية تنمو: الذوق والشم يتحسنان', Duration(hours: 48)),
  RecoveryPoint('Nicotine is out of the body and breathing feels easier', 'النيكوتين يخرج من الجسم والتنفس يصبح أسهل', Duration(hours: 72)),
  RecoveryPoint('Circulation improves and exercise gets easier', 'الدوران يتحسن والتمرين يصبح أسهل', Duration(days: 14)),
  RecoveryPoint('Coughing and shortness of breath decrease', 'الكحة وضيق النفس يقلان', Duration(days: 30)),
  RecoveryPoint('Lung function gains up to a tenth', 'وظائف الرئة تتحسن حتى العُشر', Duration(days: 90)),
  RecoveryPoint('The risk of heart disease is about half that of a smoker', 'خطر أمراض القلب نحو نصف ما هو للمدخن', Duration(days: 365)),
  RecoveryPoint('Stroke risk approaches that of someone who never smoked', 'خطر الجلطة يقترب من غير المدخن', Duration(days: 365 * 5)),
  RecoveryPoint('Lung cancer death risk is about half that of a smoker', 'خطر الوفاة بسرطان الرئة نحو النصف', Duration(days: 365 * 10)),
];

/// Where a person is on the timeline. Pure so it can be tested without a
/// screen, and so the app never ticks a milestone that has not happened.
List<bool> reached(List<RecoveryPoint> points, Duration elapsed) =>
    [for (final p in points) elapsed >= p.after];

Duration? timeToNext(List<RecoveryPoint> points, Duration elapsed) {
  for (final p in points) {
    if (elapsed < p.after) return p.after - elapsed;
  }
  return null;
}

/// The smoke-free counter and the recovery timeline: days since the first
/// clean entry, money kept, the points already passed and how long to the next
/// one, plus a timer for riding out a craving. Only this app has it.
class SignatureSection extends StatelessWidget {
  const SignatureSection({super.key, required this.state});

  final AppState state;

  String _duration(Duration d, bool arabic) {
    if (d.inDays >= 365 && d.inDays % 365 == 0) {
      final years = d.inDays ~/ 365;
      return countWithUnit(
        years,
        arabic ? 'ar' : 'en',
        one: 'سنة واحدة',
        two: 'سنتان',
        few: 'سنوات',
        many: 'سنة',
        singular: 'year',
        plural: 'years',
      );
    }
    if (d.inDays >= 1) {
      final days = d.inDays;
      return countWithUnit(
        days,
        arabic ? 'ar' : 'en',
        one: 'يوم واحد',
        two: 'يومان',
        few: 'أيام',
        many: 'يومًا',
        singular: 'day',
        plural: 'days',
      );
    }
    if (d.inHours >= 1) {
      return countWithUnit(
        d.inHours,
        arabic ? 'ar' : 'en',
        one: 'ساعة واحدة',
        two: 'ساعتان',
        few: 'ساعات',
        many: 'ساعة',
        singular: 'hour',
        plural: 'hours',
      );
    }
    return countWithUnit(
      d.inMinutes,
      arabic ? 'ar' : 'en',
      one: 'دقيقة واحدة',
      two: 'دقيقتان',
      few: 'دقائق',
      many: 'دقيقة',
      singular: 'minute',
      plural: 'minutes',
    );
  }

  void _craving(BuildContext context, bool arabic) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => CravingSheet(arabic: arabic),
    );
  }

  @override
  Widget build(BuildContext context) {
    final lang = state.lang;
    final arabic = lang == 'ar';
    final entries = state.displayEntries;
    final clean = entries
        .where((e) => ((e.values['cigarettes'] as num?)?.toInt() ?? 1) == 0)
        .toList();
    final lastSmoked =
        entries.where((e) => ((e.values['cigarettes'] as num?)?.toInt() ?? 0) > 0);
    final days = clean.length;
    final money = entries.fold<double>(
        0, (sum, e) => sum + ((e.values['saved'] as num?)?.toDouble() ?? 0));
    final scheme = Theme.of(context).colorScheme;

    // The clock starts at the first clean day, not at install: a person who
    // logs a cigarette today should not keep a milestone they lost.
    DateTime? start;
    if (clean.isNotEmpty) start = clean.last.date;
    if (lastSmoked.isNotEmpty) {
      final smokedAt = lastSmoked.first.date;
      if (start == null || smokedAt.isAfter(start)) start = smokedAt;
    }
    final elapsed = start == null
        ? Duration.zero
        : DateTime.now().difference(start);
    final passed = reached(recoveryPoints, elapsed);
    final next = timeToNext(recoveryPoints, elapsed);
    final nextIndex = passed.where((p) => p).length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(arabic ? 'أيام بلا تدخين' : 'Smoke-free days',
            style: Theme.of(context).textTheme.titleMedium),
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
                '${countWithUnit(days, lang, one: 'يوم واحد', two: 'يومان', few: 'أيام', many: 'يومًا', singular: 'day', plural: 'days')} · ${arabic ? 'وفرت' : 'saved'} ${lat(money.round())}',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ),
          ],
        ),
        if (lastSmoked.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              arabic
                  ? 'آخر يوم سجّلت فيه سيجارة: ${latDate(lastSmoked.first.date)}'
                  : 'Last day with a cigarette logged: ${latDate(lastSmoked.first.date)}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
        const SizedBox(height: 12),
        if (start != null)
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              color: scheme.primaryContainer.withValues(alpha: 0.45),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  nextIndex >= recoveryPoints.length
                      ? (arabic
                          ? 'تجاوزت كل نقاط التعافي في هذه القائمة'
                          : 'You are past every point on this list')
                      : (arabic
                          ? 'النقطة التالية: ${recoveryPoints[nextIndex].text(true)}'
                          : 'Next: ${recoveryPoints[nextIndex].text(false)}'),
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 6),
                LinearProgressIndicator(
                  value: (nextIndex / recoveryPoints.length).clamp(0.0, 1.0),
                  minHeight: 6,
                ),
                const SizedBox(height: 6),
                Text(
                  next == null
                      ? (arabic
                          ? 'الرحلة تستمر: الفائدة لا تتوقف عند آخر نقطة.'
                          : 'The journey goes on: the benefit does not stop at the last point.')
                      : (arabic
                          ? 'باقٍ ${_duration(next, true)}'
                          : '${_duration(next, false)} to go'),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        const SizedBox(height: 12),
        for (var i = 0; i < recoveryPoints.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  passed[i] ? Icons.check_circle : Icons.radio_button_unchecked,
                  size: 18,
                  color: passed[i] ? scheme.primary : scheme.outline,
                ),
                const SizedBox(width: 8),
                SizedBox(
                  width: 64,
                  child: Text(
                    _duration(recoveryPoints[i].after, arabic),
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                      color: passed[i] ? null : scheme.outline,
                    ),
                  ),
                ),
                Expanded(
                  child: Text(
                    recoveryPoints[i].text(arabic),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: passed[i] ? null : scheme.outline,
                        ),
                  ),
                ),
              ],
            ),
          ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: () => _craving(context, arabic),
          icon: const Icon(Icons.timer_outlined),
          label: Text(arabic ? 'عندي رغبة الآن' : 'I have a craving now'),
        ),
        const SizedBox(height: 4),
        Text(
          arabic
              ? 'الرغبة تمر عادة في دقائق. اضغط الزر وامشِ معها ثلاث دقائق بدل أن تقاومها في رأسك.'
              : 'A craving usually passes in minutes. Press the button and ride out three of them instead of arguing with it.',
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}

/// Three minutes with the four things that work: delay, breathe, drink water,
/// move. The timer is the point; the words are only there to fill the wait.
class CravingSheet extends StatefulWidget {
  const CravingSheet({super.key, required this.arabic});

  final bool arabic;

  @override
  State<CravingSheet> createState() => CravingSheetState();
}

class CravingSheetState extends State<CravingSheet> {
  static const _total = 180;
  int _left = _total;
  Timer? _timer;
  bool _running = false;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _toggle() {
    if (_running) {
      _timer?.cancel();
      setState(() => _running = false);
      return;
    }
    if (_left == 0) setState(() => _left = _total);
    setState(() => _running = true);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      if (_left > 1) {
        setState(() => _left--);
      } else {
        t.cancel();
        setState(() {
          _left = 0;
          _running = false;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final ar = widget.arabic;
    final scheme = Theme.of(context).colorScheme;
    final minutes = (_left ~/ 60).toString().padLeft(2, '0');
    final seconds = (_left % 60).toString().padLeft(2, '0');
    final steps = ar
        ? [
            ['أخّر', 'لا تقرر الآن. الرغبة ليست أمراً، هي موجة.'],
            ['تنفّس', 'شهيق أربع ثوانٍ، حبس أربع، زفير أربع. كرر.'],
            ['اشرب ماء', 'كوب ماء ببطء، لا رشفة واحدة.'],
            ['تحرّك', 'قف وامشِ في الغرفة. تغيير المكان يقطع التسلسل.'],
          ]
        : [
            ['Delay', 'Do not decide now. A craving is a wave, not an order.'],
            ['Breathe', 'In for four, hold four, out for four. Repeat.'],
            ['Drink water', 'A glass of water slowly, not one sip.'],
            ['Move', 'Stand up and walk the room. Changing place breaks the chain.'],
          ];

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 20, 20, 20 + MediaQuery.of(context).viewInsets.bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(ar ? 'ثلاث دقائق' : 'Three minutes',
              style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          Text(
            '$minutes:$seconds',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.displayMedium?.copyWith(
                  fontFeatures: const [FontFeature.tabularFigures()],
                  color: scheme.primary,
                ),
          ),
          LinearProgressIndicator(value: 1 - _left / _total, minHeight: 6),
          const SizedBox(height: 14),
          for (final step in steps)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.circle, size: 8, color: scheme.primary),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text.rich(
                      TextSpan(children: [
                        TextSpan(
                          text: '${step[0]}. ',
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                        TextSpan(text: step[1]),
                      ]),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 8),
          FilledButton(
            onPressed: _toggle,
            child: Text(_running
                ? (ar ? 'إيقاف مؤقت' : 'Pause')
                : (_left == 0
                    ? (ar ? 'انتهت، أحسنت' : 'Done, well ridden')
                    : (_left == _total
                        ? (ar ? 'ابدأ' : 'Start')
                        : (ar ? 'أكمل' : 'Resume')))),
          ),
          const SizedBox(height: 6),
          Text(
            ar
                ? 'إن كانت الرغبة تتكرر كل ساعة، أو تصحبها أعراض انسحاب شديدة، فاسأل طبيبك عن دعم إضافي.'
                : 'If the cravings come every hour, or come with heavy withdrawal, ask your doctor about extra support.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}
