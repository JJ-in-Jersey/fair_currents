class UserProfile {
  final String? uid;

  final String firstName;
  final String lastName;
  final String email;

  final String? boatName;
  final int? boatYear;
  final String? boatMakeModel;

  final String? homeport;
  final double? latitude;
  final double? longitude;

  final String? avatarImageUrl;
  final String? boatImageUrl;

  const UserProfile({
    this.uid,
    required this.firstName,
    required this.lastName,
    required this.email,
    this.boatName,
    this.boatYear,
    this.boatMakeModel,
    this.homeport,
    this.latitude,
    this.longitude,
    this.avatarImageUrl,
    this.boatImageUrl,
  });

  String get fullName => '$firstName $lastName';
}