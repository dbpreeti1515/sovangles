import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:sovangels/features/chatting_section/views/screens/chat_list_screen.dart';
import 'package:sovangels/features/chatting_section/views/screens/chat_detail_screen.dart';
import 'package:sovangels/features/home_section/views/screens/map_screen.dart';
import 'package:sovangels/features/authentication/views/screens/verrif_web_view.dart';
import 'package:sovangels/features/profile_section/overview_section/views/screens/my_report_screen.dart';
import 'package:sovangels/features/profile_section/setting_section/views/screens/change_language_screen.dart';
import 'package:sovangels/features/profile_section/setting_section/views/screens/emergency_contact_screen.dart';
import 'package:sovangels/features/profile_section/setting_section/views/screens/verify_new_number.dart';
import 'package:sovangels/features/report_section/views/screens/select_location_screen.dart';
import 'package:sovangels/features/report_section/views/screens/choose_location_map_screen.dart';
import 'package:sovangels/features/splash_screen/views/splash_screen.dart';
import 'package:sovangels/utils/routes/app_constants.dart';
import 'package:sovangels/features/authentication/views/screens/create_password_screen.dart';
import 'package:sovangels/features/authentication/views/screens/forgot_password_screen.dart';
import 'package:sovangels/features/authentication/views/screens/location_access_screen.dart';
import 'package:sovangels/features/authentication/views/screens/login_screen.dart';
import 'package:sovangels/features/authentication/views/screens/verify_id_screen.dart';
import 'package:sovangels/features/authentication/views/screens/sign_up_screen.dart';
import 'package:sovangels/features/authentication/views/screens/verify_otp_screen.dart';
import 'package:sovangels/features/bottom_bar/views/bottom_bar_screen.dart';
import 'package:sovangels/features/profile_section/setting_section/views/screens/edit_profile_screen.dart';
import 'package:sovangels/features/profile_section/setting_section/views/screens/change_password_screen.dart';
import 'package:sovangels/features/profile_section/setting_section/views/screens/notification_screen.dart';
import 'package:sovangels/features/profile_section/setting_section/views/screens/help_support_screen.dart';
import 'package:sovangels/features/profile_section/setting_section/views/screens/terms_and_conditions_screen.dart';
import 'package:sovangels/features/profile_section/setting_section/views/screens/privacy_policy_screen.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../features/chatting_section/Model/chat_list_model.dart';
import 'package:get/get.dart';

