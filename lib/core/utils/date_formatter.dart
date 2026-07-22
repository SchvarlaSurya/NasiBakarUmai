import 'package:intl/intl.dart';

final DateFormat _displayFormat = DateFormat('d MMM yyyy');
final DateFormat _storageFormat = DateFormat('yyyy-MM-dd');

/// Formats [date] for display, e.g. `15 Jul 2026`.
String formatDateDisplay(DateTime date) => _displayFormat.format(date);

/// Formats [date] for storage, e.g. `2026-07-15`.
String formatDateStorage(DateTime date) => _storageFormat.format(date);
