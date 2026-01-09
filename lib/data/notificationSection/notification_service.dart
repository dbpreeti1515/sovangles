import 'dart:developer';
import 'dart:io';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import '../../../main.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationService {
  late final FirebaseMessaging _firebaseMessaging;
  late final FlutterLocalNotificationsPlugin _flutterLocalNotificationsPlugin;

  NotificationService({
    FirebaseMessaging? firebaseMessaging,
    FlutterLocalNotificationsPlugin? flutterLocalNotificationsPlugin,
  }) {
    _firebaseMessaging = firebaseMessaging ?? FirebaseMessaging.instance;
    _flutterLocalNotificationsPlugin =
        flutterLocalNotificationsPlugin ?? FlutterLocalNotificationsPlugin();
  }

  // Flag to prevent duplicate notifications
  bool isNotificationAlreadyShown = false;
  Future<void> initialize() async {
    log("[DEBUG] Initializing local notifications...");
    await _initializeLocalNotifications();
    log("[DEBUG] Setting up foreground notification handler...");
    setupForegroundNotificationHandler();
    log("[DEBUG] Setting up token refresh handler...");
    _setupTokenRefreshHandler();
    log("[DEBUG] Handling notifications in terminated state...");
    _handleTerminatedNotification();
    log("[DEBUG] Notification service initialization complete.");
  }

  Future<void> requestPermission() async {
    NotificationSettings settings = await _firebaseMessaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );
    log(
      "[DEBUG] Notification permission status: ${settings.authorizationStatus}",
    );
    if (settings.authorizationStatus != AuthorizationStatus.authorized) {
      log("[DEBUG] User declined or has not accepted permissions.");
    }
  }

  Future<void> _initializeLocalNotifications() async {
    const AndroidInitializationSettings androidInitializationSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    // Create the notification channel before showing any notifications (Android 8+)
    await _createNotificationChannel();
    const DarwinInitializationSettings iosInitializationSettings =
        DarwinInitializationSettings(
          requestAlertPermission: true,
          requestBadgePermission: true,
          requestSoundPermission: true,
          defaultPresentAlert: true,
          defaultPresentBadge: true,
          defaultPresentSound: true,
        );
    const InitializationSettings initializationSettings =
        InitializationSettings(
          android: androidInitializationSettings,
          iOS: iosInitializationSettings,
        );
    log("[DEBUG] Initializing FlutterLocalNotificationsPlugin...");
    await _flutterLocalNotificationsPlugin.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) async {
        log("[DEBUG] Notification tapped: ${response.payload}");
        _handleNotificationTap(response);
      },
    );
  }

  Future<void> _createNotificationChannel() async {
    final androidImplementation = _flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();

    if (androidImplementation == null) {
      log("[DEBUG] Android notification implementation not available.");
      return;
    }

    const AndroidNotificationChannel channel = AndroidNotificationChannel(
      'default_channel',
      'Default',
      description: 'Default notification channel',
      importance: Importance.max,
    );

    log("[DEBUG] Creating Android notification channel...");
    await androidImplementation.createNotificationChannel(channel);
  }

  void setupForegroundNotificationHandler() {
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      log("[DEBUG] Foreground notification received: ${message.data}");
      RemoteNotification? notification = message.notification;
      AndroidNotification? android = message.notification?.android;

      // Prefer the notification payload; fallback to data payload if provided.
      final dataTitle = message.data['title'];
      final dataBody = message.data['body'];

      if (notification != null &&
          android != null &&
          (notification.title?.isNotEmpty ?? false) &&
          (notification.body?.isNotEmpty ?? false)) {
        showNotification({
          "title": notification.title!,
          "body": notification.body!,
        });
      } else if ((dataTitle is String && dataTitle.isNotEmpty) ||
          (dataBody is String && dataBody.isNotEmpty)) {
        showNotification({"title": dataTitle ?? '', "body": dataBody ?? ''});
      } else {
        log("[DEBUG] Notification missing title or body, skipping display.");
      }
    });
  }

  Future<void> showNotification(Map<String, dynamic> message) async {
    log("[DEBUG] New Notification Received: $message");
    // Retrieve user session from local storage

    // Skip notification if title or body is missing or empty
    final String? messageTitle = message['title'];
    final String? messageContent = message['body'];

    if (messageTitle == null ||
        messageTitle.isEmpty ||
        messageContent == null ||
        messageContent.isEmpty) {
      log(
        "[DEBUG] Notification title or body empty, not showing notification.",
      );
      return;
    }

    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
          'default_channel',
          'Default',
          channelDescription: 'Default notification channel',
          importance: Importance.max,
          priority: Priority.high,
          playSound: true,
        );
    const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
      sound: "default",
    );
    const NotificationDetails notificationDetails = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );
    await _flutterLocalNotificationsPlugin.show(
      DateTime.now().millisecondsSinceEpoch ~/ 1000,
      messageTitle,
      messageContent,
      notificationDetails,
    );
  }

  void _handleNotificationTap(NotificationResponse response) {
    log("[DEBUG] Handling notification tap...");
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _navigateToNotificationScreen();
    });
  }

  void _navigateToNotificationScreen() {
    final context = navigatorKey.currentContext;
    if (context != null) {
      log("[DEBUG] Navigating to the notification screen.");
      // Get.to(NotificationDetails());
    } else {
      log("[DEBUG] Navigator context is null, cannot navigate.");
    }
  }

  Future<String> getToken() async {
    try {
      // On iOS, wait for APNS token to be available before getting FCM token
      if (Platform.isIOS) {
        // Request APNS token first
        String? apnsToken = await _firebaseMessaging.getAPNSToken();

        // If APNS token is not available, wait and retry
        if (apnsToken == null) {
          log("[DEBUG] APNS token not available yet, waiting...");
          // Wait a bit and retry up to 5 times
          for (int i = 0; i < 5; i++) {
            await Future.delayed(const Duration(seconds: 1));
            apnsToken = await _firebaseMessaging.getAPNSToken();
            if (apnsToken != null) {
              log("[DEBUG] APNS token received after ${i + 1} attempt(s)");
              break;
            }
          }

          if (apnsToken == null) {
            log("[DEBUG] APNS token still not available after retries");
            // Continue anyway - FCM token might still be retrievable
          }
        } else {
          log("[DEBUG] APNS Token retrieved: $apnsToken");
        }
      }

      // Get FCM token
      String? token = await _firebaseMessaging.getToken();
      if (token == null) {
        log("[DEBUG] FCM Token is null");
        return '';
      }
      log("[DEBUG] FCM Token retrieved: $token");
      return token;
    } on FirebaseException catch (e) {
      if (e.code == 'apns-token-not-set') {
        log("[DEBUG] APNS token not set yet: ${e.message}");
        // Return empty string or handle gracefully
        return '';
      }
      log("[DEBUG] Error getting token: ${e.code} - ${e.message}");
      rethrow;
    } catch (e) {
      log("[DEBUG] Unexpected error getting token: $e");
      return '';
    }
  }

  void _setupTokenRefreshHandler() {
    _firebaseMessaging.onTokenRefresh.listen((newToken) {
      log("[DEBUG] Token refreshed: $newToken");
    });
  }

  void _handleTerminatedNotification() {
    FirebaseMessaging.instance.getInitialMessage().then((
      RemoteMessage? message,
    ) {
      if (message != null) {
        log(
          "[DEBUG] Notification opened from terminated state: ${message.data}",
        );
        _navigateToNotificationScreen();
      }
    });
  }
}

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  log("[DEBUG] Background notification received: ${message.messageId}");
  log("[DEBUG] Background notification data: ${message.data}");

  // For data-only messages, show notification manually
  // If the message has a 'notification' field, it will be shown automatically by the system
  if (message.notification == null) {
    final dataTitle = message.data['title'];
    final dataBody = message.data['body'];

    if (dataTitle != null && dataBody != null) {
      // Initialize local notifications plugin
      final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
          FlutterLocalNotificationsPlugin();

      const AndroidInitializationSettings androidInitSettings =
          AndroidInitializationSettings('@mipmap/ic_launcher');
      const DarwinInitializationSettings iosInitSettings =
          DarwinInitializationSettings();
      const InitializationSettings initSettings = InitializationSettings(
        android: androidInitSettings,
        iOS: iosInitSettings,
      );

      await flutterLocalNotificationsPlugin.initialize(initSettings);

      const AndroidNotificationDetails androidDetails =
          AndroidNotificationDetails(
            'default_channel',
            'Default',
            channelDescription: 'Default notification channel',
            importance: Importance.max,
            priority: Priority.high,
            playSound: true,
          );
      const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
        sound: "default",
      );
      const NotificationDetails notificationDetails = NotificationDetails(
        android: androidDetails,
        iOS: iosDetails,
      );

      await flutterLocalNotificationsPlugin.show(
        DateTime.now().millisecondsSinceEpoch ~/ 1000,
        dataTitle.toString(),
        dataBody.toString(),
        notificationDetails,
      );

      log("[DEBUG] Background notification displayed manually");
    }
  }
}
