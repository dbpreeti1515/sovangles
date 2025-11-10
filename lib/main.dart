import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:sovangels/core/localization/applocalizationdelegate.dart';
import 'package:sovangels/core/localization/customMaterialLocalizationsDelegate.dart';
import 'package:sovangels/core/localization/custom_cupertino_localizations.dart';
import 'package:sovangels/utils/constants/app_colors.dart';
import 'package:sovangels/utils/routes/app_routes.dart';
import 'package:sovangels/utils/constants/app_strings.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

// Never navigate to the bottom bar screen with index of 2
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    //-----------this line for an Device Orientation ----------------
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);

    //-----------this line for an appbar colour----------------
    SystemChrome.setSystemUIOverlayStyle(
      SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.dark,
      ),
    );

    return MaterialApp.router(
      title: AppStrings.appName(context),
      debugShowCheckedModeBanner: false,
      routerConfig: AppRoutes.router,
      supportedLocales: const [Locale('en'), Locale('fren'), Locale('span')],
      locale: const Locale('en'),
      localizationsDelegates: const [
        AppLocalizationsDelegate(),
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        CustomMaterialLocalizationsDelegate(),
        CustomCupertinoLocalizationsDelegate(),
      ],
      localeResolutionCallback: (locale, supportedLocales) {
        if (locale == null) {
          return supportedLocales.first;
        }
        return supportedLocales.firstWhere(
          (supportedLocale) =>
              supportedLocale.languageCode == locale.languageCode,
          orElse: () => supportedLocales.first,
        );
      },
      theme: ThemeData(
        scaffoldBackgroundColor: AppColors.white1,
        appBarTheme: const AppBarTheme(
          backgroundColor: AppColors.white1,
          elevation: 0,
          systemOverlayStyle: SystemUiOverlayStyle(
            statusBarColor: Colors.transparent,
            statusBarIconBrightness: Brightness.dark,
            statusBarBrightness: Brightness.dark,
          ),
        ),
      ),
    );
  }
}
