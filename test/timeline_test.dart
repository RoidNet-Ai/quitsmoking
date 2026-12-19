import 'package:flutter_test/flutter_test.dart';
import 'package:quitsmoking/features/signature/signature_section.dart';

void main() {
  test('the timeline ticks only the points that have happened', () {
    // A milestone shown as passed before it is reached is the app telling a
    // person their body has done something it has not.
    final atStart = reached(recoveryPoints, Duration.zero);
    expect(atStart.where((p) => p).length, 0);

    final atTwentyFiveMinutes = reached(recoveryPoints, const Duration(minutes: 25));
    expect(atTwentyFiveMinutes.first, isTrue);
    expect(atTwentyFiveMinutes[1], isFalse);

    final atNineHours = reached(recoveryPoints, const Duration(hours: 9));
    expect(atNineHours[0], isTrue);
    expect(atNineHours[1], isTrue);
    expect(atNineHours[2], isFalse);

    final atTenYears = reached(recoveryPoints, const Duration(days: 3650));
    expect(atTenYears.every((p) => p), isTrue);
  });

  test('the next point is the first one not yet reached', () {
    final next = timeToNext(recoveryPoints, const Duration(minutes: 25));
    expect(next, recoveryPoints[1].after - const Duration(minutes: 25));
    expect(timeToNext(recoveryPoints, const Duration(days: 3650)), isNull);
  });
}
