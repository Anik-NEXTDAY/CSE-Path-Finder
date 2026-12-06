import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cse_pathfinder/providers/app_state_provider.dart';
import 'app_translations.dart';

class AppLocalizations {
  final String languageCode;

  AppLocalizations(this.languageCode);

  static AppLocalizations of(BuildContext context) {
    final code = Provider.of<AppStateProvider>(context, listen: false).languageCode;
    return AppLocalizations(code);
  }

  String translate(String key) {
    final lang = AppTranslations.values[languageCode] ?? AppTranslations.values['en']!;
    return lang[key] ?? AppTranslations.values['en']?[key] ?? key;
  }
}

extension AppLocalizationExtension on BuildContext {
  String tr(String key) {
    try {
      final code = Provider.of<AppStateProvider>(this).languageCode;
      final lang = AppTranslations.values[code] ?? AppTranslations.values['en']!;
      return lang[key] ?? AppTranslations.values['en']?[key] ?? key;
    } catch (_) {
      final code = Provider.of<AppStateProvider>(this, listen: false).languageCode;
      final lang = AppTranslations.values[code] ?? AppTranslations.values['en']!;
      return lang[key] ?? AppTranslations.values['en']?[key] ?? key;
    }
  }

  bool get isBangla {
    try {
      return Provider.of<AppStateProvider>(this).isBangla;
    } catch (_) {
      return Provider.of<AppStateProvider>(this, listen: false).isBangla;
    }
  }
}
