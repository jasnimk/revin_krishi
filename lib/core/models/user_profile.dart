class UserProfile {
  final String name;
  final String phone;
  final String farmLocation;
  final double farmSize; // in acres
  final String primaryCrop;
  final String farmingExperience; // years

  const UserProfile({
    required this.name,
    required this.phone,
    required this.farmLocation,
    required this.farmSize,
    required this.primaryCrop,
    required this.farmingExperience,
  });

  // Convert to JSON for storage
  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'phone': phone,
      'farmLocation': farmLocation,
      'farmSize': farmSize,
      'primaryCrop': primaryCrop,
      'farmingExperience': farmingExperience,
    };
  }

  // Create from JSON
  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      name: json['name'] ?? '',
      phone: json['phone'] ?? '',
      farmLocation: json['farmLocation'] ?? '',
      farmSize: (json['farmSize'] ?? 0).toDouble(),
      primaryCrop: json['primaryCrop'] ?? '',
      farmingExperience: json['farmingExperience'] ?? '',
    );
  }

  // Create empty profile
  factory UserProfile.empty() {
    return const UserProfile(
      name: '',
      phone: '',
      farmLocation: '',
      farmSize: 0,
      primaryCrop: '',
      farmingExperience: '',
    );
  }

  bool get isEmpty => name.isEmpty;

  @override
  String toString() {
    return 'UserProfile(name: $name, phone: $phone, farmLocation: $farmLocation, farmSize: $farmSize, primaryCrop: $primaryCrop, farmingExperience: $farmingExperience)';
  }
}
