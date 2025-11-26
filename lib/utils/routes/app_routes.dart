import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:sovangels/features/chatting_section/views/screens/chat_list_screen.dart';
import 'package:sovangels/features/chatting_section/views/screens/chat_detail_screen.dart';
import 'package:sovangels/features/home_section/views/screens/map_screen.dart';
import 'package:sovangels/features/profile_section/setting_section/views/screens/change_language_screen.dart';
import 'package:sovangels/features/profile_section/setting_section/views/screens/emergency_contact_screen.dart';
import 'package:sovangels/features/report_section/views/screens/select_location_screen.dart';
import 'package:sovangels/features/splash_screen/views/splash_screen.dart';
import 'package:sovangels/utils/routes/app_constants.dart';
import 'package:sovangels/features/authentication/views/screens/create_password_screen.dart';
import 'package:sovangels/features/authentication/views/screens/forgot_password_screen.dart';
import 'package:sovangels/features/authentication/views/screens/location_access_screen.dart';
import 'package:sovangels/features/authentication/views/screens/login_screen.dart';
import 'package:sovangels/features/authentication/views/screens/residence_screen.dart';
import 'package:sovangels/features/authentication/views/screens/sign_up_screen.dart';
import 'package:sovangels/features/authentication/views/screens/verify_otp_screen.dart';
import 'package:sovangels/features/bottom_bar/views/bottom_bar_screen.dart';
import 'package:sovangels/features/profile_section/setting_section/views/screens/edit_profile_screen.dart';
import 'package:sovangels/features/profile_section/setting_section/views/screens/change_password_screen.dart';
import 'package:sovangels/features/profile_section/setting_section/views/screens/notification_screen.dart';
import 'package:sovangels/features/profile_section/setting_section/views/screens/help_support_screen.dart';
import 'package:sovangels/features/profile_section/setting_section/views/screens/terms_and_conditions_screen.dart';
import 'package:sovangels/features/profile_section/setting_section/views/screens/privacy_policy_screen.dart';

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

  static final router = GoRouter(
    initialLocation: '/',
    redirect: (BuildContext context, GoRouterState state) async {
      final Uri uri = Uri.parse(state.uri.toString());
     // final bool isLoggedIn = await _isUserLoggedIn();
      //
      // if (!isLoggedIn && (uri.path == AppRoutes.profileDetailsScreen || uri.path == AppRoutes.jobDetailsScreen)) {
      //   return AppRoutes.login; // Redirect to login if not logged in
      // }
      //
      // final serviceId = uri.queryParameters['serviceId'];
      // final jobId = uri.queryParameters['jobId'];
      // var fromWhereString = uri.queryParameters['fromWhere'];
      //
      // if (fromWhereString == null || fromWhereString.isEmpty) {
      //   fromWhereString = serviceId == FirebaseAuth.instance.currentUser?.uid
      //       ? FromWhere.fromMyListing.toString()
      //       : FromWhere.fromVendorsList.toString();
      // }
      //
      // if (uri.path == AppRoutes.partnerDetailsScreen) {
      //   if (serviceId != null && jobId != null) {
      //     return '/profile_details_screen?serviceId=$serviceId&fromWhere=$fromWhereString&serviceData=null';
      //   }
      // }
      //
      // if (uri.path == AppRoutes.jobDetailsScreen) {
      //   final jobId = uri.queryParameters['jobId'];
      //   final origin = uri.queryParameters['origin'];
      //
      //   if (jobId != null && origin != null) {
      //     return '/job_details_screen?jobId=$jobId&origin=$origin';
      //   }
      // }

      return null; // Default return if no condition is matched
    },
    errorBuilder: (BuildContext context, GoRouterState state) {
      return Scaffold(
        body: Center(
          child: Text('Error page: ${state.error}'),
        ),
      );
    },
    routes: [
      GoRoute(
        path: AppConstants.initialRoutes,
        pageBuilder: (context, state) =>
            _buildTransitionPage(context, state, SplashScreen()),
      ),

      GoRoute(
        path: AppConstants.signupRoute,
        pageBuilder: (context, state) =>
            _buildTransitionPage(context, state, SignUpScreen()),
      ),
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

      // Verify Forgot OTP route
      // GoRoute(
      //   path: AppConstants.forgotVerifyRoute,
      //   pageBuilder: (context, state) {
      //     final number = state.extra as String? ?? 'phone number';
      //     return _buildTransitionPage(
      //       context,
      //       state,
      //       ForgotVerifyScreen(number: number),
      //     );
      //   },
      // ),

      // Residence route
      GoRoute(
        path: AppConstants.residenceRoutes,
        pageBuilder: (context, state) {
          final origin = state.extra as String;
          return _buildTransitionPage(
            context,
            state,
            ResidenceScreen(origin: origin),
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
        pageBuilder: (context, state) =>
            _buildTransitionPage(context, state, CreatePasswordScreen()),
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

      // GoRoute(
      //   path: AppConstants.bottomBarRoute,
      //   pageBuilder: (context, state) {
      //     // Read index from 'extra'
      //     final int index = (state.extra is int) ? state.extra as int : 0;

      //     return _buildTransitionPage(
      //       context,
      //       state,
      //       BottomBarScreen(initialIndex: index),
      //     );
      //   },
      // ),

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

      // GoRoute(
      //   path: AppConstants.identityVerificationRoute,
      //   pageBuilder: (context, state) =>
      //       _buildTransitionPage(context, state, IdentityVerificationScreen()),
      // ),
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
        pageBuilder: (context, state) =>
            _buildTransitionPage(context, state, MapScreen()),
      ),

      GoRoute(
        path: AppConstants.chatListRoute,
        pageBuilder: (context, state) =>
            _buildTransitionPage(context, state, ChatListScreen()),
      ),
      GoRoute(
        path: AppConstants.chatScreenRoute,
        pageBuilder: (context, state) =>
            _buildTransitionPage(context, state, ChatDetailScreen()),
      ),
      GoRoute(
        path: AppConstants.selectLocationRoute,
        pageBuilder: (context, state) {
          final bool metroOnly = (state.extra as bool?) ?? false;
          return _buildTransitionPage(
            context,
            state,
            SelectLocationScreen(
              metroOnly: metroOnly,
            ),
          );
        },
      ),
    ],
  );
}
