class AppUrls {
  // base url is the url of the api this url directly pass on a dioNetworkmethod
  static const String baseUrl = 'https://sovangels-7zaau.ondigitalocean.app';

  // Authentication flow
  static const String signUp = "/api/v1/auth/signup";
  static const String verifyOtp = "/api/v1/auth/verify-otp";
  static const String login = "/api/v1/auth/login";
  static const String resendOtp = "/api/v1/auth/resend-otp";
  static const String forgotPassword = "/api/v1/auth/forgot-password";

  // for Profile Screen
  static const String getUserProfile = "/api/v1/user/me";
  static const String updateProfile = "/api/v1/user/me";
  static const String updateProfilePicture = "/api/v1/user/profile-picture";
  static const String updatePassword = "/api/v1/user/password";
}
