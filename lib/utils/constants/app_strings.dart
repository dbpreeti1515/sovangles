import 'package:flutter/material.dart';
import 'package:sovangels/core/localization/localization.dart';

class AppStrings {
  static String _translate(
    BuildContext context,
    String key, {
    String? defaultValue,
  }) {
    return AppLocalizations.of(context)?.translate(key) ?? defaultValue ?? key;
  }

  // General / App
  static String appName(BuildContext context) =>
      _translate(context, 'appName', defaultValue: 'Sovangles');
  static String skipForNow(BuildContext context) =>
      _translate(context, 'skipForNow');
  static String cancel(BuildContext context) => _translate(context, 'cancel');
  static String submit(BuildContext context) => _translate(context, 'submit');
  static String submitting(BuildContext context) =>
      _translate(context, 'submitting');
  static String success(BuildContext context) => _translate(context, 'success');
  static String select(BuildContext context) => _translate(context, 'select');
  static String back(BuildContext context) => _translate(context, 'back');
  static String unknown(BuildContext context) => _translate(context, 'unknown');
  static String at(BuildContext context) => _translate(context, 'at');
  static String saveChanges(BuildContext context) =>
      _translate(context, 'saveChanges');

  // --- Bottom Bar & Home Screen ---
  static String home(BuildContext context) => _translate(context, 'home');
  static String routes(BuildContext context) => _translate(context, 'routes');
  static String sos(BuildContext context) => _translate(context, 'sos');
  static String reports(BuildContext context) => _translate(context, 'reports');
  static String profile(BuildContext context) => _translate(context, 'profile');
  static String nearbyIncidents(BuildContext context) =>
      _translate(context, 'nearbyIncidents');

  // --- Login & Sign Up Screen ---
  static String createYourAccount(BuildContext context) =>
      _translate(context, 'createYourAccount');
  static String signupDesc(BuildContext context) =>
      _translate(context, 'signupDesc');
  static String fullName(BuildContext context) =>
      _translate(context, 'fullName');
  static String enterFullName(BuildContext context) =>
      _translate(context, 'enterFullName');
  static String phoneNum(BuildContext context) =>
      _translate(context, 'phoneNum');
  static String enterPhoneNum(BuildContext context) =>
      _translate(context, 'enterPhoneNum');
  static String email(BuildContext context) => _translate(context, 'email');
  static String enterEmail(BuildContext context) =>
      _translate(context, 'enterEmail');
  static String password(BuildContext context) =>
      _translate(context, 'password');
  static String enterPassword(BuildContext context) =>
      _translate(context, 'enterPassword');
  static String agreeWith(BuildContext context) =>
      _translate(context, 'agreeWith');
  static String termsAndConditions(BuildContext context) =>
      _translate(context, 'termsAndConditions');
  static String createAccount(BuildContext context) =>
      _translate(context, 'createAccount');
  static String haveAnAccount(BuildContext context) =>
      _translate(context, 'haveAnAccount');
  static String dontHaveAnAccount(BuildContext context) =>
      _translate(context, 'dontHaveAnAccount');
  static String login(BuildContext context) => _translate(context, 'login');
  static String signup(BuildContext context) => _translate(context, 'signup');
  static String welcomeBack(BuildContext context) =>
      _translate(context, 'welcomeBack');
  static String loginDesc(BuildContext context) =>
      _translate(context, 'loginDesc');
  static String enterRegisteredPhoneNumber(BuildContext context) =>
      _translate(context, 'enterRegisteredPhoneNumber');
  static String enterPhoneNumber(BuildContext context) =>
      _translate(context, 'enterPhoneNumber');
  static String sendOtp(BuildContext context) => _translate(context, 'sendOtp');
  static String forgotDesc(BuildContext context) =>
      _translate(context, 'forgotDesc');
  static String forgotPassword(BuildContext context) =>
      _translate(context, 'forgotPassword');

  // --- OTP Screen ---
  static String verify(BuildContext context) => _translate(context, 'verify');
  static String otpVerification(BuildContext context) =>
      _translate(context, 'otpVerification');
  static String letsVerifyPhNum(BuildContext context) =>
      _translate(context, 'letsVerifyPhNum');
  static String weSent(BuildContext context) => _translate(context, 'weSent');
  static String verifyOTP(BuildContext context) =>
      _translate(context, 'verifyOTP');
  static String iDidntReceive(BuildContext context) =>
      _translate(context, 'iDidntReceive');
  static String resend(BuildContext context) => _translate(context, 'resend');
  static String verifyDesc1(BuildContext context) =>
      _translate(context, 'verifyDesc1');
  static String verifyDesc2(BuildContext context) =>
      _translate(context, 'verifyDesc2');
  static String youCanResendTheCodeIn30Seconds(BuildContext context) =>
      _translate(context, 'youCanResendTheCodeIn30Seconds');
  static String continueText(BuildContext context) =>
      _translate(context, 'continueText');

