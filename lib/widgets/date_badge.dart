import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

/// The day and the month in a square, like a page of a desk calendar.
class DateBadge extends StatelessWidget {
  const DateBadge({super.key, required this.date, this.size = 56});

  final DateTime date;
  final double size;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(size / 5),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            '${date.day}',
            style: TextStyle(
              fontSize: size * 0.4,
              height: 1,
              fontWeight: FontWeight.w700,
              color: scheme.onPrimaryContainer,
            ),
          ),
          Text(
            DateFormat('MMM').format(date),
            style: TextStyle(
              fontSize: size * 0.2,
              color: scheme.onPrimaryContainer,
            ),
          ),
        ],
      ),
    );
  }
}
