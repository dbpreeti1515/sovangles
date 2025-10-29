class ProfileModel {
  final String id;
  final String name;
  final String email;
  final String? phone;
  final String? profileImage;
  final DateTime memberSince;
  final bool isVerified;
  final int trustScore;
  final int reportsCount;
  final int verifiedReportsCount;
  final int helpfulVotes;
  final String? bio;
  final List<String> preferences;
  final Map<String, dynamic> settings;

  ProfileModel({
    required this.id,
    required this.name,
    required this.email,
    this.phone,
    this.profileImage,
    required this.memberSince,
    this.isVerified = false,
    this.trustScore = 0,
    this.reportsCount = 0,
    this.verifiedReportsCount = 0,
    this.helpfulVotes = 0,
    this.bio,
    this.preferences = const [],
    this.settings = const {},
  });

  // Factory constructor for creating from JSON
  factory ProfileModel.fromJson(Map<String, dynamic> json) {
    return ProfileModel(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      phone: json['phone'],
      profileImage: json['profileImage'],
      memberSince: DateTime.parse(
        json['memberSince'] ?? DateTime.now().toIso8601String(),
      ),
      isVerified: json['isVerified'] ?? false,
      trustScore: json['trustScore'] ?? 0,
      reportsCount: json['reportsCount'] ?? 0,
      verifiedReportsCount: json['verifiedReportsCount'] ?? 0,
      helpfulVotes: json['helpfulVotes'] ?? 0,
      bio: json['bio'],
      preferences: List<String>.from(json['preferences'] ?? []),
      settings: Map<String, dynamic>.from(json['settings'] ?? {}),
    );
  }

  // Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'profileImage': profileImage,
      'memberSince': memberSince.toIso8601String(),
      'isVerified': isVerified,
      'trustScore': trustScore,
      'reportsCount': reportsCount,
      'verifiedReportsCount': verifiedReportsCount,
      'helpfulVotes': helpfulVotes,
      'bio': bio,
      'preferences': preferences,
      'settings': settings,
    };
  }

  // Copy with method for updating specific fields
  ProfileModel copyWith({
    String? id,
    String? name,
    String? email,
    String? phone,
    String? profileImage,
    DateTime? memberSince,
    bool? isVerified,
    int? trustScore,
    int? reportsCount,
    int? verifiedReportsCount,
    int? helpfulVotes,
    String? bio,
    List<String>? preferences,
    Map<String, dynamic>? settings,
  }) {
    return ProfileModel(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      profileImage: profileImage ?? this.profileImage,
      memberSince: memberSince ?? this.memberSince,
      isVerified: isVerified ?? this.isVerified,
      trustScore: trustScore ?? this.trustScore,
      reportsCount: reportsCount ?? this.reportsCount,
      verifiedReportsCount: verifiedReportsCount ?? this.verifiedReportsCount,
      helpfulVotes: helpfulVotes ?? this.helpfulVotes,
      bio: bio ?? this.bio,
      preferences: preferences ?? this.preferences,
      settings: settings ?? this.settings,
    );
  }

  // Helper methods
  String get memberSinceFormatted {
    final months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${months[memberSince.month - 1]} ${memberSince.year}';
  }

  double get trustScorePercentage => trustScore / 100.0;

  String get verificationStatus => isVerified ? 'Verified' : 'Not Verified';

  bool get hasHighTrustScore => trustScore >= 80;

  bool get isActiveUser => reportsCount > 0 || helpfulVotes > 0;
}