  // --- Profile & Settings Screen ---
  static String yourProfile(BuildContext context) =>
      _translate(context, 'yourProfile');
  static String trackYourContributionsAndSafetyImpact(BuildContext context) =>
      _translate(context, 'trackYourContributionsAndSafetyImpact');
  static String logout(BuildContext context) => _translate(context, 'logout');
  static String deleteAccount(BuildContext context) =>
      _translate(context, 'deleteAccount');
  static String logoutDesc(BuildContext context) =>
      _translate(context, 'logoutDesc');
  static String deleteAccountDesc(BuildContext context) =>
      _translate(context, 'deleteAccountDesc');
  static String logoutConfirm(BuildContext context) =>
      _translate(context, 'logoutConfirm');
  static String deleteAccountConfirm(BuildContext context) =>
      _translate(context, 'deleteAccountConfirm');
  static String logoutCancel(BuildContext context) =>
      _translate(context, 'logoutCancel');
  static String deleteAccountCancel(BuildContext context) =>
      _translate(context, 'deleteAccountCancel');
  static String overview(BuildContext context) =>
      _translate(context, 'overview');
  static String settings(BuildContext context) =>
      _translate(context, 'settings');
  static String profileInformation(BuildContext context) =>
      _translate(context, 'profileInformation');
  static String changePasswords(BuildContext context) =>
      _translate(context, 'changePasswords');
  static String emergencyContact(BuildContext context) =>
      _translate(context, 'emergencyContact');
  static String helpSupport(BuildContext context) =>
      _translate(context, 'helpSupport');
  static String changeLanguage(BuildContext context) =>
      _translate(context, 'changeLanguage');
  static String selectLanguage(BuildContext context) =>
      _translate(context, 'selectLanguage');
  static String termsAndConditionss(BuildContext context) =>
      _translate(context, 'termsAndConditionss');
  static String privacyPolicy(BuildContext context) =>
      _translate(context, 'privacyPolicy');
  static String notification(BuildContext context) =>
      _translate(context, 'notification');
  static String logOut(BuildContext context) =>
      _translate(context, 'logOut'); // Duplicate of logout, kept for keys
  static String deletedAccount(BuildContext context) => _translate(
    context,
    'deletedAccount',
  ); // Duplicate of deleteAccount, kept for keys
  static String setting(BuildContext context) =>
      _translate(context, 'setting'); // Duplicate of settings, kept for keys
  static String accountSetting(BuildContext context) =>
      _translate(context, 'accountSetting');
  static String helpAndSupport(BuildContext context) =>
      _translate(context, 'helpAndSupport');
  static String editProfile(BuildContext context) =>
      _translate(context, 'editProfile');
  static String userLevel(BuildContext context) =>
      _translate(context, 'userLevel');
  static String yourTrustScoreAffectsTheWeightOfYourReportsAndReviews(
    BuildContext context,
  ) => _translate(
    context,
    'yourTrustScoreAffectsTheWeightOfYourReportsAndReviews',
  );
  static String helpfulVotes(BuildContext context) =>
      _translate(context, 'helpfulVotes');
  static String achievement(BuildContext context) =>
      _translate(context, 'achievement');
  static String howCanWeHelpYou(BuildContext context) =>
      _translate(context, 'howCanWeHelpYou');
  static String receiveNotificationsWhenANewMessageArrives(
    BuildContext context,
  ) => _translate(context, 'receiveNotificationsWhenANewMessageArrives');
  static String trustScoreChanges(BuildContext context) =>
      _translate(context, 'trustScoreChanges');
  static String notificationWhenYourTrustScoreChanges(BuildContext context) =>
      _translate(context, 'notificationWhenYourTrustScoreChanges');

  // --- Change Password Screen ---
  static String createPassword(BuildContext context) =>
      _translate(context, 'createPassword');
  static String currentPassword(BuildContext context) =>
      _translate(context, 'currentPassword');
  static String confirmPassword(BuildContext context) =>
      _translate(context, 'confirmPassword');
  static String newPassword(BuildContext context) =>
      _translate(context, 'newPassword');
  static String createNewPassword(BuildContext context) =>
      _translate(context, 'createNewPassword');
  static String confirmNewPassword(BuildContext context) =>
      _translate(context, 'confirmNewPassword');
  static String enterCurrentPassword(BuildContext context) =>
      _translate(context, 'enterCurrentPassword');
  static String enterNewPassword(BuildContext context) =>
      _translate(context, 'enterNewPassword');
  static String enterConfirmNewPassword(BuildContext context) =>
      _translate(context, 'enterConfirmNewPassword');
  static String passwordChangedSuccessfully(BuildContext context) =>
      _translate(context, 'passwordChangedSuccessfully');
  static String changePassword(BuildContext context) =>
      _translate(context, 'changePassword');
  static String changePasswordDesc(BuildContext context) =>
      _translate(context, 'changePasswordDesc');

