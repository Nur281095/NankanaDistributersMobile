import '../../../core/network/api_client.dart';
import '../../../core/network/api_endpoints.dart';
import '../models/account_models.dart';

/// Delivery-area state of an address's saved pin.
class AddressLocation {
  const AddressLocation({
    required this.areaStatus,
    this.adminNote,
    this.locationRevision,
  });

  /// `inside`, `outside`, `location_missing`, `pending`, `approved` or
  /// `rejected`.
  final String areaStatus;
  final String? adminNote;

  /// Absent on coverage request responses that carry no new revision.
  final int? locationRevision;

  /// The admin's answer to show, or null when there is no route request.
  String? get requestLabel => switch (areaStatus) {
    'pending' => 'Pending',
    'approved' => 'Approved',
    'rejected' => 'Not approved',
    _ => null,
  };

  static AddressLocation fromData(Object? raw) {
    final json = raw is Map ? raw : const <String, Object?>{};
    final note = '${json['admin_note'] ?? ''}'.trim();
    return AddressLocation(
      areaStatus: '${json['area_status'] ?? ''}',
      adminNote: note.isEmpty ? null : note,
      locationRevision: int.tryParse('${json['location_revision']}'),
    );
  }
}

/// Authenticated address book — `/api/v1/addresses`.
class AddressApi {
  AddressApi(this._client);

  final ApiClient _client;

  Future<List<SavedAddress>> list() async {
    final response = await _client.get<List<SavedAddress>>(
      ApiEndpoints.addresses,
      fromData: (raw) {
        if (raw is! List) {
          throw FormatException(
            'Expected addresses list, got ${raw.runtimeType}',
          );
        }
        return raw
            .whereType<Map>()
            .map((item) => mapAddress(Map<String, dynamic>.from(item)))
            .toList();
      },
    );
    return response.data;
  }

  Future<SavedAddress> getById(String id) async {
    final response = await _client.get<SavedAddress>(
      ApiEndpoints.address(_requireId(id)),
      fromData: (raw) {
        if (raw is! Map) {
          throw FormatException(
            'Expected address object, got ${raw.runtimeType}',
          );
        }
        return mapAddress(Map<String, dynamic>.from(raw));
      },
    );
    return response.data;
  }

  Future<SavedAddress> create({
    String? label,
    required String name,
    required String phone,
    required String address,
    String? city,
    String? area,
    bool isDefault = false,
  }) async {
    final response = await _client.post<SavedAddress>(
      ApiEndpoints.addresses,
      data: {
        if (label != null && label.trim().isNotEmpty) 'label': label.trim(),
        'name': name.trim(),
        'phone': phone.trim(),
        'address': address.trim(),
        if (city != null && city.trim().isNotEmpty) 'city': city.trim(),
        if (area != null && area.trim().isNotEmpty) 'area': area.trim(),
        'is_default': isDefault,
      },
      fromData: (raw) {
        if (raw is! Map) {
          throw FormatException(
            'Expected address object, got ${raw.runtimeType}',
          );
        }
        return mapAddress(Map<String, dynamic>.from(raw));
      },
    );
    return response.data;
  }

  Future<SavedAddress> update(
    String id, {
    String? label,
    required String name,
    required String phone,
    required String address,
    String? city,
    String? area,
    bool isDefault = false,
  }) async {
    final response = await _client.put<SavedAddress>(
      ApiEndpoints.address(_requireId(id)),
      data: {
        'label': label?.trim().isNotEmpty == true ? label!.trim() : null,
        'name': name.trim(),
        'phone': phone.trim(),
        'address': address.trim(),
        'city': city?.trim().isNotEmpty == true ? city!.trim() : null,
        'area': area?.trim().isNotEmpty == true ? area!.trim() : null,
        'is_default': isDefault,
      },
      fromData: (raw) {
        if (raw is! Map) {
          throw FormatException(
            'Expected address object, got ${raw.runtimeType}',
          );
        }
        return mapAddress(Map<String, dynamic>.from(raw));
      },
    );
    return response.data;
  }

  Future<void> delete(String id) async {
    await _client.delete<Object?>(
      ApiEndpoints.address(_requireId(id)),
      fromData: (_) => null,
    );
  }

  /// Saves the delivery pin and returns the server's view of it.
  Future<AddressLocation> saveLocation(
    String id, {
    required double latitude,
    required double longitude,
    required double accuracy,
    required DateTime capturedAt,
  }) async {
    final response = await _client.put<AddressLocation>(
      ApiEndpoints.addressLocation(_requireId(id)),
      data: {
        'latitude': latitude,
        'longitude': longitude,
        if (accuracy > 0) 'gps_accuracy_m': accuracy,
        'captured_at': capturedAt.toUtc().toIso8601String(),
      },
      fromData: AddressLocation.fromData,
    );
    return response.data;
  }

  Future<AddressLocation> getLocation(String id) async {
    final response = await _client.get<AddressLocation>(
      ApiEndpoints.addressLocation(_requireId(id)),
      fromData: AddressLocation.fromData,
    );
    return response.data;
  }

  /// Asks the admin to add the address's saved pin to the delivery route.
  Future<AddressLocation> requestCoverage(
    String id, {
    required int locationRevision,
    String? note,
  }) async {
    final trimmed = note?.trim() ?? '';
    final response = await _client.post<AddressLocation>(
      ApiEndpoints.addressCoverageRequests(_requireId(id)),
      data: {
        'location_revision': locationRevision,
        if (trimmed.isNotEmpty) 'customer_note': trimmed,
      },
      fromData: AddressLocation.fromData,
    );
    return response.data;
  }

  static SavedAddress mapAddress(Map<String, dynamic> json) {
    final street = (json['address'] as String?)?.trim() ?? '';
    final city = (json['city'] as String?)?.trim() ?? '';
    final area = (json['area'] as String?)?.trim() ?? '';
    final cityArea = [
      if (area.isNotEmpty) area,
      if (city.isNotEmpty) city,
    ].join(', ');

    return SavedAddress(
      id: '${_asIntOrNull(json['id']) ?? json['id']}',
      label: (json['label'] as String?)?.trim().isNotEmpty == true
          ? (json['label'] as String).trim()
          : 'Address',
      contactName: (json['name'] as String?)?.trim() ?? '',
      phone: (json['phone'] as String?)?.trim() ?? '',
      street: street,
      city: city,
      area: area,
      addressBlock: cityArea.isEmpty ? street : '$street\n$cityArea',
      isDefault: json['is_default'] as bool? ?? false,
    );
  }

  static int _requireId(String raw) {
    final id = int.tryParse(raw.trim());
    if (id == null) throw FormatException('Invalid address id: $raw');
    return id;
  }

  static int? _asIntOrNull(Object? value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is num) return value.toInt();
    if (value is String) return int.tryParse(value);
    return null;
  }
}
