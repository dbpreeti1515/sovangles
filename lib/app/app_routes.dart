import 'package:go_router/go_router.dart';
import 'package:sovangels/core/constants/app_constants.dart';
import 'package:sovangels/modules/login/login_screen.dart';
import 'package:sovangels/modules/sign_up/sign_up_screen.dart';
import 'package:sovangels/modules/sign_up/verify_otp_screen.dart';

class AppRoutes {
  static final router = GoRouter(
    initialLocation: AppConstants.signupRoute,
    routes: [
      // Sign up route
      GoRoute(
        path: AppConstants.signupRoute,
        builder: (context, state) => const SignUpScreen(),
      ),
      // Verify OTP route
      GoRoute(
        path: AppConstants.verifyOtpRoute,
        builder: (context, state) => const VerifyOtpScreen(),
      ),
      // Login route
      GoRoute(
        path: AppConstants.loginRoute,
        builder: (context, state) => const LoginScreen(),
      ),
    ],
  );
}