  // --- ID Verification Screen ---
  static String passport(BuildContext context) =>
      _translate(context, 'passport');
  static String driversLicense(BuildContext context) =>
      _translate(context, 'driversLicense');
  static String residenceIdPermit(BuildContext context) =>
      _translate(context, 'residenceIdPermit');
  static String residenceId(BuildContext context) =>
      _translate(context, 'residenceId');
  static String verifyId(BuildContext context) =>
      _translate(context, 'verifyId');
  static String verifyYourIdentity(BuildContext context) =>
      _translate(context, 'verifyYourIdentity');
  static String residenceDesc(BuildContext context) =>
      _translate(context, 'residenceDesc');
  static String whatMethod(BuildContext context) =>
      _translate(context, 'whatMethod');
  static String passportNum(BuildContext context) =>
      _translate(context, 'passportNum');
  static String eg(BuildContext context) => _translate(context, 'eg');
  static String countryOfIssue(BuildContext context) =>
      _translate(context, 'countryOfIssue');
  static String selectCountry(BuildContext context) =>
      _translate(context, 'selectCountry');
  static String expiryDate(BuildContext context) =>
      _translate(context, 'expiryDate');
  static String uploadPassport(BuildContext context) =>
      _translate(context, 'uploadPassport');
  static String licenseNum(BuildContext context) =>
      _translate(context, 'licenseNum');
  static String stateOfIssue(BuildContext context) =>
      _translate(context, 'stateOfIssue');
  static String uploadFront(BuildContext context) =>
      _translate(context, 'uploadFront');
  static String uploadBack(BuildContext context) =>
      _translate(context, 'uploadBack');
  static String selectState(BuildContext context) =>
      _translate(context, 'selectState');
  static String residenceNum(BuildContext context) =>
      _translate(context, 'residenceNum');
  static String uploadPhotoOfId(BuildContext context) =>
      _translate(context, 'uploadPhotoOfId');
  static String idNotVerifiedPleaseVerifyFirst(BuildContext context) =>
      _translate(context, 'idNotVerifiedPleaseVerifyFirst');
  static String verified(BuildContext context) =>
      _translate(context, 'verified');
  static String notVerified(BuildContext context) =>
      _translate(context, 'notVerified');
  static String yourIdIsNotVerifiedPleaseVerifyYourId(BuildContext context) =>
      _translate(context, 'yourIdIsNotVerifiedPleaseVerifyYourId');

  // --- Report Incident Screen ---
  static String reportSafetyIncident(BuildContext context) =>
      _translate(context, 'reportSafetyIncident');
  static String generalIncidentReport(BuildContext context) =>
      _translate(context, 'generalIncidentReport');
  static String description(BuildContext context) =>
      _translate(context, 'description');
  static String addLocation(BuildContext context) =>
      _translate(context, 'addLocation');
  static String selectLocationForReport(BuildContext context) =>
      _translate(context, 'selectLocationForReport');
  static String provideDetailsAboutWhatHappened(BuildContext context) =>
      _translate(context, 'provideDetailsAboutWhatHappened');
  static String photoEvidenceOptional(BuildContext context) =>
      _translate(context, 'photoEvidenceOptional');
  static String addPhotoOfIncident(BuildContext context) =>
      _translate(context, 'addPhotoOfIncident');
  static String incidentType(BuildContext context) =>
      _translate(context, 'incidentType');
  static String post(BuildContext context) => _translate(context, 'post');
  static String anonymousAndSecure(BuildContext context) =>
      _translate(context, 'anonymousAndSecure');
  static String anonymousAndSecureDesc(BuildContext context) =>
      _translate(context, 'anonymousAndSecureDesc');
  static String acceptedFormat(BuildContext context) =>
      _translate(context, 'acceptedFormat');
  static String maxSize(BuildContext context) => _translate(context, 'maxSize');
  static String addPhoto(BuildContext context) =>
      _translate(context, 'addPhoto');
  static String camera(BuildContext context) => _translate(context, 'camera');
  static String gallery(BuildContext context) => _translate(context, 'gallery');
  static String addMore(BuildContext context) => _translate(context, 'addMore');
  static String createReport(BuildContext context) =>
      _translate(context, 'createReport');
  static String thankYouForReporting(BuildContext context) =>
      _translate(context, 'thankYouForReporting');
  static String yourInputMakesSovangelsStrongerStaySafe(BuildContext context) =>
      _translate(context, 'yourInputMakesSovangelsStrongerStaySafe');
  static String createIncidentReport(BuildContext context) =>
      _translate(context, 'createIncidentReport');

