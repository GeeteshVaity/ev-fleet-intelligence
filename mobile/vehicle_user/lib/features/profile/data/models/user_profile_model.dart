class UserProfileModel {
  const UserProfileModel({
    required this.id,
    required this.fullName,
    required this.email,
    this.phone,
    this.role,
    this.onboardingCompleted = false,
    this.onboardingStep,
  });

  final int? id;
  final String fullName;
  final String email;
  final String? phone;
  final String? role;
  final bool onboardingCompleted;
  final int? onboardingStep;

  factory UserProfileModel.fromJson(Map<String, dynamic> json) {
    return UserProfileModel(
      id: (json['id'] as num?)?.toInt(),
      fullName: json['fullName'] as String? ?? '',
      email: json['email'] as String? ?? '',
      phone: json['phone'] as String?,
      role: json['role'] as String?,
      onboardingCompleted: json['onboardingCompleted'] as bool? ?? false,
      onboardingStep: (json['onboardingStep'] as num?)?.toInt(),
    );
  }
}
