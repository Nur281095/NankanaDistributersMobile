/// Payloads of the `/api/v1/loyalty` endpoints.
class LoyaltyGift {
  const LoyaltyGift({required this.name, required this.points});

  final String name;
  final int points;
}

class LoyaltySummary {
  const LoyaltySummary({
    required this.enabled,
    required this.eligible,
    required this.balance,
    this.reason,
    this.minRedeem = 0,
    this.rupeesPerPoint = 0,
    this.nextGift,
  });

  final bool enabled;
  final bool eligible;
  final String? reason;

  /// May be negative after a reversal.
  final int balance;
  final int minRedeem;
  final int rupeesPerPoint;
  final LoyaltyGift? nextGift;

  /// Balance, gifts and history are shown only in this case.
  bool get isActive => enabled && eligible;

  bool get needsVerification => enabled && reason == 'shop_not_verified';

  factory LoyaltySummary.fromJson(Map<String, dynamic> json) {
    final gift = json['next_gift'];
    return LoyaltySummary(
      enabled: json['enabled'] == true,
      eligible: json['eligible'] == true,
      reason: json['reason'] as String?,
      balance: _asInt(json['balance']),
      minRedeem: _asInt(json['min_redeem']),
      rupeesPerPoint: _asInt(json['rupees_per_point']),
      nextGift: gift is Map
          ? LoyaltyGift(
              name: gift['name'] as String? ?? '',
              points: _asInt(gift['points']),
            )
          : null,
    );
  }
}

class LoyaltyEntry {
  const LoyaltyEntry({
    required this.type,
    required this.points,
    this.note,
    this.orderNumber,
    this.createdAt,
  });

  /// `earn`, `bonus`, `redeem`, `return`, `reversal` or `adjust`.
  final String type;

  /// Signed.
  final int points;
  final String? note;
  final String? orderNumber;
  final DateTime? createdAt;

  String get label => switch (type) {
    'earn' => 'Points earned',
    'bonus' => 'Bonus points',
    'redeem' => 'Points redeemed',
    'return' => 'Points returned',
    'reversal' => 'Points reversed',
    _ => 'Adjustment',
  };

  factory LoyaltyEntry.fromJson(Map<String, dynamic> json) {
    return LoyaltyEntry(
      type: json['type'] as String? ?? 'adjust',
      points: _asInt(json['points']),
      note: json['note'] as String?,
      orderNumber: json['order_number'] as String?,
      createdAt: DateTime.tryParse(
        json['created_at'] as String? ?? '',
      )?.toLocal(),
    );
  }
}

class LoyaltyReward {
  const LoyaltyReward({
    required this.id,
    required this.name,
    required this.points,
    this.imageUrl = '',
  });

  final int id;
  final String name;
  final int points;
  final String imageUrl;
}

int _asInt(Object? value) {
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value) ?? 0;
  return 0;
}