  // Incident Types
  static String harassment(BuildContext context) =>
      _translate(context, 'harassment');
  static String theftRobbery(BuildContext context) =>
      _translate(context, 'theftRobbery');
  static String suspicious(BuildContext context) =>
      _translate(context, 'suspicious');
  static String verbalAbuse(BuildContext context) =>
      _translate(context, 'verbalAbuse');
  static String intimidation(BuildContext context) =>
      _translate(context, 'intimidation');
  static String physicalAssault(BuildContext context) =>
      _translate(context, 'physicalAssault');
  static String poorLightingDarkArea(BuildContext context) =>
      _translate(context, 'poorLightingDarkArea');
  static String discrimination(BuildContext context) =>
      _translate(context, 'discrimination');
  static String stalkingFollowing(BuildContext context) =>
      _translate(context, 'stalkingFollowing');
  static String other(BuildContext context) => _translate(context, 'other');

  // --- SOS Screens ---
  static String emergencyAlertTitle(BuildContext context) =>
      _translate(context, 'emergencyAlertTitle');
  static String emergencyAlertDescription(BuildContext context) =>
      _translate(context, 'emergencyAlertDescription');
  static String emergencyCountdown(BuildContext context) =>
      _translate(context, 'emergencyCountdown');
  static String emergencyWillDo(BuildContext context) =>
      _translate(context, 'emergencyWillDo');
  static String notifyNearbyUsers(BuildContext context) =>
      _translate(context, 'notifyNearbyUsers');
  static String alertEmergencyContacts(BuildContext context) =>
      _translate(context, 'alertEmergencyContacts');
  static String shareExactLocation(BuildContext context) =>
      _translate(context, 'shareExactLocation');
  static String contactAuthorities(BuildContext context) =>
      _translate(context, 'contactAuthorities');
  static String alertSentSuccessfully(BuildContext context) =>
      _translate(context, 'alertSentSuccessfully');
  static String alertSentSuccessfullyDescription(BuildContext context) =>
      _translate(context, 'alertSentSuccessfullyDescription');
  static String nearbyUsersNotified(BuildContext context) =>
      _translate(context, 'nearbyUsersNotified');
  static String emergencyContacts(BuildContext context) =>
      _translate(context, 'emergencyContacts');
  static String alertActive(BuildContext context) =>
      _translate(context, 'alertActive');
  static String alertActiveDescription(BuildContext context) =>
      _translate(context, 'alertActiveDescription');
  static String whileYouWait(BuildContext context) =>
      _translate(context, 'whileYouWait');

  static String iAmSafe(BuildContext context) => _translate(context, 'iAmSafe');
  static String keepAlertActiveAndClose(BuildContext context) =>
      _translate(context, 'keepAlertActiveAndClose');
  static String sendAlertNow(BuildContext context) =>
      _translate(context, 'sendAlertNow');
  static String currentLocation(BuildContext context) =>
      _translate(context, 'currentLocation');

  static String stayInAWellLitPublicAreaIfPossible(BuildContext context) =>
      _translate(context, 'stayInAWellLitPublicAreaIfPossible');
  static String keepYourPhoneVisibleAndCharged(BuildContext context) =>
      _translate(context, 'keepYourPhoneVisibleAndCharged');
  static String lookForApproachingHelp(BuildContext context) =>
      _translate(context, 'lookForApproachingHelp');
  static String call911IfInImmediateDanger(BuildContext context) =>
      _translate(context, 'call911IfInImmediateDanger');

  // --- Emergency Contact Screen ---
  static String emergencyContactDescription(BuildContext context) =>
      _translate(context, 'emergencyContactDescription');
  static String howEmergencyContactsWork(BuildContext context) =>
      _translate(context, 'howEmergencyContactsWork');
  static String instantlyNotified(BuildContext context) =>
      _translate(context, 'instantlyNotified');
  static String receiveYourRealTimeLocation(BuildContext context) =>
      _translate(context, 'receiveYourRealTimeLocation');
  static String noEmergencyContactsAdded(BuildContext context) =>
      _translate(context, 'noEmergencyContactsAdded');
  static String addUpTo3TrustedContactsForEmergencies(BuildContext context) =>
      _translate(context, 'addUpTo3TrustedContactsForEmergencies');
  static String addContacts(BuildContext context) =>
      _translate(context, 'addContacts');
  static String addContact(BuildContext context) =>
      _translate(context, 'addContact');
  static String addEmergencyContact(BuildContext context) =>
      _translate(context, 'addEmergencyContact');
  static String addTrustedContact(BuildContext context) =>
      _translate(context, 'addTrustedContact');
  static String relationship(BuildContext context) =>
      _translate(context, 'relationship');
  static String addContactsMaximumReach(BuildContext context) =>
      _translate(context, 'addContactsMaximumReach');
  static String areYouSureYouWantToRemoveThisContact(BuildContext context) =>
      _translate(context, 'areYouSureYouWantToRemoveThisContact');