class AppRoutes {
  static Page _buildTransitionPage(
    BuildContext context,
    GoRouterState state,
    Widget child,
  ) {
    return CustomTransitionPage(
      key: state.pageKey,
      child: child,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        return FadeTransition(opacity: animation, child: child);
      },
    );
  }

  static Page signupTransitionPage(
    BuildContext context,
    GoRouterState state,
    Widget child,
  ) {
    return CustomTransitionPage(
      key: state.pageKey,
      opaque: false,
      child: child,
      transitionDuration: Duration(seconds: 1),
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        final tween = Tween(
          begin: Offset(0, 1),
          end: Offset(0, 0),
        ).chain(CurveTween(curve: Curves.easeOut));

        return SlideTransition(position: animation.drive(tween), child: child);
      },
    );
  }

  static final router = GoRouter(
    navigatorKey: Get.key,
    initialLocation: AppConstants.initialRoutes,
    redirect: (BuildContext context, GoRouterState state) async {
      return null; // Default return if no condition is matched
    },
    errorBuilder: (BuildContext context, GoRouterState state) {
      return Scaffold(body: Center(child: Text('Error page: ${state.error}')));
    },
    routes: [
      GoRoute(
        path: AppConstants.initialRoutes,
        pageBuilder: (context, state) =>
            _buildTransitionPage(context, state, SplashScreen()),
      ),

      GoRoute(
        path: AppConstants.signupRoute,
        pageBuilder: (context, state) {
          final fromSplash =
              (state.extra as Map<String, dynamic>?)?['fromSplash'] == true;
          if (fromSplash) {
            return signupTransitionPage(context, state, SignUpScreen());
          } else {
            return _buildTransitionPage(context, state, SignUpScreen());
          }
        },
      ),

      // GoRoute(
      //   path: AppConstants.signupRoute,
      //   pageBuilder: (context, state) =>
      //       _buildTransitionPage(context, state, SignUpScreen()),
      // ),
      // Verify OTP route
      GoRoute(
        path: AppConstants.verifyOtpRoute,
        pageBuilder: (context, state) {
          final data = state.extra as Map<String, dynamic>;
          final number = data['number'] as String? ?? 'phone number';
          final origin = data['origin'] as String;
          return _buildTransitionPage(
            context,
            state,
            VerifyOtpScreen(number: number, origin: origin),
          );
        },
      ),
      // Residence route
      GoRoute(
        path: AppConstants.verifyIdScreen,
        pageBuilder: (context, state) {
          final origin = state.extra as String;
          return _buildTransitionPage(
            context,
            state,
            VerifyIdScreen(origin: origin),
          );
        },
      ),
      // Login route
      GoRoute(
        path: AppConstants.loginRoute,
        pageBuilder: (context, state) =>
            _buildTransitionPage(context, state, LoginScreen()),
      ),
      // Forgot Password route
      GoRoute(
        path: AppConstants.forgotPassword,
        pageBuilder: (context, state) =>
            _buildTransitionPage(context, state, ForgotPasswordScreen()),
      ),
      // Change Password route
      GoRoute(
        path: AppConstants.createPasswordRoute,
        pageBuilder: (context, state) {
          final data = state.extra as Map<String, dynamic>;
          final phonenumber = data['phoneNumber'] as String;

          return _buildTransitionPage(
            context,
            state,
            CreatePasswordScreen(phoneNumber: phonenumber),
          );
        },
      ),
      // Location Access route
      GoRoute(
        path: AppConstants.locationAccesRoute,
        pageBuilder: (context, state) =>
            _buildTransitionPage(context, state, LocationAccessScreen()),
      ),

      // Tab Bar route
      GoRoute(
        path: AppConstants.bottomBarRoute,
        pageBuilder: (context, state) =>
            _buildTransitionPage(context, state, BottomBarScreen()),
      ),
      // Edit Profile route
      GoRoute(
        path: AppConstants.editProfileRoute,
        pageBuilder: (context, state) =>
            _buildTransitionPage(context, state, EditProfileScreen()),
      ),
      // Change Password route
      GoRoute(
        path: AppConstants.changePasswordRoute,
        pageBuilder: (context, state) =>
            _buildTransitionPage(context, state, ChangePasswordScreen()),
      ),
      // Notification route
      GoRoute(
        path: AppConstants.notificationRoute,
        pageBuilder: (context, state) =>
            _buildTransitionPage(context, state, NotificationScreen()),
      ),
      // Help Support route
      GoRoute(
        path: AppConstants.helpSupportRoute,
        pageBuilder: (context, state) =>
            _buildTransitionPage(context, state, HelpSupportScreen()),
      ),
      // Terms and Conditions route
      GoRoute(
        path: AppConstants.termsAndConditionsRoute,
        pageBuilder: (context, state) =>
            _buildTransitionPage(context, state, TermsAndConditionsScreen()),
      ),
      // Privacy Policy route
      GoRoute(
        path: AppConstants.privacyPolicyRoute,
        pageBuilder: (context, state) =>
            _buildTransitionPage(context, state, PrivacyPolicyScreen()),
      ),
      GoRoute(
        path: AppConstants.emergencyContactRoute,
        pageBuilder: (context, state) =>
            _buildTransitionPage(context, state, EmergencyContactScreen()),
      ),

      GoRoute(
        path: AppConstants.changeLanguageRoute,
        pageBuilder: (context, state) =>
            _buildTransitionPage(context, state, ChangeLanguageScreen()),
      ),

      GoRoute(
        path: AppConstants.mapRoute,
        pageBuilder: (context, state) {
          LatLng? initialLocation;

          // ✅ Get query params
          final q = state.uri.queryParameters['q'];
          final userId = state.uri.queryParameters['userId'];
          final sosId = state.uri.queryParameters['sosId'];

          // ✅ Parse location from q=lat,lng
          if (q != null) {
            final parts = q.split(',');
            if (parts.length >= 2) {
              final lat = double.tryParse(parts[0].trim());
              final lng = double.tryParse(parts[1].trim());
              if (lat != null && lng != null) {
                initialLocation = LatLng(lat, lng);
              }
            }
          }

          return _buildTransitionPage(
            context,
            state,
            MapScreen(
              initialLocation: initialLocation,
              userId: userId,
              sosId: sosId,
            ),
          );
        },
      ),

      GoRoute(
        path: AppConstants.chatListRoute,
        pageBuilder: (context, state) =>
            _buildTransitionPage(context, state, ChatListScreen()),
      ),

      //Chat list route
      // GoRoute(
      //   path: AppConstants.chatScreenRoute,
      //   pageBuilder: (context, state) =>
      //       _buildTransitionPage(context, state, ChatDetailScreen()),
      // ),
      GoRoute(
        path: AppConstants.chatScreenRoute,
        pageBuilder: (context, state) {
          final args = state.extra as Map<String, dynamic>?;

          final chatId = args?['chatId'] as String?;
          final appointedUser = args?['appointedUser'] as Participants?;
          if (chatId == null) {
            // Safety fallback – prevents app crash
            return _buildTransitionPage(
              context,
              state,
              const Scaffold(body: Center(child: Text('Chat room not found'))),
            );
          }

          return _buildTransitionPage(
            context,
            state,
            ChatDetailScreen(chatId: chatId, appointedUser: appointedUser),
          );
        },
      ),

      GoRoute(
        path: AppConstants.selectLocationRoute,
        pageBuilder: (context, state) {
          final bool metroOnly = (state.extra as bool?) ?? false;
          return _buildTransitionPage(
            context,
            state,
            SelectLocationScreen(metroOnly: metroOnly),
          );
        },
      ),
      GoRoute(
        path: AppConstants.chooseOnMapRoute,
        pageBuilder: (context, state) {
          return _buildTransitionPage(
            context,
            state,
            const ChooseLocationMapScreen(),
          );
        },
      ),
      GoRoute(
        path: AppConstants.verifyNewNumberRoute,
        pageBuilder: (context, state) {
          final data = state.extra as Map<String, dynamic>;
          final number = data['number'] as String? ?? 'phone number';
          return _buildTransitionPage(
            context,
            state,
            VerifyNewNumberScreen(number: number),
          );
        },
      ),

      GoRoute(
        path: AppConstants.veriffWebViewRoute,
        builder: (context, state) {
          final data = state.extra as Map<String, dynamic>?;
          final sessionUrl = data?["sessionUrl"] ?? "";
          return VeriffWebViewScreen(sessionUrl: sessionUrl);
        },
      ),
      GoRoute(
        path: AppConstants.myReportsRoute,
        pageBuilder: (context, state) =>
            _buildTransitionPage(context, state, MyReportScreen()),
      ),
    ],
  );
}
