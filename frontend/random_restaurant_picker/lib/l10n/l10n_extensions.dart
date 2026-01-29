import 'package:flutter/material.dart';
import 'app_localizations.dart';

extension LocalizationExtension on BuildContext {
  String t(String key) {
    final localizations = AppLocalizations.of(this);
    return localizations?.translate(key) ?? key;
  }
}
