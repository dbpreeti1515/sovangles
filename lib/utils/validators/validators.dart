class Validator {
  static String _langCode = 'en'; // default
  /// Call this before using any validator
  static void setLanguage(String lang) {
    _langCode = lang;
  }

  // VALIDATE EMAIL
  static String? validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter your email address';
    }
    final regex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    return !regex.hasMatch(value) ? 'Enter a valid email address' : null;
  }

  // VALIDATE PASSWORD
  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return "Password is required";
    } else if (value.length < 8) {
      return "Password must be at least 8 characters long";
    }
    //  else if (!RegExp(r'(?=.*[A-Z])').hasMatch(value)) {
    //   return 'Password must contain at least one uppercase letter';
    // } else if (!RegExp(r'(?=.*[a-z])').hasMatch(value)) {
    //   return 'Password must contain at least one lowercase letter';
    // } else if (!RegExp(r'(?=.*[0-9])').hasMatch(value)) {
    //   return 'Password must contain at least one number';
    // } else if (!RegExp(r'(?=.*[~`!@#$%^&*()\-_+={}\[\]|\\:;"\<>,./?])')
    //     .hasMatch(value)) {
    //   return 'Password must contain at least one special character';
    // }
    return null;
  }

  // VALIDATE CONTACT NUMBER
  static String? validateContactNo(String? value) {
    if (value!.isEmpty || value.length < 10 || value.length > 20) {
      return "Please enter valid contact no";
    }
    return null;
  }

  // validate Ic number
  static String? validateICNumber(String? value) {
    if (value == null || value.isEmpty) {
      return 'IC number is required';
    }

    // Must be exactly 10 characters
    if (value.length != 12) {
      return 'IC number must be exactly 12 digits';
    }

    // Must be alphanumeric only
    if (!RegExp(r'^[a-zA-Z0-9]+$').hasMatch(value)) {
      return 'IC number must contain only letters and digits';
    }

    return null; // Valid
  }

  // Validate passport Number

  static String? validatePassportNumber(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Passport number is required';
    }

    final cleanedValue = value.trim();

    if (cleanedValue.length < 6 || cleanedValue.length > 9) {
      return 'Passport number must be 6–9 characters.';
    }

    final regex = RegExp(r'^[A-Za-z0-9]+$');
    if (!regex.hasMatch(cleanedValue)) {
      return 'Only letters and numbers allowed';
    }

    return null;
  }

  // VALIDATE CONFIRM PASSWORD
  static String? validateConfirmPassword({
    required String? value,
    required String valController,
  }) {
    if (value == null || value.isEmpty) {
      return 'Please confirm your password';
    }
    if (value != valController) {
      return 'Passwords do not match';
    }
    return null;
  }

  // VALIDATE NULL VALUE
  static String? nullValidator(String? value) {
    if (value == null || value.isEmpty) {
      return "Field cannot be empty";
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
  static String? validateName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return "Please enter name";
    }
    // ✅ allow only single spaces between words
    else if (!RegExp(
      r'^[A-Za-z,.\-]+(?: [A-Za-z,.\-]+)*$',
    ).hasMatch(value.trim())) {
      return "Please enter valid name";
    } else {
      return null;
    }
  }

  // VALIDATE ADDRESS
  static String? validateAddress(String? value) {
    if (value == null || value.trim().isEmpty) {
      return "Please enter address";
    }
    // ✅ Allow letters, numbers, spaces, commas, periods, hyphens, and # (for apartment/unit numbers)
    else if (!RegExp(r'^[A-Za-z0-9\s,.\-#/]+$').hasMatch(value.trim())) {
      return "Please enter a valid address";
    } else {
      return null;
    }
  }

  // VALIDATE CAR SEATS NUMBER
  static String? validateCarSeats(String? value) {
    if (value == null || value.isEmpty) {
      return "Number of seats is required";
    } else if (value.length > 1 ||
        int.parse(value) < 1 ||
        int.parse(value) > 9) {
      return "Enter a seat number between 1 and 9.";
    }
    return null;
  }

  // VALIDATE MANUFACTURING YEAR
  static String? validateYear(String? value) {
    final currentYear = DateTime.now().year;
    if (value == null || value.isEmpty) {
      return "Please enter the manufacturing year.";
    } else if (value.length != 4 || int.tryParse(value) == null) {
      return "Enter a valid 4-digit year (e.g., 2022).";
    } else if (int.parse(value) < 1886 || int.parse(value) > currentYear) {
      return "Enter a year between 1886 and $currentYear.";
    }

    return null;
  }

  // VALIDATE DRIVING EXPERIENCE
  static String? validateDrivingExperience(String? value) {
    if (value == null || value.isEmpty) {
      return "Driving experience is required";
    } else if (value.length > 1 ||
        int.parse(value) < 1 ||
        int.parse(value) > 100) {
      return "Enter a driving experience between 1 and 100.";
    }
    return null;
  }

  // VALIDATE OTP
  static String? validateOtp(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter OTP';
    }
    if (value.length != 4) {
      return 'Please enter valid 4-digit OTP';
    }
    return null;
  }

  static String? validateAge(String? value) {
    if (value == null || value.isEmpty) {
      return "Age is required";
    }

    final age = int.tryParse(value);
    if (age == null) {
      return "Please enter a valid number";
    }

    if (age <= 0) {
      return "Age must be greater than 0";
    }

    if (age > 120) {
      return "Please enter a realistic age";
    }
    return null;
  }
}
