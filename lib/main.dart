import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:sovangels/core/localization/applocalizationdelegate.dart';
import 'package:sovangels/core/localization/customMaterialLocalizationsDelegate.dart';
import 'package:sovangels/core/localization/custom_cupertino_localizations.dart';
import 'package:sovangels/features/profile_section/setting_section/controllers/language_controller.dart';
import 'package:sovangels/utils/constants/app_colors.dart';
import 'package:sovangels/utils/constants/app_sizer.dart';
import 'package:sovangels/utils/routes/app_routes.dart';
import 'package:sovangels/utils/constants/app_strings.dart';
import 'package:sovangels/utils/validators/validators.dart';
import 'package:timeago/timeago.dart' as timeago;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load();
  await GetStorage.init();

  final storage = GetStorage();
  String? storedLanguageCode = storage.read('language');

  Locale appLocale = storedLanguageCode != null
      ? Locale(storedLanguageCode)
      : (Get.deviceLocale != null
            ? Locale(Get.deviceLocale!.languageCode)
            : const Locale('en'));

  Validator.setLanguage(storedLanguageCode ?? "en");

  // Setup timeago locale messages
  timeago.setLocaleMessages('en', timeago.EnMessages());
  timeago.setLocaleMessages('fr', timeago.FrMessages());
  timeago.setLocaleMessages('es', timeago.EsMessages());

  runApp(MyApp(applocale: appLocale));
}

class MyApp extends StatefulWidget {
  final Locale applocale;
  const MyApp({super.key, required this.applocale});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final LanguageController languageController = Get.put(LanguageController());

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      AppRes.init(context);
      languageController.loadSavedLanguage();
    });
  }

  @override
  Widget build(BuildContext context) {
    // Force portrait mode only
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);

    // Set system UI overlay (status bar)
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.dark,
      ),
    );

    // ✅ Wrap MaterialApp in Obx to rebuild when locale changes
    return Obx(
      () => MaterialApp.router(
        title: AppStrings.appName(context),
        debugShowCheckedModeBanner: false,
        routerConfig: AppRoutes.router,

        supportedLocales: const [
          Locale('en', ''),
          Locale('fr', ''),
          Locale('es', ''),
        ],

        // 👇 Reactive locale from controller
        locale: languageController.appLocale.value,

        localizationsDelegates: const [
          AppLocalizationsDelegate(),
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
          CustomMaterialLocalizationsDelegate(),
          CustomCupertinoLocalizationsDelegate(),
        ],

        localeResolutionCallback: (locale, supportedLocales) {
          if (locale == null) return supportedLocales.first;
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
      ),
    );
  }
}

// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:flutter_localizations/flutter_localizations.dart';
// import 'package:get/get.dart';
// import 'package:get_storage/get_storage.dart';
// import 'package:sovangels/core/localization/applocalizationdelegate.dart';
// import 'package:sovangels/core/localization/customMaterialLocalizationsDelegate.dart';
// import 'package:sovangels/core/localization/custom_cupertino_localizations.dart';
// import 'package:sovangels/features/profile_section/setting_section/controllers/language_controller.dart';
// import 'package:sovangels/utils/constants/app_colors.dart';
// import 'package:sovangels/utils/constants/app_sizer.dart';
// import 'package:sovangels/utils/routes/app_routes.dart';
// import 'package:sovangels/utils/constants/app_strings.dart';
// import 'package:sovangels/utils/validators/validators.dart';
// import 'package:timeago/timeago.dart' as timeago;

// void main() {
//   WidgetsFlutterBinding.ensureInitialized();
//   final GetStorage storage = GetStorage();

//   String? storedLanguageCode = storage.read('language');
//   Locale appLocale = storedLanguageCode != null
//       ? Locale(storedLanguageCode)
//       : (Get.deviceLocale != null
//             ? Locale(Get.deviceLocale!.languageCode)
//             : Locale('en'));
//   Validator.setLanguage(storedLanguageCode ?? "en");
//   timeago.setLocaleMessages('en', timeago.EnMessages());
//   timeago.setLocaleMessages('fr', timeago.FrMessages());
//   timeago.setLocaleMessages('es', timeago.EsMessages());

//   print("${storedLanguageCode} storedLanguageCode");
//   print("${Get.deviceLocale} deviceLocale");
//   print("${appLocale} deviceLocale");

//   runApp(MyApp(applocale: appLocale));
// }

// // Never navigate to the bottom bar screen with index of 2
// class MyApp extends StatefulWidget {
//   final Locale applocale;
//   const MyApp({super.key, required this.applocale});

//   @override
//   State<MyApp> createState() => _MyAppState();
// }

// class _MyAppState extends State<MyApp> {
//   final LanguageController languageController = Get.put(LanguageController());

//   @override
//   void initState() {
//     super.initState();
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       AppRes.init(context);
//       languageController.loadSavedLanguage();
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     //-----------this line for an Device Orientation ----------------
//     SystemChrome.setPreferredOrientations([
//       DeviceOrientation.portraitUp,
//       DeviceOrientation.portraitDown,
//     ]);

//     //-----------this line for an appbar colour----------------
//     SystemChrome.setSystemUIOverlayStyle(
//       SystemUiOverlayStyle(
//         statusBarColor: Colors.transparent,
//         statusBarIconBrightness: Brightness.dark,
//         statusBarBrightness: Brightness.dark,
//       ),
//     );

//     return MaterialApp.router(
//       title: AppStrings.appName(context),
//       debugShowCheckedModeBanner: false,
//       routerConfig: AppRoutes.router,
//       supportedLocales: const [
//         Locale('en', ''),
//         Locale('fr', ''),
//         Locale('es', ''),
//       ],
//       locale: widget.applocale,
//       localizationsDelegates: const [
//         AppLocalizationsDelegate(),
//         GlobalMaterialLocalizations.delegate,
//         GlobalWidgetsLocalizations.delegate,
//         GlobalCupertinoLocalizations.delegate,
//         CustomMaterialLocalizationsDelegate(),
//         CustomCupertinoLocalizationsDelegate(),
//       ],
//       // localeResolutionCallback: (locale, supportedLocales) {
//       //   if (locale == null) {
//       //     return supportedLocales.first;
//       //   }
//       //   return supportedLocales.firstWhere(
//       //     (supportedLocale) =>
//       //         supportedLocale.languageCode == locale.languageCode,
//       //     orElse: () => supportedLocales.first,
//       //   );
//       // },
//       theme: ThemeData(
//         scaffoldBackgroundColor: AppColors.white1,
//         appBarTheme: const AppBarTheme(
//           backgroundColor: AppColors.white1,
//           elevation: 0,
//           systemOverlayStyle: SystemUiOverlayStyle(
//             statusBarColor: Colors.transparent,
//             statusBarIconBrightness: Brightness.dark,
//             statusBarBrightness: Brightness.dark,
//           ),
//         ),
//       ),
//     );
//   }
// }
