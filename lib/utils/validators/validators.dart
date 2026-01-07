import 'package:flutter/material.dart';
import 'package:sovangels/utils/constants/app_strings.dart';

class Validator {
  // default
  /// Call this before using any validator
  static void setLanguage(String lang) {}

  // VALIDATE EMAIL
  static String? validateEmail(String? value, BuildContext context) {
    if (value == null || value.trim().isEmpty) {
      return AppStrings.pleaseEnterYourEmailAddress(context);
    }
    final email = value.trim().toLowerCase();
    // Basic structure check
    final basicRegex = RegExp(
      r'^[a-zA-Z0-9](?:[a-zA-Z0-9._%+-]{0,62}[a-zA-Z0-9])?@'
      r'(?:[a-zA-Z0-9-]+\.)+[a-zA-Z]{2,}$',
    );
    if (!basicRegex.hasMatch(email)) {
      return AppStrings.enterAValidEmailAddress(context);
    }
    // :white_tick: Allowed TLDs (extend as needed)
    const allowedTlds = [
      'com',
      'in',
      'org',
      'net',
      'edu',
      'gov',
      'co',
      'co.in',
    ];
    final domain = email.split('@').last;
    final isValidTld = allowedTlds.any((tld) => domain.endsWith('.$tld'));
    if (!isValidTld) {
      return AppStrings.enterAValidEmailAddress(context);
    }
    return null;
  }

  // VALIDATE PASSWORD
  static String? validatePassword(String? value, BuildContext context) {
    if (value == null || value.isEmpty) {
      return AppStrings.passwordIsRequired(context);
    } else if (value.length < 8) {
      return AppStrings.passwordMustBeAtLeast8CharactersLong(context);
    } else if (value.length > 16) {
      return AppStrings.passwordMustBeLessThan16CharactersLong(context);
    } else if (!RegExp(r'(?=.*[A-Z])').hasMatch(value)) {
      return AppStrings.passwordMustContainAtLeastOneUppercaseLetter(context);
    } else if (!RegExp(r'(?=.*[a-z])').hasMatch(value)) {
      return AppStrings.passwordMustContainAtLeastOneLowercaseLetter(context);
    } else if (!RegExp(r'(?=.*[0-9])').hasMatch(value)) {
      return AppStrings.passwordMustContainAtLeastOneNumber(context);
    } else if (!RegExp(
      r'(?=.*[~`!@#$%^&*()\-_+={}\[\]|\\:;"\<>,./?])',
    ).hasMatch(value)) {
      return AppStrings.passwordMustContainAtLeastOneSpecialCharacter(context);
    }
    return null;
  }

  // VALIDATE CONTACT NUMBER
  static String? validateContactNo(String? value, BuildContext context) {
    if (value == null || value.isEmpty) {
      return AppStrings.pleaseEnterValidPhoneNumber(context);
    }

    // Check only digits 0–9
    final digitOnly = RegExp(r'^[0-9]+$');
    if (!digitOnly.hasMatch(value)) {
      return AppStrings.phoneNumberShouldContainDigitsOnly(context);
    }

    // Must be exactly 10 digits (you can change this)
    if (value.length != 10) {
      return AppStrings.phoneNumberMustBe10DigitsLong(context);
    }

    return null;
  }

  // validate Ic number
  static String? validateICNumber(String? value, BuildContext context) {
    if (value == null || value.isEmpty) {
      return AppStrings.icNumberIsRequired(context);
    }

    // Must be exactly 10 characters
    if (value.length != 12) {
      return AppStrings.icNumberMustBeExactly12Digits(context);
    }

    // Must be alphanumeric only
    if (!RegExp(r'^[a-zA-Z0-9]+$').hasMatch(value)) {
      return AppStrings.icNumberMustContainOnlyLettersAndDigits(context);
    }

    return null; // Valid
  }

  // Validate passport Number

  static String? validatePassportNumber(String? value, BuildContext context) {
    if (value == null || value.trim().isEmpty) {
      return AppStrings.passportNumberIsRequired(context);
    }

    final cleanedValue = value.trim();

    if (cleanedValue.length < 6 || cleanedValue.length > 9) {
      return AppStrings.passportNumberMustBe6To9Characters(context);
    }

    final regex = RegExp(r'^[A-Za-z0-9]+$');
    if (!regex.hasMatch(cleanedValue)) {
      return AppStrings.onlyLettersAndNumbersAllowed(context);
    }

    return null;
  }

  // VALIDATE CONFIRM PASSWORD
  static String? validateConfirmPassword({
    required String? value,
    required String valController,
    required BuildContext context,
  }) {
    if (value == null || value.isEmpty) {
      return AppStrings.pleaseConfirmYourPassword(context);
    }
    if (value != valController) {
      return AppStrings.passwordsDoNotMatch(context);
    }
    return null;
  }

