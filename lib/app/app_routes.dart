import 'package:go_router/go_router.dart';
import 'package:sovangels/core/constants/app_constants.dart';
import 'package:sovangels/modules/login/login_screen.dart';
import 'package:sovangels/modules/residence/residence_screen.dart';
import 'package:sovangels/modules/sign_up/sign_up_screen.dart';
import 'package:sovangels/modules/verify_otp/verify_otp_screen.dart';
import 'package:sovangels/modules/sign_up/verify_otp_screen.dart';
import 'package:sovangels/modules/tab_bar_controller/tab_bar_widget.dart';


class AppRoutes {
  static final router = GoRouter(
    initialLocation: AppConstants.tabBarRoute,
    routes: [
      // Sign up route
      GoRoute(
        path: AppConstants.signupRoute,
        builder: (context, state) => SignUpScreen(),
      ),
      // Verify OTP route
      GoRoute(
        path: AppConstants.verifyOtpRoute,
        builder: (context, state) => const VerifyOtpScreen(),
      ),
      // Residence route
      GoRoute(
        path: AppConstants.residenceRoutes,
        builder: (context, state) => const ResidenceScreen(),
      ),
      // Login route
      GoRoute(
        path: AppConstants.loginRoute,
        builder: (context, state) => const LoginScreen(),
      ),
      // Tab Bar route
      GoRoute(
        path: AppConstants.tabBarRoute,
        builder: (context, state) => const TabBarWidget(),
      ),
    ],
  );
}
