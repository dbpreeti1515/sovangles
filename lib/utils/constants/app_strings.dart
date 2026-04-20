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
  static String pending(BuildContext context) => _translate(context, 'pending');

  // --- Bottom Bar & Home Screen ---
  static String home(BuildContext context) => _translate(context, 'home');
  static String routes(BuildContext context) => _translate(context, 'routes');
  static String chat(BuildContext context) => _translate(context, 'sosChat');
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
  static String youCanResendTheCodeIn(BuildContext context) =>
      _translate(context, 'youCanResendTheCodeIn');
  static String seconds(BuildContext context) => _translate(context, 'seconds');
  static String continueText(BuildContext context) =>
      _translate(context, 'continueText');

  // --- Profile & Settings Screen ---
  static String yourProfile(BuildContext context) =>
      _translate(context, 'yourProfile');
  static String trackYourContributionsAndSafetyImpact(BuildContext context) =>
      _translate(context, 'trackYourContributionsAndSafetyImpact');
  static String logout(BuildContext context) => _translate(context, 'logout');

  static String logoutDesc(BuildContext context) =>
      _translate(context, 'logoutDesc');
  static String deleteAccountDesc(BuildContext context) =>
      _translate(context, 'deleteAccountDesc');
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
  static String logOut(BuildContext context) => _translate(context, 'logOut');
  static String deleteAccount(BuildContext context) =>
      _translate(context, 'deleteAccount');
  static String setting(BuildContext context) => _translate(context, 'setting');
  static String accountSetting(BuildContext context) =>
      _translate(context, 'accountSetting');
  static String helpAndSupport(BuildContext context) =>
      _translate(context, 'helpAndSupport');
  static String thankYouForReachingOut(BuildContext context) =>
      _translate(context, 'thankYouForReachingOut');
  static String returnToHome(BuildContext context) =>
      _translate(context, 'returnToHome');
  static String
  weHaveReceivedYourMessageAndWillGetBackToYouSoonYourFeedbackIsImportantToUs(
    BuildContext context,
  ) => _translate(
    context,
    'weHaveReceivedYourMessageAndWillGetBackToYouSoonYourFeedbackIsImportantToUs',
  );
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
  static String fromCommunity(BuildContext context) =>
      _translate(context, 'fromCommunity');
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
  static String haveAnyQuery(BuildContext context) =>
      _translate(context, 'haveAnyQuery');
  static String writeUs(BuildContext context) => _translate(context, 'writeUs');
  static String yes(BuildContext context) => _translate(context, 'yes');
  // --- Change Password Screen ---
  static String createPassword(BuildContext context) =>
      _translate(context, 'createPassword');
  static String currentPassword(BuildContext context) =>
      _translate(context, 'currentPassword');
  static String confirmPassword(BuildContext context) =>
      _translate(context, 'confirmPassword');
  static String enterConfirmPassword(BuildContext context) =>
      _translate(context, 'enterConfirmPassword');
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
  static String verifyNewNumberDesc1(BuildContext context) =>
      _translate(context, 'verifyNewNumberDesc1');
  static String verifyNewNumberDesc2(BuildContext context) =>
      _translate(context, 'verifyNewNumberDesc2');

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
  static String incidentArea(BuildContext context) =>
      _translate(context, 'incidentArea');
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
  static String myCurrentLocation(BuildContext context) =>
      _translate(context, 'myCurrentLocation');
  static String unableToFetchCurrentLocation(BuildContext context) =>
      _translate(context, 'unableToFetchCurrentLocation');
  static String pleaseEnableLocationServicesToContinue(BuildContext context) =>
      _translate(context, 'pleaseEnableLocationServicesToContinue');
  static String pleaseEnableLocationPermissionFromSettings(
    BuildContext context,
  ) => _translate(context, 'pleaseEnableLocationPermissionFromSettings');
  static String unableToShareLocation(BuildContext context) =>
      _translate(context, 'unableToShareLocation');
  static String somethingWentWrong(BuildContext context) =>
      _translate(context, 'somethingWentWrong');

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
  static String emergencyAlertAlreadyActive(BuildContext context) =>
      _translate(context, 'emergencyAlertAlreadyActive');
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
  static String chooseCurrentLocation(BuildContext context) =>
      _translate(context, 'chooseCurrentLocation');
  static String moreFromRecentHistory(BuildContext context) =>
      _translate(context, 'moreFromRecentHistory');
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
  static String chooseYourLocation(BuildContext context) =>
      _translate(context, 'chooseYourLocation');
  static String whereTo(BuildContext context) => _translate(context, 'whereTo');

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

  // --- Validators ---
  static String pleaseEnterYourEmailAddress(BuildContext context) =>
      _translate(context, 'pleaseEnterYourEmailAddress');
  static String enterAValidEmailAddress(BuildContext context) =>
      _translate(context, 'enterAValidEmailAddress');
  static String passwordIsRequired(BuildContext context) =>
      _translate(context, 'passwordIsRequired');
  static String passwordMustBeAtLeast8CharactersLong(BuildContext context) =>
      _translate(context, 'passwordMustBeAtLeast8CharactersLong');
  static String passwordMustContainAtLeastOneUppercaseLetter(
    BuildContext context,
  ) => _translate(context, 'passwordMustContainAtLeastOneUppercaseLetter');
  static String passwordMustContainAtLeastOneLowercaseLetter(
    BuildContext context,
  ) => _translate(context, 'passwordMustContainAtLeastOneLowercaseLetter');
  static String passwordMustContainAtLeastOneNumber(BuildContext context) =>
      _translate(context, 'passwordMustContainAtLeastOneNumber');
  static String passwordMustContainAtLeastOneSpecialCharacter(
    BuildContext context,
  ) => _translate(context, 'passwordMustContainAtLeastOneSpecialCharacter');
  static String pleaseEnterValidPhoneNumber(BuildContext context) =>
      _translate(context, 'pleaseEnterValidPhoneNumber');
  static String phoneNumberShouldContainDigitsOnly(BuildContext context) =>
      _translate(context, 'phoneNumberShouldContainDigitsOnly');
  static String phoneNumberMustBe10DigitsLong(BuildContext context) =>
      _translate(context, 'phoneNumberMustBe10DigitsLong');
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
      _translate(context, 'pleaseAcceptTheTermsAndConditions');
  static String metroStationIncident(BuildContext context) =>
      _translate(context, 'metroStationIncident');
  static String platform(BuildContext context) =>
      _translate(context, 'platform');
  static String entranceExit(BuildContext context) =>
      _translate(context, 'entranceExit');
  static String insideTheTrain(BuildContext context) =>
      _translate(context, 'insideTheTrain');
  static String stairs(BuildContext context) => _translate(context, 'stairs');

  // --- Bottom Sheet ---
  static String remove(BuildContext context) => _translate(context, 'remove');
  static String no(BuildContext context) => _translate(context, 'no');

  // --- Emergency Contact Screen List---
  static String parents(BuildContext context) => _translate(context, 'parents');
  static String spouse(BuildContext context) => _translate(context, 'spouse');
  static String friend(BuildContext context) => _translate(context, 'friend');
  static String colleague(BuildContext context) =>
      _translate(context, 'colleague');
  static String others(BuildContext context) => _translate(context, 'others');

  // --- SOS Screen ---
  static String alertSent(BuildContext context) =>
      _translate(context, 'alertSent');
  static String secondsAgo(BuildContext context) =>
      _translate(context, 'secondsAgo');

  // --- Chat List Screen ---
  static String chatWithTheUserWhomYouTrust(BuildContext context) =>
      _translate(context, 'chatWithTheUserWhomYouTrust');
  static String requestChat(BuildContext context) =>
      _translate(context, 'requestChat');
  static String acceptdChat(BuildContext context) =>
      _translate(context, 'acceptedChat');

  // --- Alert Bottomsheet ---
  static String acceptChat(BuildContext context) =>
      _translate(context, 'acceptChat');
  static String requestSent(BuildContext context) =>
      _translate(context, 'requestSent');
  static String openChat(BuildContext context) =>
      _translate(context, 'openChat');
  static String startChat(BuildContext context) =>
      _translate(context, 'startChat');
  static String noRequestsFound(BuildContext context) =>
      _translate(context, 'noRequestsFound');
  static String rejected(BuildContext context) =>
      _translate(context, 'rejected');

  // --- Chat Detail Screen ---
  static String iAmSafeDescription(BuildContext context) =>
      _translate(context, 'iAmSafeDescription');
  static String report(BuildContext context) => _translate(context, 'report');
  static String reasonForReport(BuildContext context) =>
      _translate(context, 'reasonForReport');
  static String writeYourReasonHere(BuildContext context) =>
      _translate(context, 'writeYourReasonHere');
  static String reportsAreConfidential(BuildContext context) =>
      _translate(context, 'reportsAreConfidential');
  static String reportUser(BuildContext context) =>
      _translate(context, 'reportUser');
  static String block(BuildContext context) => _translate(context, 'block');

  static String areYouSureYouWantToBlockThisUser(BuildContext context) =>
      _translate(context, 'areYouSureYouWantToBlockThisUser');
  static String blockUser(BuildContext context) =>
      _translate(context, 'blockUser');
  static String userBlockedSuccessfully(BuildContext context) =>
      _translate(context, 'userBlockedSuccessfully');

  // --- Map Screen ---
  static String tapCloserToRouteToReportIncident(BuildContext context) =>
      _translate(context, 'tapCloserToRouteToReportIncident');
  static String routeChangedNavigationUpdated(BuildContext context) =>
      _translate(context, 'routeChangedNavigationUpdated');
  static String routeSelectedTapAgainToReportIncident(BuildContext context) =>
      _translate(context, 'routeSelectedTapAgainToReportIncident');
  static String failedToRequestLocationPermission(BuildContext context) =>
      _translate(context, 'failedToRequestLocationPermission');
  static String locationPermissionRequired(BuildContext context) =>
      _translate(context, 'locationPermissionRequired');
  static String alertIsAlreadyActivated(BuildContext context) =>
      _translate(context, 'alertIsAlreadyActivated');
  static String refreshLocation(BuildContext context) =>
      _translate(context, 'refreshLocation');
  static String idVerified(BuildContext context) =>
      _translate(context, 'idVerified');
  static String noResultsFound(BuildContext context) =>
      _translate(context, 'noResultsFound');
  static String nameMustBeAtLeast3CharactersLong(BuildContext context) =>
      _translate(context, 'nameMustBeAtLeast3CharactersLong');
  static String passwordMustBeLessThan16CharactersLong(BuildContext context) =>
      _translate(context, 'passwordMustBeLessThan16CharactersLong');
  static String failedToGetCurrentLocation(BuildContext context) =>
      _translate(context, 'failedToGetCurrentLocation');
  static String pleaseSelectBothPickupAndDestinationLocations(
    BuildContext context,
  ) => _translate(context, 'pleaseSelectBothPickupAndDestinationLocations');
  static String noRoutesFoundBetweenSelectedLocations(BuildContext context) =>
      _translate(context, 'noRoutesFoundBetweenSelectedLocations');
  static String failedToFetchRoutes(BuildContext context) =>
      _translate(context, 'failedToFetchRoutes');
  static String noRoutesAvailable(BuildContext context) =>
      _translate(context, 'noRoutesAvailable');
  static String selectedRouteIsNoLongerAvailable(BuildContext context) =>
      _translate(context, 'selectedRouteIsNoLongerAvailable');
  static String locationServicesDisabled(BuildContext context) =>
      _translate(context, 'locationServicesDisabled');
  static String routeUpdatedToMatchYourCurrentDirection(BuildContext context) =>
      _translate(context, 'routeUpdatedToMatchYourCurrentDirection');
  static String youAreGoingTheWrongWayNoRouteAvailableToYourDestination(
    BuildContext context,
  ) => _translate(
    context,
    'youAreGoingTheWrongWayNoRouteAvailableToYourDestination',
  );
  static String privacyPolicyNotFound(BuildContext context) =>
      _translate(context, 'privacyPolicyNotFound');
  static String termsAndConditionsNotFound(BuildContext context) =>
      _translate(context, 'termsAndConditionsNotFound');
  static String retry(BuildContext context) => _translate(context, 'retry');
  static String languageChangedSuccessfully(BuildContext context) =>
      _translate(context, 'languageChangedSuccessfully');
  static String areYouSureYouWantToChangeLanguage(BuildContext context) =>
      _translate(context, 'areYouSureYouWantToChangeLanguage');

  // --- Help and Support Screen ---
  static String pleaseDescribeYourIssueSoWeCanHelpYouBetter(
    BuildContext context,
  ) => _translate(context, 'pleaseDescribeYourIssueSoWeCanHelpYouBetter');
  static String issueMustBeAtLeast10CharactersLong(BuildContext context) =>
      _translate(context, 'issueMustBeAtLeast10CharactersLong');

  // --- Report Incident Screen ---
  static String pleaseSelectLocation(BuildContext context) =>
      _translate(context, 'pleaseSelectLocation');
  static String pleaseSelectIncidentArea(BuildContext context) =>
      _translate(context, 'pleaseSelectIncidentArea');
  static String pleaseSelectIncidentType(BuildContext context) =>
      _translate(context, 'pleaseSelectIncidentType');
  static String pleaseSelectPhotoEvidence(BuildContext context) =>
      _translate(context, 'pleaseSelectPhotoEvidence');
  static String pleaseEnterDescription(BuildContext context) =>
      _translate(context, 'pleaseEnterDescription');
  static String descriptionTooShort(BuildContext context) =>
      _translate(context, 'descriptionTooShort');

  // --- Choose Location Map Screen ---
  static String confirmLocation(BuildContext context) =>
      _translate(context, 'confirmLocation');

  // --- Veriff Web View Screen ---
  static String identityVerificationNotCompleted(BuildContext context) =>
      _translate(context, 'identityVerificationNotCompleted');

  // --- Reports Screen ---
  static String youCanSelectAMaximumOf3Images(BuildContext context) =>
      _translate(context, 'youCanSelectAMaximumOf3Images');

  static String identityVerificationTitle(BuildContext context) =>
      _translate(context, 'identityVerificationTitle');

  // --- Notification Screen ---
  static String
  notificationsAreDisabledEnableNotificationPermissionToReceiveAlerts(
    BuildContext context,
  ) => _translate(
    context,
    'notificationsAreDisabledEnableNotificationPermissionToReceiveAlerts',
  );
  static String enableNotifications(BuildContext context) =>
      _translate(context, 'enableNotifications');

  static String logoutUnavailable(BuildContext context) =>
      _translate(context, 'logoutUnavailable');

  static String logoutBlockedDueToActiveAlert(BuildContext context) =>
      _translate(context, 'logoutBlockedDueToActiveAlert');

  static String gotIt(BuildContext context) => _translate(context, 'gotIt');

  static String deleteAccountUnavailable(BuildContext context) =>
      _translate(context, 'deleteAccountUnavailable');

  static String deleteAccountBlockedDueToActiveAlert(BuildContext context) =>
      _translate(context, 'deleteAccountBlockedDueToActiveAlert');

  static String writeYourMessageHere(BuildContext context) =>
      _translate(context, 'writeYourMessageHere');

  static String maxImageLimitReached(BuildContext context) =>
      _translate(context, 'maxImageLimitReached');
  static String pullDownToRefresh(BuildContext context) =>
      _translate(context, 'pullDownToRefresh');

  static String cannotAddYourOwnPhoneNumber(BuildContext context) =>
      _translate(context, 'cannotAddYourOwnPhoneNumber');

  static String phoneNumberAlreadyExistsInEmergencyContacts(
    BuildContext context,
  ) => _translate(context, 'phoneNumberAlreadyExistsInEmergencyContacts');

  static String search(BuildContext context) => _translate(context, 'search');
  // --- Internet Connectivity ---
  static String pleaseCheckYourInternetConnectionAndTryAgain(
    BuildContext context,
  ) => _translate(
    context,
    'pleaseCheckYourInternetConnectionAndTryAgain',
    defaultValue: 'Please check your internet connection and try again',
  );
  static String noInternetConnection(BuildContext context) => _translate(
    context,
    'noInternetConnection',
    defaultValue: 'No Internet Connection',
  );
  static String searchMetroStation(BuildContext context) =>
      _translate(context, 'searchMetroStation');

  // --- Profile Controller ---
  static String sessionExpired(BuildContext context) =>
      _translate(context, 'sessionExpired');
  static String logoutSuccess(BuildContext context) =>
      _translate(context, 'logoutSuccess');
  static String failedToPickImage(BuildContext context) =>
      _translate(context, 'failedToPickImage');

  // --- Map Screen ---
  static String cycling(BuildContext context) => _translate(context, 'cycling');
  static String walking(BuildContext context) => _translate(context, 'walking');
  static String fromYourLocation(BuildContext context) =>
      _translate(context, 'fromYourLocation');
  static String routeEstimate(BuildContext context) =>
      _translate(context, 'routeEstimate');

  static String noWalkingRoutesFoundBetweenSelectedLocations(
    BuildContext context,
  ) => _translate(context, 'noWalkingRoutesFoundBetweenSelectedLocations');
  static String noBicycleFriendlyRoutesAvailableForThisPath(
    BuildContext context,
  ) => _translate(context, 'noBicycleFriendlyRoutesAvailableForThisPath');
  static String noPublicTransportRoutesFoundForThisRoute(
    BuildContext context,
  ) => _translate(context, 'noPublicTransportRoutesFoundForThisRoute');
  static String theRouteIsTooLongToBeProcessed(BuildContext context) =>
      _translate(context, 'theRouteIsTooLongToBeProcessed');
  static String somethingWentWrongWithTheRouteRequestPleaseTryAgain(
    BuildContext context,
  ) => _translate(
    context,
    'somethingWentWrongWithTheRouteRequestPleaseTryAgain',
  );
  static String routeServiceIsTemporarilyUnavailablePleaseTryAgainLater(
    BuildContext context,
  ) => _translate(
    context,
    'routeServiceIsTemporarilyUnavailablePleaseTryAgainLater',
  );
  static String routeAccessWasDeniedPleaseCheckAppPermissions(
    BuildContext context,
  ) => _translate(context, 'routeAccessWasDeniedPleaseCheckAppPermissions');
  static String aTemporaryErrorOccurredPleaseTryAgain(BuildContext context) =>
      _translate(context, 'aTemporaryErrorOccurredPleaseTryAgain');
  static String unableToFetchRoutesAtTheMoment(BuildContext context) =>
      _translate(context, 'unableToFetchRoutesAtTheMoment');
  static String weCouldntFindOneOfTheSelectedLocationsPleaseTryAgain(
    BuildContext context,
  ) => _translate(
    context,
    'weCouldntFindOneOfTheSelectedLocationsPleaseTryAgain',
  );
  static String tooManyStopsWereAddedToThisRoute(BuildContext context) =>
      _translate(context, 'tooManyStopsWereAddedToThisRoute');
  static String alertIsActiveRouteSearchIsDisabled(BuildContext context) =>
      _translate(context, 'alertIsActiveRouteSearchIsDisabled');

  static String pressAgainToExit(BuildContext context) =>
      _translate(context, 'pressAgainToExit');

  static String editLocations(BuildContext context) =>
      _translate(context, 'editLocations');

  static String start(BuildContext context) => _translate(context, 'start');
  static String destination(BuildContext context) =>
      _translate(context, 'destination');
  static String noProfileData(BuildContext context) =>
      _translate(context, 'noProfileData');
  static String unableToLoadProfileInformation(BuildContext context) =>
      _translate(context, 'unableToLoadProfileInformation');
  static String memberSince(BuildContext context) =>
      _translate(context, 'memberSince');
  static String sosHasBeenCancelled(BuildContext context) =>
      _translate(context, 'sosHasBeenCancelled');
  static String chatHasEnded(BuildContext context) =>
      _translate(context, 'chatHasEnded');
  static String noIncidentTypesAvailable(BuildContext context) =>
      _translate(context, 'noIncidentTypesAvailable');

  static String myReports(BuildContext context) =>
      _translate(context, 'myReports');

  static String trust(BuildContext context) => _translate(context, 'trust');
  static String delete(BuildContext context) => _translate(context, 'delete');
  static String fetchingLocation(BuildContext context) =>
      _translate(context, 'fetchingLocation');
  static String deleteReport(BuildContext context) =>
      _translate(context, 'deleteReport');
  static String deleteReportDesc(BuildContext context) =>
      _translate(context, 'deleteReportDesc');
  static String noReportsYet(BuildContext context) =>
      _translate(context, 'noReportsYet');
  static String noReportsFound(BuildContext context) =>
      _translate(context, 'noReportsFound');
}
