import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vendr_go/shared/widgets/exit_guard.dart';

void main() {
  late List<String> platformCalls;

  setUp(() {
    platformCalls = [];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, (call) async {
          platformCalls.add(call.method);
          return null;
        });
  });

  Future<void> pressBack(WidgetTester tester) async {
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
  }

  testWidgets('back asks first, Stay keeps the app open', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: ExitGuard(child: Text('Home'))),
    );

    await pressBack(tester);
    expect(find.text('Exit VendrGo?'), findsOneWidget);
    expect(platformCalls, isNot(contains('SystemNavigator.pop')));

    await tester.tap(find.text('Stay'));
    await tester.pumpAndSettle();
    expect(find.text('Exit VendrGo?'), findsNothing);
    expect(find.text('Home'), findsOneWidget);
  });

  testWidgets('each role can word the popup its own way', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: ExitGuard(
          title: 'Leaving too soon?',
          message: 'Found your favourite vendor?',
          child: Text('Explore'),
        ),
      ),
    );

    await pressBack(tester);
    expect(find.text('Leaving too soon?'), findsOneWidget);
    expect(find.text('Found your favourite vendor?'), findsOneWidget);
  });

  testWidgets('back twice closes the app', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: ExitGuard(child: Text('Home'))),
    );

    await pressBack(tester);
    await pressBack(tester);
    expect(platformCalls, contains('SystemNavigator.pop'));
  });

  testWidgets('onBack can handle back instead (e.g. go to first tab)', (
    tester,
  ) async {
    var handled = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: ExitGuard(
          onBack: () {
            handled++;
            return true;
          },
          child: const Text('Tab 2'),
        ),
      ),
    );

    await pressBack(tester);
    expect(handled, 1);
    expect(find.text('Leaving too soon?'), findsNothing);
  });
}
