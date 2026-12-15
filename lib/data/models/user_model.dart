class UserModel {
  final String? id;
  final String? name;
  final String? email;
  final String? token;
  final String? profileImage;
  final bool identityVerified;
  final bool ageVerified;
  final String verificationStatus;
  final bool verificationRequired;

  UserModel({
    this.id,
    this.name,
    this.email,
    this.token,
    this.profileImage,
    this.identityVerified = false,
    this.ageVerified = false,
    this.verificationStatus = 'none',
    this.verificationRequired = false,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as String?,
      name: json['name'] as String?,
      email: json['email'] as String?,
      token: json['token'] as String?,
      profileImage: json['profileImage'] as String?,
      identityVerified: json['identityVerified'] == true,
      ageVerified: json['ageVerified'] == true,
      verificationStatus: json['verificationStatus'] as String? ?? 'none',
      verificationRequired: json['verificationRequired'] == true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'token': token,
      'profileImage': profileImage,
      'identityVerified': identityVerified,
      'ageVerified': ageVerified,
      'verificationStatus': verificationStatus,
      'verificationRequired': verificationRequired,
    };
  }

  UserModel copyWith({
    String? id,
    String? name,
    String? email,
    String? token,
    String? profileImage,
    bool? identityVerified,
    bool? ageVerified,
    String? verificationStatus,
    bool? verificationRequired,
  }) {
    return UserModel(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      token: token ?? this.token,
      profileImage: profileImage ?? this.profileImage,
      identityVerified: identityVerified ?? this.identityVerified,
      ageVerified: ageVerified ?? this.ageVerified,
      verificationStatus: verificationStatus ?? this.verificationStatus,
      verificationRequired: verificationRequired ?? this.verificationRequired,
    );
  }
}
