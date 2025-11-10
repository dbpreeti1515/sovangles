import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart'; // For SynchronousFuture

class CustomMaterialLocalizations extends DefaultMaterialLocalizations {

}

class CustomMaterialLocalizationsDelegate
    extends LocalizationsDelegate<MaterialLocalizations> {
  const CustomMaterialLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => locale.languageCode == 'en';

  @override
  Future<MaterialLocalizations> load(Locale locale) async {
    return SynchronousFuture<MaterialLocalizations>(
      CustomMaterialLocalizations(),
    );
  }

  @override
  bool shouldReload(
      covariant LocalizationsDelegate<MaterialLocalizations> old) {
    return false;
  }
}
