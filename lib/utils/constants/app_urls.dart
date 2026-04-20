class AppUrls {
  // base url is the url of the api this url directly pass on a dioNetworkmethod
  //   static const String baseUrl = 'https://sovangels-7zaau.ondigitalocean.app';
  static const String baseUrl = 'https://api.sovangels.com';

  static const String apiVersion = "/api/v1";

  // Authentication flow
  static const String signUp = "$apiVersion/auth/signup";
  static const String verifyOtp = "$apiVersion/auth/verify-otp";
  static const String login = "$apiVersion/auth/login";
  static const String resendOtp = "$apiVersion/auth/resend-otp";
  static const String forgotPassword = "$apiVersion/auth/forgot-password";
  static const String deleteAccount = "$apiVersion/user/account";
  static const String verifyForgotPasswordOtp =
      "$apiVersion/auth/forgot-password/verify-otp";
  static const String createPassword = "$apiVersion/auth/forgot-password/reset";
  static const String logout = "$apiVersion/user/logout";

  // for Profile Screen
  static const String getUserProfile = "$apiVersion/user/me";
  static const String getProfileOverview = "$apiVersion/user/profile-overview";
  static const String updateProfile = "$apiVersion/user/me";
  static const String updateProfilePicture = "$apiVersion/user/profile-picture";
  static const String updatePassword = "$apiVersion/user/password";
  static const String verifyNewPhoneNumber =
      "$apiVersion/user/verify-phone-number";

  //  For add emergency contact section
  static const String addEmergencyContact =
      "$apiVersion/user/emergency-contact";
  static const String getEmergencyContact =
      "$apiVersion/user/emergency-contact";
  static const String updateEmergencyContact =
      "$apiVersion/user/emergency-contact";
  static const String deleteEmergencyContact =
      "$apiVersion/user/emergency-contact";

  // for help and support section
  static const String helpAndSupport = "$apiVersion/user/write-query";

  // for notification section
  static const String getNotificationSettings =
      "$apiVersion/user/notification-setting";
  static const String updateNotificationSettings =
      "$apiVersion/user/notification-setting";

  // for cms section
  static const String getPrivacyPolicy =
      "$apiVersion/user/cms-page/privacy-policy";
  static const String getTermAndCondition =
      "$apiVersion/user/cms-page/term-and-condition";

  // User Location Report section
  static const String getIncidentTypes = "$apiVersion/report/incident";
  static const String addIncidentReport = "$apiVersion/report";

  // User current location
  static const String updateUserCurrentLocation = "$apiVersion/user/location";
  static const String getReportRoutes = "$apiVersion/report/routes";
  static const String getReportNearby = "$apiVersion/report/near-by";
  static const String getReportDetails = "$apiVersion/report/report-near-by";
  static const String reportSupport = "$apiVersion/report/support";

  // SOS section
  static const String sendEmergencyAlert = "$apiVersion/sos/send-sos";
  static const String cancelEmergencyAlert = "$apiVersion/sos/cancel-sos";
  static const String getEmergencyAlertStatus = "$apiVersion/sos/summary";
  static const String nearbyAlerts = "$apiVersion/sos/nearby";

  //Chat section
  static const String sendChatRequest = "$apiVersion/chat/rooms/:";
  static const String chatMessages = '$apiVersion/chat/message/id';

  // For Veriff Web View
  static const String startVeriffSession = "$apiVersion/veriff/start-session";
  static const String updateVeriffStatus =
      "$apiVersion/veriff/successfully-submitted";

  // For Managing Report History
  static const String getMyReports = "$apiVersion/report";
}