  // --- Routes Screen ---
  static String dragTheMap(BuildContext context) =>
      _translate(context, 'dragTheMap');
  static String chooseOnMap(BuildContext context) =>
      _translate(context, 'chooseOnMap');
  static String myLocation(BuildContext context) =>
      _translate(context, 'myLocation');
  static String yourLocation(BuildContext context) =>
      _translate(context, 'yourLocation');
  static String findTheSafestRoute(BuildContext context) =>
      _translate(context, 'findTheSafestRoute');
  static String generalArea(BuildContext context) =>
      _translate(context, 'generalArea');
  static String metroStation(BuildContext context) =>
      _translate(context, 'metroStation');
  static String nearbyAlerts(BuildContext context) =>
      _translate(context, 'nearbyAlerts');

  // --- Location Access Screen ---
  static String giveSovangelsAccessToYourPreciseLocation(
    BuildContext context,
  ) => _translate(context, 'giveSovangelsAccessToYourPreciseLocation');
  static String
  sovangelsNeedsYourPreciseLocationToGiveYouTurnByTurnDirectionsAndOtherUsefulFeatures(
    BuildContext context,
  ) => _translate(
    context,
    'sovangelsNeedsYourPreciseLocationToGiveYouTurnByTurnDirectionsAndOtherUsefulFeatures',
  );

  // --- Alert Bottomsheet ---
  static String nearbyEmergencyAlert(BuildContext context) =>
      _translate(context, 'nearbyEmergencyAlert');
  static String trustScore(BuildContext context) =>
      _translate(context, 'trustScore');
  static String peopleResponding(BuildContext context) =>
      _translate(context, 'peopleResponding');
  static String navigate(BuildContext context) =>
      _translate(context, 'navigate');
  static String iCanHelp(BuildContext context) =>
      _translate(context, 'iCanHelp');

  // --- Snackbar ---
  static String loginSuccessful(BuildContext context) =>
      _translate(context, 'loginSuccessful');

  // --- Alert Status ---
  static String active(BuildContext context) => _translate(context, 'active');
  static String resolved(BuildContext context) =>
      _translate(context, 'resolved');

  // --- Validators ---
  static String pleaseEnterYourEmailAddress(BuildContext context) =>
      _translate(context, 'pleaseEnterYourEmailAddress');
  static String enterAValidEmailAddress(BuildContext context) =>
      _translate(context, 'enterAValidEmailAddress');
  static String passwordIsRequired(BuildContext context) =>
      _translate(context, 'passwordIsRequired');
  static String passwordMustBeAtLeast8CharactersLong(BuildContext context) =>
      _translate(context, 'passwordMustBeAtLeast8CharactersLong');
  static String pleaseEnterValidContactNo(BuildContext context) =>
      _translate(context, 'pleaseEnterValidContactNo');
  static String icNumberIsRequired(BuildContext context) =>
      _translate(context, 'icNumberIsRequired');
  static String icNumberMustBeExactly12Digits(BuildContext context) =>
      _translate(context, 'icNumberMustBeExactly12Digits');
  static String icNumberMustContainOnlyLettersAndDigits(BuildContext context) =>
      _translate(context, 'icNumberMustContainOnlyLettersAndDigits');
  static String passportNumberIsRequired(BuildContext context) =>
      _translate(context, 'passportNumberIsRequired');
  static String passportNumberMustBe6To9Characters(BuildContext context) =>
      _translate(context, 'passportNumberMustBe6To9Characters');
  static String onlyLettersAndNumbersAllowed(BuildContext context) =>
      _translate(context, 'onlyLettersAndNumbersAllowed');
  static String pleaseConfirmYourPassword(BuildContext context) =>
      _translate(context, 'pleaseConfirmYourPassword');
  static String passwordsDoNotMatch(BuildContext context) =>
      _translate(context, 'passwordsDoNotMatch');
  static String fieldCannotBeEmpty(BuildContext context) =>
      _translate(context, 'fieldCannotBeEmpty');
  static String pleaseEnterName(BuildContext context) =>
      _translate(context, 'pleaseEnterName');
  static String pleaseEnterValidName(BuildContext context) =>
      _translate(context, 'pleaseEnterValidName');
  static String pleaseEnterAddress(BuildContext context) =>
      _translate(context, 'pleaseEnterAddress');
  static String pleaseEnterAValidAddress(BuildContext context) =>
      _translate(context, 'pleaseEnterAValidAddress');
  static String numberOfSeatsIsRequired(BuildContext context) =>
      _translate(context, 'numberOfSeatsIsRequired');
  static String enterASeatNumberBetween1And9(BuildContext context) =>
      _translate(context, 'enterASeatNumberBetween1And9');
  static String pleaseEnterTheManufacturingYear(BuildContext context) =>
      _translate(context, 'pleaseEnterTheManufacturingYear');
  static String enterAValid4DigitYear(BuildContext context) =>
      _translate(context, 'enterAValid4DigitYear');
  static String enterAYearBetween1886And(BuildContext context) =>
      _translate(context, 'enterAYearBetween1886And');
  static String drivingExperienceIsRequired(BuildContext context) =>
      _translate(context, 'drivingExperienceIsRequired');
  static String enterADrivingExperienceBetween1And100(BuildContext context) =>
      _translate(context, 'enterADrivingExperienceBetween1And100');
  static String pleaseEnterOtp(BuildContext context) =>
      _translate(context, 'pleaseEnterOtp');
  static String pleaseEnterAValid4DigitOtp(BuildContext context) =>
      _translate(context, 'pleaseEnterAValid4DigitOtp');
  static String ageIsRequired(BuildContext context) =>
      _translate(context, 'ageIsRequired');
  static String pleaseEnterAValidNumber(BuildContext context) =>
      _translate(context, 'pleaseEnterAValidNumber');
  static String ageMustBeGreaterThan0(BuildContext context) =>
      _translate(context, 'ageMustBeGreaterThan0');
  static String pleaseEnterARealisticAge(BuildContext context) =>
      _translate(context, 'pleaseEnterARealisticAge');
  static String pleaseAcceptTheTermsAndConditions(BuildContext context) =>
      _translate(context, 'Please accept the terms and conditions');
  static String metroStationIncident(BuildContext context) =>
      _translate(context, 'metroStationIncident');
  static String platform(BuildContext context) =>
      _translate(context, 'platform');
  static String entranceExit(BuildContext context) =>
      _translate(context, 'entranceExit');
  static String insideTheTrain(BuildContext context) =>
      _translate(context, 'insideTheTrain');
  static String stairs(BuildContext context) =>
      _translate(context, 'stairs');
}

