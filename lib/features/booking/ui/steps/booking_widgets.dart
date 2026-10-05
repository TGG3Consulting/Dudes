import 'package:flutter/material.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/app_metrics.dart';

/// Step progress dots (3 segments, fills left-to-right)
class BookingStepDots extends StatelessWidget {
  final int current; // 0-based index of current step
  final int total;

  const BookingStepDots({super.key, required this.current, required this.total});

  @override
  Widget build(BuildContext context) {
    final lineStrong =
        context.c.lineStrong;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(total, (i) {
        return Container(
          width: 20,
          height: 4,
          margin: const EdgeInsets.only(right: AppSpace.space1),
          decoration: BoxDecoration(
            color: i <= current ? context.c.accent : lineStrong,
            borderRadius: BorderRadius.circular(AppRadius.radiusPill),
          ),
        );
      }),
    );
  }
}
