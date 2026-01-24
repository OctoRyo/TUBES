import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:convert';

class AppLocalizations {
  final Locale locale;
  Map<String, String> _localizedStrings = {};

  AppLocalizations(this.locale);

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  Future<bool> load() async {
    String languageCode = locale.languageCode;
    String countryCode = locale.countryCode ?? '';

    String fileName = countryCode.isNotEmpty
        ? '$languageCode-$countryCode'
        : languageCode;

    String jsonString;
    try {
      jsonString = await rootBundle.loadString(
        'assets/translations/$fileName.json',
      );
    } catch (e) {
      jsonString = await rootBundle.loadString(
        'assets/translations/en-US.json',
      );
    }

    Map<String, dynamic> jsonMap = json.decode(jsonString);

    _localizedStrings = jsonMap.map(
      (key, value) => MapEntry(key, value.toString()),
    );

    return true;
  }

  String translate(String key) {
    return _localizedStrings[key] ?? key;
  }

  static const List<Locale> supportedLocales = [
    Locale('en', 'US'),
    Locale('ur', 'PK'),
    Locale('sd', 'PK'),
  ];
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) {
    return AppLocalizations.supportedLocales.any(
      (l) => l.languageCode == locale.languageCode,
    );
  }

  @override
  Future<AppLocalizations> load(Locale locale) async {
    AppLocalizations localizations = AppLocalizations(locale);
    await localizations.load();
    return localizations;
  }

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}
