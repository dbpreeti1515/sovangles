import 'package:go_router/go_router.dart';
import 'package:sovangels/core/constants/app_constants.dart';
import 'package:sovangels/modules/forgot_password/forget_password_screen.dart';
import 'package:sovangels/modules/forgot_password/phone_send_otp_screen.dart';
import 'package:sovangels/modules/login/location_access_screen.dart';
import 'package:sovangels/modules/login/login_screen.dart';
import 'package:sovangels/modules/residence/residence_screen.dart';
import 'package:sovangels/modules/sign_up/sign_up_screen.dart';
import 'package:sovangels/modules/tab_bar_controller/settings/identity_verification/views/identity_verification_screen.dart';
import 'package:sovangels/modules/verify_otp/verify_otp_screen.dart';
import 'package:sovangels/modules/tab_bar_controller/tab_bar_widget.dart';
import 'package:sovangels/modules/tab_bar_controller/settings/EditProfile/edit_profile_screen.dart';
import 'package:sovangels/modules/tab_bar_controller/settings/ChangePassword/change_password_screen.dart';
import 'package:sovangels/modules/tab_bar_controller/settings/Notification/notification_screen.dart';
import 'package:sovangels/modules/tab_bar_controller/settings/HelpSupport/help_support_screen.dart';
import 'package:sovangels/modules/tab_bar_controller/settings/TermsAndConditions/terms_and_conditions_screen.dart';
import 'package:sovangels/modules/tab_bar_controller/settings/PrivacyPolicy/privacy_policy_screen.dart';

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
        builder: (context, state) => const PhoneSendOtpScreen(),
      ),
      // Change Password route
      GoRoute(
        path: AppConstants.forgetPasswordRoute,
        builder: (context, state) => ForgetPasswordScreen(),
      ),
      // Location Access route
      GoRoute(
        path: AppConstants.locationAccesRoute,
        builder: (context, state) => LocationAccessScreen(),
      ),
      // Tab Bar route
      GoRoute(
        path: AppConstants.tabBarRoute,
        builder: (context, state) => const TabBarWidget(),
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
