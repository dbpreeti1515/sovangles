import 'package:flutter/cupertino.dart';

class CustomCupertinoLocalizationsDelegate extends LocalizationsDelegate<CupertinoLocalizations> {
  const CustomCupertinoLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) {
    // Add support for your locales
    return ['en', 'fren', 'span'].contains(locale.languageCode);
  }

  @override
  Future<CupertinoLocalizations> load(Locale locale) {
    return DefaultCupertinoLocalizations.load(locale);
  }

  @override
  bool shouldReload(CustomCupertinoLocalizationsDelegate old) => false;
}
