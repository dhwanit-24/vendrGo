import 'package:flutter/material.dart';

import '../../core/theme/app_tokens.dart';

/// Title row at the top of a tab page. With [onBack] it starts with a back
/// arrow that does the same as the phone's back button (go to the home tab).
class PageHeader extends StatelessWidget {
  final String title;
  final VoidCallback? onBack;
  final TextStyle style;

  const PageHeader({
    super.key,
    required this.title,
    this.onBack,
    this.style = VendrgoText.title,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        if (onBack != null) ...[
          IconButton(
            tooltip: 'Back',
            onPressed: onBack,
            visualDensity: VisualDensity.compact,
            icon: const Icon(Icons.arrow_back_rounded),
          ),
          const SizedBox(width: VendrgoSpacing.xs),
        ],
        Expanded(child: Text(title, style: style)),
      ],
    );
  }
}
