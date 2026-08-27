import 'package:intl/intl.dart';

final NumberFormat _fcfaFormat = NumberFormat.decimalPattern('fr_FR');

/// Formats an amount as West African CFA francs, e.g. "34 900 FCFA".
String formatFcfa(double amount) => '${_fcfaFormat.format(amount)} FCFA';
