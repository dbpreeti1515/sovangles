import 'package:go_router/go_router.dart';
import 'package:sovangels/utils/routes/app_constants.dart';
import 'package:sovangels/features/authentication/views/screens/create_password_screen.dart';
import 'package:sovangels/features/authentication/views/screens/forgot_password_screen.dart';
import 'package:sovangels/features/authentication/views/screens/location_access_screen.dart';
import 'package:sovangels/features/authentication/views/screens/login_screen.dart';
import 'package:sovangels/features/residence/residence_screen.dart';
import 'package:sovangels/features/authentication/views/screens/sign_up_screen.dart';
import 'package:sovangels/features/profile_section/overview_section/views/screens/identity_verification_screen.dart';
import 'package:sovangels/features/authentication/views/screens/verify_otp_screen.dart';
import 'package:sovangels/features/bottom_bar/views/bottom_bar_screen.dart';
import 'package:sovangels/features/profile_section/setting_section/views/screens/edit_profile_screen.dart';
import 'package:sovangels/features/profile_section/setting_section/views/screens/change_password_screen.dart';
import 'package:sovangels/features/profile_section/setting_section/views/screens/notification_screen.dart';
import 'package:sovangels/features/profile_section/setting_section/views/screens/help_support_screen.dart';
import 'package:sovangels/features/profile_section/setting_section/views/screens/terms_and_conditions_screen.dart';
import 'package:sovangels/features/profile_section/setting_section/views/screens/privacy_policy_screen.dart';

class AppRoutes {
  static final router = GoRouter(
    initialLocation: AppConstants.loginRoute,
    routes: [
      // Sign up route
      GoRoute(
        path: AppConstants.signupRoute,
        builder: (context, state) => SignUpScreen(),
      ),
      // Verify OTP route
      GoRoute(
        path: AppConstants.verifyOtpRoute1,
        builder: (context, state) =>
            VerifyOtpScreen(nextRoute: AppConstants.residenceRoutes),
      ),
      GoRoute(
        path: AppConstants.verifyOtpRoute2,
        builder: (context, state) =>
            VerifyOtpScreen(nextRoute: AppConstants.changePasswordRoute),
      ),

      // Residence route
      GoRoute(
        path: AppConstants.residenceRoutes,
        builder: (context, state) => ResidenceScreen(),
      ),
      // Login route
      GoRoute(
        path: AppConstants.loginRoute,
        builder: (context, state) => LoginScreen(),
      ),
      // Forgot Password route
      GoRoute(
        path: AppConstants.phoneSendOtpRoute,
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
      // Change Password route
      GoRoute(
        path: AppConstants.forgetPasswordRoute,
        builder: (context, state) => CreatePasswordScreen(),
      ),
      // Location Access route
      GoRoute(
        path: AppConstants.locationAccesRoute,
        builder: (context, state) => LocationAccessScreen(),
      ),
      // Tab Bar route
      GoRoute(
        path: AppConstants.tabBarRoute,
        builder: (context, state) => const BottomBarScreen(),
      ),

      // Edit Profile route
      GoRoute(
        path: AppConstants.editProfileRoute,
        builder: (context, state) => const EditProfileScreen(),
      ),
      // Change Password route
      GoRoute(
        path: AppConstants.changePasswordRoute,
        builder: (context, state) => const ChangePasswordScreen(),
      ),
      // Notification route
      GoRoute(
        path: AppConstants.notificationRoute,
        builder: (context, state) => const NotificationScreen(),
      ),
      // Help Support route
      GoRoute(
        path: AppConstants.helpSupportRoute,
        builder: (context, state) => const HelpSupportScreen(),
      ),
      // Terms and Conditions route
      GoRoute(
        path: AppConstants.termsAndConditionsRoute,
        builder: (context, state) => const TermsAndConditionsScreen(),
      ),
      // Privacy Policy route
      GoRoute(
        path: AppConstants.privacyPolicyRoute,
        builder: (context, state) => const PrivacyPolicyScreen(),
      ),
      GoRoute(
        path: AppConstants.identityVerificationRoute,
        builder: (context, state) => IdentityVerificationScreen(),
      ),
    ],
  );
}
