import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme/app_theme.dart';
import '../../core/theme/app_tokens.dart';

/// Wrap a home screen (one with nothing behind it) so the system back button
/// never closes the app by accident:
/// 1. if there is a screen behind, go back to it;
/// 2. else [onBack] may handle it (e.g. jump to the first tab) by returning true;
/// 3. else ask before leaving. Back again on that popup closes the app.
///
/// [title] and [message] let each role word the popup in its own way.
class ExitGuard extends StatelessWidget {
  final Widget child;
  final bool Function()? onBack;
  final String title;
  final String message;

  const ExitGuard({
    super.key,
    required this.child,
    this.onBack,
    this.title = 'Exit VendrGo?',
    this.message = 'Are you sure you want to close the app?',
  });

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;

        final navigator = Navigator.of(context);
        if (navigator.canPop()) {
          navigator.pop();
          return;
        }

        if (onBack?.call() == true) return;

        showExitDialog(context, title: title, message: message);
      },
      child: child,
    );
  }
}

Future<void> showExitDialog(
  BuildContext context, {
  required String title,
  required String message,
}) {
  return showDialog<void>(
    context: context,
    builder: (dialogContext) => PopScope(
      canPop: false,
      // Second back press, on the popup itself: the user really wants out.
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) SystemNavigator.pop();
      },
      child: Dialog(
        insetPadding: const EdgeInsets.symmetric(horizontal: 32),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            VendrgoSpacing.xl,
            VendrgoSpacing.xl,
            VendrgoSpacing.xl,
            VendrgoSpacing.lg,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(VendrgoSpacing.lg),
                decoration: const BoxDecoration(
                  color: VendrgoColors.peach,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.storefront_rounded,
                  size: 32,
                  color: VendrgoColors.primaryDark,
                ),
              ),
              const SizedBox(height: VendrgoSpacing.lg),
              Text(
                title,
                style: VendrgoText.title,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: VendrgoSpacing.sm),
              Text(
                message,
                style: VendrgoText.bodySecondary,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: VendrgoSpacing.xs),
              const Text(
                'Press back again to exit.',
                style: VendrgoText.caption,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: VendrgoSpacing.xl),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => SystemNavigator.pop(),
                      child: const Text('Exit'),
                    ),
                  ),
                  const SizedBox(width: VendrgoSpacing.md),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => Navigator.of(dialogContext).pop(),
                      child: const Text('Stay'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
