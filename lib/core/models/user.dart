/// Customer user from auth/profile endpoints.
class User {
  const User({
    required this.id,
    required this.name,
    required this.phone,
    required this.status,
    this.email,
    this.area,
    this.shopName,
    this.profilePhoto,
    this.emailVerifiedAt,
    this.createdAt,
    this.canEditHomeLayout = false,
    this.shopVerificationStatus = 'unverified',
    this.accountType = 'shop',
    this.mustChangePassword = false,
    this.phoneVerified = true,
  });

  final int id;
  final String name;
  final String phone;
  final String status;
  final String? email;
  final String? area;
  final String? shopName;
  final String? profilePhoto;
  final DateTime? emailVerifiedAt;
  final DateTime? createdAt;
  final bool canEditHomeLayout;

  /// `unverified`, `pending`, `verified`, `rejected` or `revoked`.
  final String shopVerificationStatus;

  /// `shop` or `customer`; a missing value means shop.
  final String accountType;

  /// Set while the user still has an admin-issued temporary password.
  final bool mustChangePassword;

  /// A missing value means verified, so older servers never prompt.
  final bool phoneVerified;

  bool get isActive => status == 'active';

  bool get isCustomer => accountType == 'customer';

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: _asInt(json['id']),
      name: json['name'] as String? ?? '',
      phone: json['phone'] as String? ?? '',
      status: json['status'] as String? ?? 'active',
      email: json['email'] as String?,
      area: json['area'] as String?,
      shopName: json['shop_name'] as String?,
      profilePhoto: json['profile_photo'] as String?,
      emailVerifiedAt: _asDateTime(json['email_verified_at']),
      createdAt: _asDateTime(json['created_at']),
      canEditHomeLayout: json['can_edit_home_layout'] == true,
      shopVerificationStatus:
          json['shop_verification_status'] as String? ?? 'unverified',
      accountType: json['account_type'] as String? ?? 'shop',
      mustChangePassword: json['must_change_password'] == true,
      phoneVerified: json['phone_verified'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'phone': phone,
      'status': status,
      'email': email,
      'area': area,
      'shop_name': shopName,
      'profile_photo': profilePhoto,
      'email_verified_at': emailVerifiedAt?.toIso8601String(),
      'created_at': createdAt?.toIso8601String(),
      'can_edit_home_layout': canEditHomeLayout,
      'shop_verification_status': shopVerificationStatus,
      'account_type': accountType,
      'must_change_password': mustChangePassword,
      'phone_verified': phoneVerified,
    };
  }
}

/// Login/register payload: Sanctum token + user.
class AuthTokenResult {
  const AuthTokenResult({
    required this.token,
    required this.tokenType,
    required this.user,
  });

  final String token;
  final String tokenType;
  final User user;

  factory AuthTokenResult.fromJson(Map<String, dynamic> json) {
    final userRaw = json['user'];
    if (userRaw is! Map) {
      throw FormatException('Expected user object in auth response');
    }
    return AuthTokenResult(
      token: json['token'] as String? ?? '',
      tokenType: json['token_type'] as String? ?? 'Bearer',
      user: User.fromJson(Map<String, dynamic>.from(userRaw)),
    );
  }
}

int _asInt(Object? value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.parse(value);
  throw FormatException('Expected int, got ${value.runtimeType}');
}

DateTime? _asDateTime(Object? value) {
  if (value == null) return null;
  if (value is DateTime) return value;
  if (value is String && value.isNotEmpty) {
    return DateTime.tryParse(value);
  }
  return null;
}
