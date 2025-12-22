class AppUrls {
  // base url is the url of the api this url directly pass on a dioNetworkmethod
  static const String baseUrl = 'https://sovangels-7zaau.ondigitalocean.app';
  
  // Authentication flow
  static const String signUp = "/api/v1/auth/signup";
  static const String verifyOtp = "/api/v1/auth/verify-otp";
  static const String login = "/api/v1/auth/login";
  static const String resendOtp = "/api/v1/auth/resend-otp";
  static const String forgotPassword = "/api/v1/auth/forgot-password";
  static const String deleteAccount = "/api/v1/user/account";
  static const String verifyForgotPasswordOtp =
      "/api/v1/auth/forgot-password/verify-otp";
  static const String createPassword = "/api/v1/auth/forgot-password/reset";
  static const String logout = "/api/v1/user/logout";

  // for Profile Screen
  static const String getUserProfile = "/api/v1/user/me";
  static const String getProfileOverview = "/api/v1/user/profile-overview";
  static const String updateProfile = "/api/v1/user/me";
  static const String updateProfilePicture = "/api/v1/user/profile-picture";
  static const String updatePassword = "/api/v1/user/password";
  static const String verifyNewPhoneNumber = "/api/v1/user/verify-phone-number";

  //  For add emergency contact section
  static const String addEmergencyContact = "/api/v1/user/emergency-contact";
  static const String getEmergencyContact = "/api/v1/user/emergency-contact";
  static const String updateEmergencyContact = "/api/v1/user/emergency-contact";
  static const String deleteEmergencyContact = "/api/v1/user/emergency-contact";

  // for help and support section
  static const String helpAndSupport = "/api/v1/user/write-query";

  // for notification section
  static const String getNotificationSettings =
      "/api/v1/user/notification-setting";
  static const String updateNotificationSettings =
      "/api/v1/user/notification-setting";

  // for cms section
  static const String getPrivacyPolicy = "/api/v1/user/cms-page/privacy-policy";
  static const String getTermAndCondition =
      "/api/v1/user/cms-page/term-and-condition";

  // User Location Report section
  static const String getIncidentTypes = "/api/v1/report/incident";
  static const String addIncidentReport = "/api/v1/report";

  // User current location
  static const String updateUserCurrentLocation = "/api/v1/user/location";
}
