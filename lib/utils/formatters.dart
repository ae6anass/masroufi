import 'package:flutter/material.dart';

/// Utilitaires de formatage MAD et dates en français.
class MasroufiFormatters {
  MasroufiFormatters._();

  static const List<String> _monthsFull = [
    'Janvier',
    'Février',
    'Mars',
    'Avril',
    'Mai',
    'Juin',
    'Juillet',
    'Août',
    'Septembre',
    'Octobre',
    'Novembre',
    'Décembre',
  ];

  static const List<String> _monthsShort = [
    'janv.',
    'févr.',
    'mars',
    'avr.',
    'mai',
    'juin',
    'juil.',
    'août',
    'sept.',
    'oct.',
    'nov.',
    'déc.',
  ];

  static String formatMAD(double amount, {bool withSign = false}) {
    final absVal = amount.abs().round();
    final str = absVal.toString();
    final buffer = StringBuffer();
    for (int i = 0; i < str.length; i++) {
      final posFromEnd = str.length - i;
      if (i > 0 && posFromEnd % 3 == 0) {
        buffer.write(' ');
      }
      buffer.write(str[i]);
    }
    final formatted = buffer.toString();
    if (amount < 0) return '-$formatted MAD';
    if (withSign && amount > 0) return '+$formatted MAD';
    return '$formatted MAD';
  }

  static String formatMonthYear(int mois, int annee) {
    final idx = (mois - 1).clamp(0, 11);
    return '${_monthsFull[idx]} $annee';
  }

  static String formatShortDate(DateTime date) {
    final idx = (date.month - 1).clamp(0, 11);
    return '${date.day} ${_monthsShort[idx]}';
  }

  static String formatInputDate(DateTime date) {
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '${date.year}-$m-$d';
  }

  static Color parseHexColor(String hex, {Color fallback = const Color(0xFF0D6E52)}) {
    try {
      final cleaned = hex.replaceAll('#', '').trim();
      if (cleaned.length == 6) {
        return Color(int.parse('FF$cleaned', radix: 16));
      }
      if (cleaned.length == 8) {
        return Color(int.parse(cleaned, radix: 16));
      }
    } catch (_) {}
    return fallback;
  }
}
