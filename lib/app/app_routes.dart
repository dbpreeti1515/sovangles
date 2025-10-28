import 'package:go_router/go_router.dart';
import 'package:sovangels/core/constants/app_constants.dart';
import 'package:sovangels/modules/forgot_password/change_password_screen.dart';
import 'package:sovangels/modules/forgot_password/forgot_password_screen.dart';
import 'package:sovangels/modules/login/location_access_screen.dart';
import 'package:sovangels/modules/login/login_screen.dart';
import 'package:sovangels/modules/residence/residence_screen.dart';
import 'package:sovangels/modules/sign_up/sign_up_screen.dart';
import 'package:sovangels/modules/verify_otp/verify_otp_screen.dart';
import 'package:sovangels/modules/tab_bar_controller/tab_bar_widget.dart';

class AppRoutes {
  static final router = GoRouter(
    initialLocation: AppConstants.signupRoute,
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
        path: AppConstants.forgotPasswordRoute,
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
      // Change Password route
      GoRoute(
        path: AppConstants.changePasswordRoute,
        builder: (context, state) => ChangePasswordScreen(),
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
    ],
  );
}
