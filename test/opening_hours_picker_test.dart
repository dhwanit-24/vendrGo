import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vendr_go/core/theme/app_theme.dart';
import 'package:vendr_go/shared/widgets/opening_hours_picker.dart';

void main() {
  group('parseOpeningHours', () {
    test('reads the formats stored in the database', () {
      expect(
        parseOpeningHours('9:00 AM – 10:30 PM'),
        (
          const TimeOfDay(hour: 9, minute: 0),
          const TimeOfDay(hour: 22, minute: 30),
        ),
      );
      expect(
        parseOpeningHours('11:00 AM - 9:00 PM'),
        (
          const TimeOfDay(hour: 11, minute: 0),
          const TimeOfDay(hour: 21, minute: 0),
        ),
      );
      expect(
        parseOpeningHours('12:00 am – 12:15 pm'),
        (
          const TimeOfDay(hour: 0, minute: 0),
          const TimeOfDay(hour: 12, minute: 15),
        ),
      );
      expect(
        parseOpeningHours('07:00 – 21:00'),
        (
          const TimeOfDay(hour: 7, minute: 0),
          const TimeOfDay(hour: 21, minute: 0),
        ),
      );
    });

    test('returns null for text without two valid times', () {
      expect(parseOpeningHours(null), isNull);
      expect(parseOpeningHours(''), isNull);
      expect(parseOpeningHours('Evenings'), isNull);
      expect(parseOpeningHours('9:00 AM'), isNull);
      expect(parseOpeningHours('13:00 PM – 9:00 PM'), isNull);
    });

    test('formats back to the same 12-hour text', () {
      expect(
        formatOpeningHours(
          const TimeOfDay(hour: 0, minute: 5),
          const TimeOfDay(hour: 22, minute: 0),
        ),
        '12:05 AM – 10:00 PM',
      );
    });
  });

  testWidgets('sheet walks Opens then Closes and returns the hours', (
    tester,
  ) async {
    String? result = 'not set';

    await tester.pumpWidget(
      MaterialApp(
        theme: VendrgoTheme.light(),
        home: Builder(
          builder: (context) => ElevatedButton(
            onPressed: () async {
              result = await showOpeningHoursPicker(
                context,
                initial: '8:00 AM – 3:00 PM',
              );
            },
            child: const Text('Pick'),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Pick'));
    await tester.pumpAndSettle();

    expect(find.text('Opening hours'), findsOneWidget);
    expect(find.text('8:00 AM'), findsOneWidget);
    expect(find.text('3:00 PM'), findsOneWidget);

    await tester.tap(find.text('Next: closing time'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save hours'));
    await tester.pumpAndSettle();

    expect(result, '8:00 AM – 3:00 PM');
  });
}
