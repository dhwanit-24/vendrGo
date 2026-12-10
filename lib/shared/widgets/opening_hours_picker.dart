import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/theme/app_tokens.dart';

const _defaultOpen = TimeOfDay(hour: 9, minute: 0);
const _defaultClose = TimeOfDay(hour: 21, minute: 0);
const _minuteStep = 5;

/// "9:05 PM": always 12-hour, so customers read the same text on every phone.
String formatTime12h(TimeOfDay time) {
  final hour = time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod;
  final minute = time.minute.toString().padLeft(2, '0');
  final period = time.period == DayPeriod.am ? 'AM' : 'PM';
  return '$hour:$minute $period';
}

String formatOpeningHours(TimeOfDay open, TimeOfDay close) =>
    '${formatTime12h(open)} – ${formatTime12h(close)}';

/// Reads stored hours such as "9:00 AM – 10:00 PM", "11:00 AM - 9:00 PM" or
/// "09:00 – 21:00". Returns null when the text has no two times in it.
(TimeOfDay, TimeOfDay)? parseOpeningHours(String? text) {
  final matches = RegExp(
    r'(\d{1,2}):(\d{2})\s*([AaPp][Mm])?',
  ).allMatches(text ?? '').toList();

  if (matches.length < 2) return null;

  TimeOfDay? read(RegExpMatch match) {
    var hour = int.parse(match.group(1)!);
    final minute = int.parse(match.group(2)!);
    final period = match.group(3)?.toUpperCase();

    if (period != null) {
      if (hour < 1 || hour > 12) return null;
      hour = hour % 12 + (period == 'PM' ? 12 : 0);
    }

    if (hour > 23 || minute > 59) return null;
    return TimeOfDay(hour: hour, minute: minute);
  }

  final open = read(matches[0]);
  final close = read(matches[1]);
  if (open == null || close == null) return null;
  return (open, close);
}

/// Bottom sheet with two tabs, Opens and Closes, sharing one time wheel.
/// Returns the hours as text (see [formatOpeningHours]), or null if dismissed.
Future<String?> showOpeningHoursPicker(
  BuildContext context, {
  String? initial,
}) {
  final parsed = parseOpeningHours(initial);

  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    builder: (_) => _OpeningHoursSheet(
      open: parsed?.$1 ?? _defaultOpen,
      close: parsed?.$2 ?? _defaultClose,
    ),
  );
}

class _OpeningHoursSheet extends StatefulWidget {
  final TimeOfDay open;
  final TimeOfDay close;

  const _OpeningHoursSheet({required this.open, required this.close});

  @override
  State<_OpeningHoursSheet> createState() => _OpeningHoursSheetState();
}

class _OpeningHoursSheetState extends State<_OpeningHoursSheet> {
  late TimeOfDay open = widget.open;
  late TimeOfDay close = widget.close;
  int tab = 0; // 0 = Opens, 1 = Closes
  String? error;

  TimeOfDay get _current => tab == 0 ? open : close;

  void _onWheelChanged(DateTime value) {
    final time = TimeOfDay(hour: value.hour, minute: value.minute);

    setState(() {
      error = null;
      if (tab == 0) {
        open = time;
      } else {
        close = time;
      }
    });
  }

  void _onMainButton() {
    if (tab == 0) {
      setState(() => tab = 1);
      return;
    }

    if (open == close) {
      setState(() => error = 'Closing time must be different from opening.');
      return;
    }

    Navigator.of(context).pop(formatOpeningHours(open, close));
  }

