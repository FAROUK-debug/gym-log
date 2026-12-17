import 'package:intl/intl.dart';

final _weightFormat = NumberFormat('0.##', 'en');

/// 62.5 -> "62.5 kg", 60.0 -> "60 kg"
String formatWeight(double kg) => '${_weightFormat.format(kg)} kg';

/// "10" -> 10. Null if it is not a whole number from 1 to 999.
int? parseReps(String text) {
  final reps = int.tryParse(text.trim());
  return reps != null && reps > 0 && reps < 1000 ? reps : null;
}

/// "62.5" or "62,5" -> 62.5. Null if it is not a positive weight.
double? parseWeight(String text) {
  final clean = text.trim().replaceAll(',', '.');
  if (!RegExp(r'^\d{1,3}(\.\d{1,2})?$').hasMatch(clean)) return null;
  final kg = double.parse(clean);
  return kg > 0 ? kg : null;
}

String? validateReps(String? text) =>
    parseReps(text ?? '') == null ? 'From 1 to 999' : null;

String? validateWeight(String? text) =>
    parseWeight(text ?? '') == null ? 'More than 0' : null;

int _counter = 0;

/// A new unique id, even when several are made in the same microsecond.
String newId() => '${DateTime.now().microsecondsSinceEpoch}-${_counter++}';

/// "1 set", "3 sets"
String plural(int count, String word) => '$count $word${count == 1 ? '' : 's'}';
