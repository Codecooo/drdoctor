/// Derives a display username from an email address (or returns as-is if not an email).
String deriveUsernameFromEmail(String? rawValue, {String fallback = 'Doctor'}) {
  if (rawValue == null) return fallback;
  final trimmed = rawValue.trim();
  if (trimmed.isEmpty) return fallback;
  final atIndex = trimmed.indexOf('@');
  if (atIndex > 0) {
    return trimmed.substring(0, atIndex);
  }
  return trimmed;
}

class AccessTokenResponse {
  const AccessTokenResponse({
    required this.tokenType,
    required this.accessToken,
    required this.expiresIn,
    required this.refreshToken,
  });

  final String tokenType;
  final String accessToken;
  final int expiresIn;
  final String refreshToken;

  factory AccessTokenResponse.fromJson(Map<String, dynamic> json) {
    return AccessTokenResponse(
      tokenType: (json['tokenType'] ?? 'Bearer').toString(),
      accessToken: json['accessToken'] as String,
      expiresIn: int.tryParse(json['expiresIn'].toString()) ?? 3600,
      refreshToken: json['refreshToken'] as String,
    );
  }
}

class UserInfoDto {
  const UserInfoDto({required this.email, required this.isEmailConfirmed});

  final String email;
  final bool isEmailConfirmed;

  String get displayUsername => deriveUsernameFromEmail(email);

  factory UserInfoDto.fromJson(Map<String, dynamic> json) {
    return UserInfoDto(
      email: json['email'] as String,
      isEmailConfirmed: json['isEmailConfirmed'] as bool? ?? false,
    );
  }
}
