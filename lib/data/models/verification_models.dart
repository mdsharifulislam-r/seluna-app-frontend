class VerificationStatusModel {
  final bool verified;
  final bool identityVerified;
  final bool ageVerified;
  final String verificationStatus;
  final String? verificationDeclineReason;

  /// Why Veriff declined or asked for a resubmission, ready to show.
  final String? verificationDeclineDetail;
  final String? verificationProvider;
  final DateTime? verifiedAt;
  final bool canRetry;
  final bool canRequestManualReview;

  const VerificationStatusModel({
    required this.verified,
    required this.identityVerified,
    required this.ageVerified,
    required this.verificationStatus,
    this.verificationDeclineReason,
    this.verificationDeclineDetail,
    this.verificationProvider,
    this.verifiedAt,
    required this.canRetry,
    required this.canRequestManualReview,
  });

  bool get isApproved =>
      verificationStatus == 'approved' || (identityVerified && ageVerified);

  bool get isPending => verificationStatus == 'pending';

  bool get isUnderReview =>
      verificationStatus == 'review' ||
      verificationStatus == 'manual_review_requested';

  factory VerificationStatusModel.fromJson(Map<String, dynamic> j) {
    return VerificationStatusModel(
      verified: j['verified'] == true,
      identityVerified: j['identity_verified'] == true || j['identityVerified'] == true,
      ageVerified: j['age_verified'] == true || j['ageVerified'] == true,
      verificationStatus:
          (j['verification_status'] ?? j['verificationStatus'] ?? 'none')
              .toString(),
      verificationDeclineReason:
          (j['verification_decline_reason'] ?? j['verificationDeclineReason'])
              ?.toString(),
      verificationDeclineDetail:
          (j['verification_decline_detail'] ?? j['verificationDeclineDetail'])
              ?.toString(),
      verificationProvider:
          (j['verification_provider'] ?? j['verificationProvider'])?.toString(),
      verifiedAt: j['verified_at'] != null
          ? DateTime.tryParse(j['verified_at'].toString())
          : null,
      canRetry: j['can_retry'] == true,
      canRequestManualReview: j['can_request_manual_review'] == true,
    );
  }

  VerificationStatusModel copyWith({
    bool? verified,
    bool? identityVerified,
    bool? ageVerified,
    String? verificationStatus,
    String? verificationDeclineReason,
    String? verificationDeclineDetail,
    String? verificationProvider,
    DateTime? verifiedAt,
    bool? canRetry,
    bool? canRequestManualReview,
  }) {
    return VerificationStatusModel(
      verified: verified ?? this.verified,
      identityVerified: identityVerified ?? this.identityVerified,
      ageVerified: ageVerified ?? this.ageVerified,
      verificationStatus: verificationStatus ?? this.verificationStatus,
      verificationDeclineReason:
          verificationDeclineReason ?? this.verificationDeclineReason,
      verificationDeclineDetail:
          verificationDeclineDetail ?? this.verificationDeclineDetail,
      verificationProvider: verificationProvider ?? this.verificationProvider,
      verifiedAt: verifiedAt ?? this.verifiedAt,
      canRetry: canRetry ?? this.canRetry,
      canRequestManualReview:
          canRequestManualReview ?? this.canRequestManualReview,
    );
  }
}

class VerificationSessionModel {
  final String url;
  final String sessionId;

  const VerificationSessionModel({
    required this.url,
    required this.sessionId,
  });

  factory VerificationSessionModel.fromJson(Map<String, dynamic> j) {
    return VerificationSessionModel(
      url: (j['url'] ?? '').toString(),
      sessionId: (j['session_id'] ?? j['sessionId'] ?? '').toString(),
    );
  }
}
