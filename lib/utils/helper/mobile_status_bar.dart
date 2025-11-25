import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class MobileStatusBar {
  // ------------------------------- Dark Background Style -------------------------------
  static final SystemUiOverlayStyle darkBackgroundStyle =
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      );

  static final SystemUiOverlayStyle lightBackgroundStyle =
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.dark,
      );
}
