import 'dart:developer';
import 'package:device_preview/device_preview.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:phone_form_field/phone_form_field.dart';
import 'package:sovangels/core/localization/applocalizationdelegate.dart';
import 'package:sovangels/core/localization/custom_material_localizations_delegate.dart';
import 'package:sovangels/core/localization/custom_cupertino_localizations.dart';
import 'package:sovangels/features/profile_section/setting_section/controllers/language_controller.dart';
import 'package:sovangels/firebase_options.dart';
import 'package:sovangels/utils/components/snackbar/app_snackbar.dart';
import 'package:sovangels/utils/constants/app_colors.dart';
import 'package:sovangels/utils/constants/app_sizer.dart';
import 'package:sovangels/utils/routes/app_routes.dart';
import 'package:sovangels/utils/constants/app_strings.dart';
import 'package:sovangels/utils/validators/validators.dart';
import 'package:timeago/timeago.dart' as timeago;
import 'package:sovangels/data/data%20sources/local/storage_utility.dart';
import 'package:sovangels/data/notificationSection/notification_service.dart';

import 'features/chatting_section/controllers/chat_socket_controller.dart';
import 'features/common/controllers/connectivity_controller.dart';
import 'package:sovangels/utils/components/internet_check/internet_check_wrapper.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    // Register background message handler BEFORE initializing NotificationService
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
    log('✅ Firebase initialized successfully');
  } catch (e) {
    log('🔥 Firebase init error: $e');
  }

  await dotenv.load();
  await GetStorage.init();
  await AppLocalStorage.init('app_storage');

  // Initialize Notification Service
  try {
    final notificationService = NotificationService();
    await notificationService.initialize();
    await notificationService.requestPermission();
    // Get token asynchronously - don't await to avoid blocking app startup
    // Token will be retrieved when needed (e.g., during signup/login)
    notificationService
        .getToken()
        .then((token) {
          if (token.isNotEmpty) {
            log('✅ FCM Token retrieved: $token');
          } else {
            log('⚠️ FCM Token not available yet (will retry when needed)');
          }
        })
        .catchError((e) {
          log('⚠️ Token retrieval error (non-critical): $e');
        });
    log('✅ Notification service initialized successfully');
  } catch (e) {
    log('🔥 Notification service init error: $e');
  }
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      statusBarBrightness: Brightness.dark,
    ),
  );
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

  runApp(
    DevicePreview(
      builder: (context) {
        return MyApp(applocale: appLocale);
      },
    ),
  );
}

class MyApp extends StatefulWidget {
  final Locale applocale;
  const MyApp({super.key, required this.applocale});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final LanguageController languageController = Get.put(
    LanguageController(),
    permanent: true,
  );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      AppRes.init(context);
      languageController.loadSavedLanguage();
      // Initialize connectivity controller globally
      if (!Get.isRegistered<ConnectivityController>()) {
        Get.put(ConnectivityController(), permanent: true);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    Get.put(ChatSocketController(), permanent: true);

    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
    ]);

    return GlobalLoaderOverlay(
      duration: Durations.medium4,
      reverseDuration: Durations.medium4,
      overlayColor: Colors.grey.withAlpha((0.6 * 255).round()),
      overlayWidgetBuilder: (_) {
        rootScaffoldMessengerKey;
        return Center(
          child: CircularProgressIndicator(color: AppColors.goldenAmber),
        );
      },
      child: InternetCheckWrapper(
        child: Obx(
          () => MaterialApp.router(
            title: AppStrings.appName(context),
            debugShowCheckedModeBanner: false,

            scaffoldMessengerKey: rootScaffoldMessengerKey,
            routerDelegate: AppRoutes.router.routerDelegate,
            routeInformationParser: AppRoutes.router.routeInformationParser,
            routeInformationProvider: AppRoutes.router.routeInformationProvider,
            backButtonDispatcher: AppRoutes.router.backButtonDispatcher,

            supportedLocales: const [
              Locale('en', ''),
              Locale('fr', ''),
              Locale('es', ''),
            ],

            locale: languageController.appLocale.value,

            localizationsDelegates: const [
              AppLocalizationsDelegate(),
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
              CustomMaterialLocalizationsDelegate(),
              CustomCupertinoLocalizationsDelegate(),
              ...PhoneFieldLocalization.delegates,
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

              textSelectionTheme: const TextSelectionThemeData(
                cursorColor: AppColors.goldenAmber,
              ),
              primaryColor: AppColors.goldenAmber,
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
        ),
      ),
    );
  }
}
