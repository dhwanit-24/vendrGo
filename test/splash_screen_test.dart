import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vendr_go/core/theme/app_theme.dart';
import 'package:vendr_go/features/splash/splash_screen.dart';

double _taglineOpacity(WidgetTester tester) => tester
    .widget<Opacity>(
      find
          .ancestor(
            of: find.text('Find what’s open near you'),
            matching: find.byType(Opacity),
          )
          .first,
    )
    .opacity;

void main() {
  testWidgets('splash intro plays to the end, then reports it once', (
    tester,
  ) async {
    var finished = 0;
    await tester.pumpWidget(
      MaterialApp(
        theme: VendrgoTheme.light(),
        home: SplashScreen(onFinished: () => finished++),
      ),
    );
    expect(_taglineOpacity(tester), 0);

    await tester.pumpAndSettle();
    expect(_taglineOpacity(tester), 1);
    expect(find.bySemanticsLabel('VendrGo'), findsOneWidget);
    expect(finished, 1);
  });

  testWidgets('a stalled frame pauses the intro instead of skipping it', (
    tester,
  ) async {
    var finished = 0;
    await tester.pumpWidget(
      MaterialApp(
        theme: VendrgoTheme.light(),
        home: SplashScreen(onFinished: () => finished++),
      ),
    );
    await tester.pump(); // first tick
    // One frame that took two seconds, like a debug build starting up.
    await tester.pump(const Duration(seconds: 2));

    expect(_taglineOpacity(tester), 0);
    expect(finished, 0);

    await tester.pumpAndSettle();
    expect(finished, 1);
  });

  testWidgets('waiting splash shows the finished frame, then a spinner', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: VendrgoTheme.light(),
        home: const SplashScreen.waiting(),
      ),
    );
    double spinnerOpacity() =>
        tester.widget<AnimatedOpacity>(find.byType(AnimatedOpacity)).opacity;

    expect(_taglineOpacity(tester), 1);
    expect(spinnerOpacity(), 0);

    await tester.pump(const Duration(seconds: 1));
    expect(spinnerOpacity(), 1);
  });

  testWidgets('dissolve keeps the new screen solid under the fading old one', (
    tester,
  ) async {
    Widget host(String label) => MaterialApp(
      home: SplashDissolve(child: Text(label, key: ValueKey(label))),
    );
    double opacityOf(String label) => tester
        .widget<Opacity>(
          find.ancestor(of: find.text(label), matching: find.byType(Opacity)),
        )
        .opacity;

    await tester.pumpWidget(host('old'));
    await tester.pumpWidget(host('new'));
    await tester.pump(const Duration(milliseconds: 200));

    expect(opacityOf('new'), 1);
    expect(opacityOf('old'), closeTo(0.5, 0.01));

    await tester.pump(const Duration(milliseconds: 250));
    expect(find.text('old'), findsNothing);
  });

  testWidgets('splash skips the intro when animations are turned off', (
    tester,
  ) async {
    var finished = 0;
    await tester.pumpWidget(
      MaterialApp(
        theme: VendrgoTheme.light(),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: true),
          child: child!,
        ),
        home: SplashScreen(onFinished: () => finished++),
      ),
    );

    expect(_taglineOpacity(tester), 1);
    expect(finished, 1);
  });
}