// class AppStrings {
//   static const String appName = 'Sovangles';

//   /// Sign Up Screen
//   static const String createYourAccount = 'Create Your Account';
//   static const String signupDesc =
//       'Start your journey toward safer travel and instant alerts.';
//   static const String fullName = 'Full Name';
//   static const String enterFullName = "Enter user's full name";
//   static const String phoneNum = 'Phone Number';
//   static const String enterPhoneNum = 'Enter Phone Number';
//   static const String email = 'Email Address';
//   static const String enterEmail = 'Enter Email Address';
//   static const String password = 'Password';
//   static const String enterPassword = 'Enter Your Password';
//   static const String agreeWith = 'Agree with ';
//   static const String termsAndConditions = 'Terms & Condition';
//   static const String createAccount = 'Create Account';
//   static const String haveAnAccount = 'Have an account? ';
//   static const String dontHaveAnAccount = "Don't Have an account?";
//   static const String login = 'Login';
//   static const String signup = 'Signup';

//   /// verify OTP Screen
//   static const String verify = 'Verify';
//   static const String otpVerification = 'OTP Verification';
//   static const String letsVerifyPhNum = 'Let’s Verify Your Phone Number';
//   static const String weSent =
//       'We sent your code to 123123123, go ahead and enter it below';
//   static const String verifyOTP = 'Verify OTP';
//   static const String iDidntReceive = 'I didn’t receive a code?';
//   static const String resend = 'Resend';
//   static const String yourProfile = 'Your Profile';
//   static const String trackYourContributionsAndSafetyImpact =
//       'Track your contributions and safety impact';
//   static const String logout = 'Logout';
//   static const String deleteAccount = 'Delete Account';
//   static const String logoutDesc = 'Are you sure you want to logout?';
//   static const String deleteAccountDesc =
//       'Are you sure you want to delete your account?';
//   static const String logoutConfirm = 'Yes, Logout';
//   static const String deleteAccountConfirm = 'Yes, Delete Account';
//   static const String logoutCancel = 'No, Cancel';
//   static const String deleteAccountCancel = 'No, Delete Account';
//   static const String overview = 'Overview';
//   static const String settings = 'Settings';
//   static const String generalArea = 'General Area';
//   static const String metroStation = 'Metro Station';
//   static const String nearbyAlerts = 'Nearby Alerts';
//   static const String verifyDesc1 = 'We sent your code to ';
//   static const String verifyDesc2 = " go ahead and enter it below";
//   static const String youCanResendTheCodeIn30Seconds =
//       'You can resend the code in 30 seconds';

//   // bottom bar strings
//   static const String home = 'Home';
//   static const String routes = 'Routes';
//   static const String sos = 'SOS';
//   static const String reports = 'Reports';
//   static const String profile = 'Profile';

