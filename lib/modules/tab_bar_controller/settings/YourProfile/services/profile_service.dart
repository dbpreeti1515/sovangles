import 'package:sovangels/modules/tab_bar_controller/settings/YourProfile/models/profile_model.dart';

class ProfileService {
  // Simulate API calls with delays
  static Future<ProfileModel> fetchProfile(String userId) async {
    await Future.delayed(const Duration(seconds: 1));

    // Simulate sample data
    return ProfileModel(
      id: userId,
      name: 'Jane Doe',
      email: 'jane.doe@example.com',
      phone: '+1 (555) 123-4567',
      memberSince: DateTime(2024, 3, 15),
      isVerified: false,
      trustScore: 87,
      reportsCount: 23,
      verifiedReportsCount: 19,
      helpfulVotes: 156,
      bio: 'Safety advocate and community helper',
      preferences: ['Safety Alerts', 'Route Updates', 'Community Reports'],
      settings: {
        'notifications': true,
        'locationSharing': true,
        'darkMode': false,
      },
    );
  }

  static Future<ProfileModel> updateProfile(ProfileModel profile) async {
    await Future.delayed(const Duration(seconds: 1));
    return profile;
  }

  static Future<bool> verifyId(String userId) async {
    await Future.delayed(const Duration(seconds: 2));
    return true;
  }

  static Future<bool> updateSettings(
    String userId,
    Map<String, dynamic> settings,
  ) async {
    await Future.delayed(const Duration(milliseconds: 500));
    return true;
  }

  static Future<bool> deleteAccount(String userId) async {
    await Future.delayed(const Duration(seconds: 1));
    return true;
  }
}