  @override
  Widget build(BuildContext context) {
    // The wheel only offers 5-minute steps, so start it on one.
    final start = _current;
    final initial = DateTime(
      2000,
      1,
      1,
      start.hour,
      start.minute - start.minute % _minuteStep,
    );

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          VendrgoSpacing.xl,
          0,
          VendrgoSpacing.xl,
          VendrgoSpacing.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('Opening hours', style: VendrgoText.title),
            const SizedBox(height: VendrgoSpacing.xs),
            const Text(
              'Set when the stall opens and when it closes.',
              style: VendrgoText.bodySecondary,
            ),
            const SizedBox(height: VendrgoSpacing.lg),
            Row(
              children: [
                Expanded(
                  child: _TimeTab(
                    label: 'Opens',
                    icon: Icons.wb_sunny_outlined,
                    time: formatTime12h(open),
                    selected: tab == 0,
                    onTap: () => setState(() => tab = 0),
                  ),
                ),
                const SizedBox(width: VendrgoSpacing.md),
                Expanded(
                  child: _TimeTab(
                    label: 'Closes',
                    icon: Icons.nightlight_outlined,
                    time: formatTime12h(close),
                    selected: tab == 1,
                    onTap: () => setState(() => tab = 1),
                  ),
                ),
              ],
            ),
            const SizedBox(height: VendrgoSpacing.sm),
            SizedBox(
              height: 190,
              child: CupertinoTheme(
                data: const CupertinoThemeData(
                  primaryColor: VendrgoColors.primary,
                  textTheme: CupertinoTextThemeData(
                    dateTimePickerTextStyle: TextStyle(
                      fontFamily: VendrgoText.fontFamily,
                      fontSize: 21,
                      fontWeight: FontWeight.w600,
                      color: VendrgoColors.text,
                    ),
                  ),
                ),
                child: CupertinoDatePicker(
                  // A new key per tab makes the wheel jump to that tab's time.
                  key: ValueKey(tab),
                  mode: CupertinoDatePickerMode.time,
                  initialDateTime: initial,
                  minuteInterval: _minuteStep,
                  itemExtent: 40,
                  onDateTimeChanged: _onWheelChanged,
                  selectionOverlayBuilder:
                      (
                        context, {
                        required columnCount,
                        required selectedIndex,
                      }) {
                        return CupertinoPickerDefaultSelectionOverlay(
                          background: VendrgoColors.primary.withValues(
                            alpha: 0.10,
                          ),
                          capStartEdge: selectedIndex == 0,
                          capEndEdge: selectedIndex == columnCount - 1,
                        );
                      },
                ),
              ),
            ),
            if (error != null) ...[
              const SizedBox(height: VendrgoSpacing.xs),
              Text(
                error!,
                textAlign: TextAlign.center,
                style: VendrgoText.caption.copyWith(color: VendrgoColors.error),
              ),
            ],
            const SizedBox(height: VendrgoSpacing.md),
            ElevatedButton(
              onPressed: _onMainButton,
              child: Text(tab == 0 ? 'Next: closing time' : 'Save hours'),
            ),
          ],
        ),
      ),
    );
  }
}

class _TimeTab extends StatelessWidget {
  final String label;
  final IconData icon;
  final String time;
  final bool selected;
  final VoidCallback onTap;

  const _TimeTab({
    required this.label,
    required this.icon,
    required this.time,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = selected
        ? VendrgoColors.primaryDark
        : VendrgoColors.textSecondary;

    return Semantics(
      button: true,
      selected: selected,
      label: '$label at $time',
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: VendrgoRadius.lgAll,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: const EdgeInsets.symmetric(
              horizontal: VendrgoSpacing.md,
              vertical: VendrgoSpacing.md,
            ),
            decoration: BoxDecoration(
              color: selected
                  ? VendrgoColors.peach
                  : VendrgoColors.surfaceMuted,
              borderRadius: VendrgoRadius.lgAll,
              border: Border.all(
                color: selected ? VendrgoColors.primary : Colors.transparent,
                width: 1.5,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(icon, size: 16, color: color),
                    const SizedBox(width: VendrgoSpacing.xs),
                    Text(
                      label,
                      style: VendrgoText.caption.copyWith(color: color),
                    ),
                  ],
                ),
                const SizedBox(height: VendrgoSpacing.xs),
                Text(
                  time,
                  style: VendrgoText.heading.copyWith(
                    color: selected
                        ? VendrgoColors.primaryDark
                        : VendrgoColors.text,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