//   /// Residence id Screen
//   static const String residenceId = 'Residence ID';
//   static const String verifyId = 'Verify ID';
//   static const String verifyYourIdentity = 'Verify Your Identity';
//   static const String residenceDesc =
//       'To enhance safety and trust, please verify your ID. Your information is securely stored.';
//   static const String whatMethod = 'What method would you prefer to use?';
//   static const String passportNum = 'Passport Number';
//   static const String eg = 'Eg. 123123123';
//   static const String countryOfIssue = 'Country Of Issue';
//   static const String selectCountry = 'Select Country';
//   static const String expiryDate = 'Expiry Date';
//   static const String uploadPassport = 'Upload Passport';
//   static const String skipForNow = 'Skip For now';

//   static const String editProfile = 'Edit Profile';
//   static const String findTheSafestRoute = 'Find The Safest Route';

//   /// Settings Screen
//   static const String profileInformation = 'Profile Information';
//   static const String changePasswords = 'Change Passwords';
//   static const String emergencyContact = "Emergency Contact";
//   static const String helpSupport = 'Help Support';
//   static const String termsAndConditionss = 'Terms and Conditions';
//   static const String privacyPolicy = 'Privacy Policy';
//   static const String notification = 'Notification';
//   static const String logOut = 'Log Out';
//   static const String deletedAccount = 'Deleted Account';
//   static const String setting = 'Setting';
//   static const String accountSetting = 'Account Setting';
//   static const String helpAndSupport = 'Help & Feedback';
//   static const String saveChanges = 'Save';

//   /// Change Password Screen
//   static const String createPassword = 'Create Password';
//   static const String currentPassword = 'Current Password';
//   static const String confirmPassword = 'Confirm Password';
//   static const String newPassword = 'New Password';
//   static const String createNewPassword = 'Create New Password';
//   static const String confirmNewPassword = 'Confirm New Password';
//   static const String enterCurrentPassword = 'Enter your current password';
//   static const String enterNewPassword = 'Enter your new password';
//   static const String enterConfirmNewPassword =
//       'Enter your confirm new password';
//   static const String submit = 'Submit';
//   static const String submitting = 'Submitting...';
//   static const String success = 'Success';
//   static const String passwordChangedSuccessfully =
//       'Password changed successfully!';
//   static const String changePassword = 'Change Password';

//   static const String licenseNum = 'License Number';
//   static const String stateOfIssue = 'State / Region of issue';
//   static const String uploadFront = 'Upload Front Side';
//   static const String uploadBack = 'Upload Back Side';
//   static const String selectState = 'Select State/Region';
//   static const String residenceNum = 'Residence ID Number';
//   static const String uploadPhotoOfId = 'Upload Photo of your ID';

//   /// login screen
//   static const String welcomeBack = 'Welcome Back';
//   static const String loginDesc = 'Sign in to your account';

//   /// Forgot Password
//   static const String forgotPassword = 'Forgot Password';
//   static const String enterRegisteredPhoneNumber =
//       'Enter Registered Phone Number';
//   static const String enterPhoneNumber = 'Enter Phone Number';
//   static const String sendOtp = 'Send OTP';
//   static const String forgotDesc =
//       'Enter your registered number and we’ll send you an OTP to reset your password.';
//   static const String changePasswordDesc =
//       'Create a strong password to secure your account. Use at least 8 characters, including uppercase letters, numbers, and special symbols.';
//   static const String reportSafetyIncident = 'Report Safety Incident';
//   static const String generalIncidentReport = 'General Incident Report';
//   static const String description = 'Description';
//   static const String addLocation = 'Add Location';
//   static const String selectLocationForReport =
//       'Select Location for the Report';
//   static const String select = 'Select';
//   static const String provideDetailsAboutWhatHappened =
//       'Provide Details about what happened';
//   static const String photoEvidenceOptional = 'Photo Evidence (Optional)';
//   static const String addPhotoOfIncident = 'Add Photo of incident.';
//   static const String incidentType = 'Incident Type';
//   static const String post = 'Post';
//   static const String anonymousAndSecure = 'Anonymous & Secure';
//   static const String anonymousAndSecureDesc =
//       'Your report is anonymous and helps build safer routes for everyone. Personal information is never shared publicly.';
//   static const String acceptedFormat = 'Accepted format: PNG,JPG,SVG';

//   static const String maxSize = 'Max Size: 10MB';

//   // Incident Types
//   static const String harassment = 'Harassment';
//   static const String theftRobbery = 'Theft/Robbery';
//   static const String suspicious = 'Suspicious';
//   static const String verbalAbuse = 'Verbal Abuse';
//   static const String intimidation = 'Intimidation';
//   static const String physicalAssault = 'Physical Assault';
//   static const String poorLightingDarkArea = 'Poor Lighting / Dark Area';
//   static const String discrimination = 'Discrimination';
//   static const String stalkingFollowing = 'Stalking / Following';
//   static const String other = 'Other';

