import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class AppLocalizations {
  final Locale locale; //Stores the current locale (e.g., en, ar).

  AppLocalizations(this.locale);
  static final Map<String, Map<String, String>> _localizedValues = {};
  // --------------------------------------Load the JSON file----------------------
  Future<bool> load() async {
    String jsonString = await rootBundle.loadString(
      'assets/lang/${locale.languageCode}.json',
    );
    debugPrint(
      "-----------------------------------------1 line ------ , ${locale.languageCode}",
    );
    Map<String, dynamic> jsonMap = json.decode(jsonString);
    _localizedValues[locale.languageCode] = jsonMap.map((key, value) {
      return MapEntry(key, value.toString());
    });
    return true;
  }

  String? translate(String key) {
    return _localizedValues[locale.languageCode]?[key];
  }

  //----------------- Static method to fetch an instance of the localization class----------
  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }
}