  // VALIDATE NULL VALUE
  static String? nullValidator(String? value, BuildContext context) {
    if (value == null || value.isEmpty) {
      return AppStrings.fieldCannotBeEmpty(context);
    }
    return null;
  }

  // VALIDATE QUERY
  static String? validateQuery(String? value, BuildContext context) {
    if (value == null || value.isEmpty) {
      return AppStrings.pleaseDescribeYourIssueSoWeCanHelpYouBetter(context);
    }
    if (value.length < 10) {
      return AppStrings.issueMustBeAtLeast10CharactersLong(context);
    }
    return null;
  }

  // VALIDATE NAME -- No Special Characters Allowed, No Numbers Allowed, Min 2 Characters
  // static String? validateName(String? value) {
  //   if (value == null || value.isEmpty) {
  //     return "Name is required";
  //   } else if (value.length < 4 || value.length > 20) {
  //     return "Name must be between 4 and 20 characters long";
  //   } else if (!RegExp(r'^[a-zA-Z][a-zA-Z ]+$').hasMatch(value)) {
  //     return "Unvalid Name";
  //   }
  //   return null;
  // }
  static String? validateName(String? value, BuildContext context) {
    if (value == null || value.trim().isEmpty) {
      return AppStrings.pleaseEnterName(context);
    }
    // ✅ allow only single spaces between words
    else if (!RegExp(
      r'^[A-Za-z,.\-]+(?: [A-Za-z,.\-]+)*$',
    ).hasMatch(value.trim())) {
      return AppStrings.pleaseEnterValidName(context);
    } else if (value.length <= 3) {
      return AppStrings.nameMustBeAtLeast3CharactersLong(context);
    } else {
      return null;
    }
  }

  // VALIDATE ADDRESS
  static String? validateAddress(String? value, BuildContext context) {
    if (value == null || value.trim().isEmpty) {
      return AppStrings.pleaseEnterAddress(context);
    }
    // ✅ Allow letters, numbers, spaces, commas, periods, hyphens, and # (for apartment/unit numbers)
    else if (!RegExp(r'^[A-Za-z0-9\s,.\-#/]+$').hasMatch(value.trim())) {
      return AppStrings.pleaseEnterAValidAddress(context);
    } else {
      return null;
    }
  }

  // VALIDATE CAR SEATS NUMBER
  static String? validateCarSeats(String? value, BuildContext context) {
    if (value == null || value.isEmpty) {
      return AppStrings.numberOfSeatsIsRequired(context);
    } else if (value.length > 1 ||
        int.parse(value) < 1 ||
        int.parse(value) > 9) {
      return AppStrings.enterASeatNumberBetween1And9(context);
    }
    return null;
  }

  // VALIDATE MANUFACTURING YEAR
  static String? validateYear(String? value, BuildContext context) {
    final currentYear = DateTime.now().year;
    if (value == null || value.isEmpty) {
      return AppStrings.pleaseEnterTheManufacturingYear(context);
    } else if (value.length != 4 || int.tryParse(value) == null) {
      return AppStrings.enterAValid4DigitYear(context);
    } else if (int.parse(value) < 1886 || int.parse(value) > currentYear) {
      return AppStrings.enterAYearBetween1886And(context);
    }

    return null;
  }

  // VALIDATE DRIVING EXPERIENCE
  static String? validateDrivingExperience(
    String? value,
    BuildContext context,
  ) {
    if (value == null || value.isEmpty) {
      return AppStrings.drivingExperienceIsRequired(context);
    } else if (value.length > 1 ||
        int.parse(value) < 1 ||
        int.parse(value) > 100) {
      return AppStrings.enterADrivingExperienceBetween1And100(context);
    }
    return null;
  }

  // VALIDATE OTP
  static String? validateOtp(String? value, BuildContext context) {
    if (value == null || value.isEmpty) {
      return AppStrings.pleaseEnterOtp(context);
    }
    if (value.length != 4) {
      return AppStrings.pleaseEnterAValid4DigitOtp(context);
    }
    return null;
  }

  static String? validateAge(String? value, BuildContext context) {
    if (value == null || value.isEmpty) {
      return AppStrings.ageIsRequired(context);
    }

    final age = int.tryParse(value);
    if (age == null) {
      return AppStrings.pleaseEnterAValidNumber(context);
    }

    if (age <= 0) {
      return AppStrings.ageMustBeGreaterThan0(context);
    }

    if (age > 120) {
      return AppStrings.pleaseEnterARealisticAge(context);
    }
    return null;
  }

  
}