//   // SOS screens
//   static const emergencyAlertTitle = "Emergency Alert";
//   static const emergencyAlertDescription =
//       "This will notify your nearby users and your emergency contacts";
//   static const emergencyCountdown =
//       "Sending alert automatically in 10\n seconds";
//   static const emergencyWillDo = "This alert will:";
//   static const notifyNearbyUsers = "Notify users within 1km radius";
//   static const alertEmergencyContacts = "Alert your emergency contacts";
//   static const shareExactLocation = "Share your exact location";
//   static const contactAuthorities = "Automatically contact authorities";

//   static const alertSentSuccessfully = "Alert Sent Successfully";
//   static const alertSentSuccessfullyDescription =
//       "Help is on the way. Stay safe and Visible";
//   static const nearbyUsersNotified = "Nearby Users Notified";
//   static const emergencyContacts = "Emergency Contact's";
//   static const alertActive = "Alert Active";
//   static const alertActiveDescription =
//       "Your location is being shared with responders. The alert will remain active until you're safe.";

//   static const whileYouWait = "While you wait :";

//   static const whileYouWaitDescription1 =
//       "• Stay in a well-lit, public area if possible";
//   static const whileYouWaitDescription2 =
//       "• Keep your phone visible and charged";
//   static const whileYouWaitDescription3 = "• Look for approaching help";
//   static const whileYouWaitDescription4 = "• Call 911 if in immediate danger";

//   static const iAmSafe = "I'm Safe - Cancel Alert";
//   static const keepAlertActiveAndClose = "Keep Alert Active & Close";

//   /// Photo Evidence Picker
//   static const String addPhoto = 'Add Photo of incident';

//   /// Emergency Contact Screen
//   static const String emergencyContactDescription =
//       "Receive notifications when a new message arrives.";
//   static const String howEmergencyContactsWork = "How Emergency Contacts Work";
//   static const String instantlyNotified =
//       "• Instantly notified when you send an emergency alert.";
//   static const String receiveYourRealTimeLocation =
//       "• Receive Your Real-time Location.";

//   static const String noEmergencyContactsAdded = "No Emergency Contacts added";
//   static const String addUpTo3TrustedContactsForEmergencies =
//       "Add up to 3 Trusted contacts for emergencies";
//   static const String addContacts = "Add Contact's";
//   static const String addContact = "Add Contact";
//   static const String addEmergencyContact = "Add Emergency Contact's";

//   static const String addTrustedContact =
//       "Add a trusted contact who will be notified in emergencies";

//   static const String relationship = 'Relationship';
//   static const String cancel = 'Cancel';

//   static const String addContactsMaximumReach = "Add contact’s Maximum Reach";

//   static const String areYouSureYouWantToRemoveThisContact =
//       "Are you sure you want to Remove this Contact?";

//   /// Routes Screen
//   static const String dragTheMap = 'Drag the map to select your location';
//   static const String chooseOnMap = 'Choose on map';
//   static const String myLocation = 'My Location';
//   static const String yourLocation = 'Your Location';
//   static const String createReport = 'Create Report';
//   static const String thankYouForReporting = 'Thank you for reporting!';
//   static const String yourInputMakesSovangelsStrongerStaySafe =
//       'Your input makes Sovangels stronger. Stay safe!';
//   static const String createIncidentReport = 'Create Incident Report';
//   static const String idNotVerifiedPleaseVerifyFirst =
//       'ID not verified. Please verify first. ';
//   static const String verified = 'Verified';
//   static const String notVerified = 'Not Verified';
//   static const String userLevel = 'User Level';
//   static const String yourTrustScoreAffectsTheWeightOfYourReportsAndReviews =
//       'Your trust score affects the weight of your reports and reviews';
//   static const String yourIdIsNotVerifiedPleaseVerifyYourId =
//       'Your ID is not Verified Please Verify Your ID';
//   static const String helpfulVotes = 'Helpful Votes';
//   static const String achievement = 'Achievement';
//   static const String howCanWeHelpYou = 'How can we help you?';
//   static const String nearbyIncidents = 'Nearby Incidents';
//   static const String receiveNotificationsWhenANewMessageArrives =
//       'Receive notifications when a new message arrives.';
//   static const String trustScoreChanges = 'Trust Score Changes';
//   static const String notificationWhenYourTrustScoreChanges =
//       'Notification when your trust score changes';
//   static const String camera = 'Camera';
//   static const String gallery = 'Gallery';
//   static const String addMore = 'Add more';
//   static const String sendAlertNow = 'Send Alert Now';
//   static const String currentLocation = 'Current Location';
// }
