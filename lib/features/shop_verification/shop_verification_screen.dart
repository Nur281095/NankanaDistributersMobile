import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/auth/session_controller.dart';
import '../../core/network/api_exception.dart';
import '../../core/network/error_presenter.dart';
import '../../core/theme/theme.dart';
import '../../core/widgets/buttons/app_button.dart';
import '../../core/widgets/navigation/app_top_bar.dart';
import '../auth/data/auth_controller.dart';
import '../auth/delete_account_confirmation_sheet.dart';
import '../auth/logout_confirmation_sheet.dart';
import '../auth/widgets/auth_text_field.dart';
import 'data/shop_verification_api.dart';

/// GPS fixes less precise than this are rejected (matches the server limit).
const double kMaxGpsAccuracyMeters = 100;

/// The server rejects photos larger than this.
const int _maxPhotoBytes = 5 * 1024 * 1024;

typedef ShopPhoto = ({Uint8List bytes, String filename});

typedef ShopLocation = ({
  double latitude,
  double longitude,
  double accuracy,
  DateTime capturedAt,
  bool isMocked,
});

enum ShopDeviceFix { none, appSettings, locationSettings }

/// A camera or location problem with user-facing copy.
class ShopDeviceException implements Exception {
  const ShopDeviceException(this.message, {this.fix = ShopDeviceFix.none});

  final String message;
  final ShopDeviceFix fix;
}

/// Camera and location access. Overridden in widget tests.
class ShopVerificationDevice {
  const ShopVerificationDevice();

  /// Set while the camera is open, so that a photo lost to an Android activity
  /// restart is only recovered if it came from this screen's camera and not
  /// from a gallery pick elsewhere in the app.
  static const _cameraPendingKey = 'shop_verification_camera_pending';

  /// Returns null if the user cancels.
  Future<ShopPhoto?> takePhoto() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_cameraPendingKey, true);
    try {
      final file = await ImagePicker().pickImage(
        source: ImageSource.camera,
        preferredCameraDevice: CameraDevice.rear,
        maxWidth: 1280,
        maxHeight: 1280,
        imageQuality: 82,
        requestFullMetadata: false,
      );
      return file == null ? null : _read(file);
    } on PlatformException catch (error) {
      if (error.code.startsWith('camera_access')) {
        throw const ShopDeviceException(
          'Camera permission is off. Allow it in Settings to take the photo.',
          fix: ShopDeviceFix.appSettings,
        );
      }
      rethrow;
    } finally {
      await prefs.remove(_cameraPendingKey);
    }
  }

  Future<ShopPhoto?> retrieveLostPhoto() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return null;
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool(_cameraPendingKey) != true) return null;
    await prefs.remove(_cameraPendingKey);
    final lost = await ImagePicker().retrieveLostData();
    final file = lost.file;
    return file == null ? null : _read(file);
  }

  Future<ShopLocation> currentLocation() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw const ShopDeviceException(
        'GPS is off. Turn on location and try again.',
        fix: ShopDeviceFix.locationSettings,
      );
    }
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied) {
      throw const ShopDeviceException(
        'Location permission is needed to verify your shop.',
      );
    }
    if (permission == LocationPermission.deniedForever) {
      throw const ShopDeviceException(
        'Location permission is off. Allow it in Settings.',
        fix: ShopDeviceFix.appSettings,
      );
    }
    final position = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.best,
        timeLimit: Duration(seconds: 20),
      ),
    );
    return (
      latitude: position.latitude,
      longitude: position.longitude,
      accuracy: position.accuracy,
      capturedAt: position.timestamp,
      isMocked: position.isMocked,
    );
  }

  Future<void> openSettings(ShopDeviceFix fix) async {
    if (fix == ShopDeviceFix.locationSettings) {
      await Geolocator.openLocationSettings();
    } else if (fix == ShopDeviceFix.appSettings) {
      await Geolocator.openAppSettings();
    }
  }

  static Future<ShopPhoto> _read(XFile file) async {
    final name = file.name.toLowerCase();
    final supported = ['.jpg', '.jpeg', '.png'].any(name.endsWith);
    return (
      bytes: await file.readAsBytes(),
      filename: supported ? file.name : 'shop.jpg',
    );
  }
}

final shopVerificationDeviceProvider = Provider<ShopVerificationDevice>(
  (ref) => const ShopVerificationDevice(),
);

class ShopVerificationScreen extends ConsumerStatefulWidget {
  const ShopVerificationScreen({super.key, this.gate = false});

  /// Set while an unverified shop may use nothing else in the app.
  final bool gate;

  @override
  ConsumerState<ShopVerificationScreen> createState() =>
      _ShopVerificationScreenState();
}

class _ShopVerificationScreenState extends ConsumerState<ShopVerificationScreen>
    with WidgetsBindingObserver {
  final _shopName = TextEditingController();

  ShopVerification? _verification;
  String? _loadError;
  String? _refreshError;
  bool _refreshing = false;

  ShopPhoto? _photo;
  ShopLocation? _location;
  bool _takingPhoto = false;
  bool _locating = false;
  bool _submitting = false;
  bool _uploadFailed = false;

  bool _nameError = false;
  String? _photoError;
  String? _locationError;
  String? _submitError;
  ShopDeviceFix _photoFix = ShopDeviceFix.none;
  ShopDeviceFix _locationFix = ShopDeviceFix.none;

  ShopVerificationDevice get _device =>
      ref.read(shopVerificationDeviceProvider);

  bool get _isCustomer =>
      ref.watch(sessionControllerProvider).user?.isCustomer == true;

  bool get _busy => _takingPhoto || _locating || _submitting;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _shopName.text = ref.read(sessionControllerProvider).user?.shopName ?? '';
    unawaited(_load());
    unawaited(_recoverPhoto());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _shopName.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Also fires on return from the camera, which `_refresh` ignores.
    if (widget.gate && state == AppLifecycleState.resumed) {
      unawaited(_refresh());
    }
  }

  /// Picks up a staff decision; refreshing the profile opens the gate.
  Future<void> _refresh() async {
    if (_refreshing || _busy) return;
    if (_verification == null) return _load();
    setState(() {
      _refreshing = true;
      _refreshError = null;
    });
    try {
      final latest = await ref.read(shopVerificationApiProvider).status();
      if (!mounted || _busy) return;
      final previous = _verification;
      if (latest.status != previous?.status ||
          latest.reason != previous?.reason) {
        if (previous?.status == 'pending') {
          _photo = null;
          _location = null;
          _uploadFailed = false;
        }
        _apply(latest);
      }
      await _refreshProfile();
    } catch (error) {
      if (!mounted) return;
      setState(() => _refreshError = presentApiError(error));
    } finally {
      if (mounted) setState(() => _refreshing = false);
    }
  }

  Future<void> _load() async {
    setState(() => _loadError = null);
    try {
      final verification = await ref.read(shopVerificationApiProvider).status();
      if (!mounted) return;
      _apply(verification);
      final user = ref.read(sessionControllerProvider).user;
      if (user?.shopVerificationStatus != verification.status) {
        unawaited(_refreshProfile());
      }
    } catch (error) {
      if (!mounted) return;
      setState(() => _loadError = presentApiError(error));
    }
  }

  void _apply(ShopVerification verification) {
    final name = verification.shopName;
    if (name != null && name.isNotEmpty) _shopName.text = name;
    setState(() => _verification = verification);
  }

  /// Keeps the account hub status in step; a failure only leaves it stale.
  Future<void> _refreshProfile() async {
    try {
      await ref.read(authControllerProvider).refreshProfile();
    } catch (_) {}
  }

  Future<void> _recoverPhoto() async {
    try {
      final photo = await _device.retrieveLostPhoto();
      if (!mounted || photo == null) return;
      _usePhoto(photo);
    } catch (_) {
      // Nothing to recover; the user can take the photo again.
    }
  }

  void _usePhoto(ShopPhoto photo) {
    final valid =
        photo.bytes.isNotEmpty && photo.bytes.length <= _maxPhotoBytes;
    setState(() {
      if (valid) _photo = photo;
      _photoError = valid ? null : 'Photo is too large. Please take it again.';
      _photoFix = ShopDeviceFix.none;
      _uploadFailed = false;
      _submitError = null;
    });
  }

  Future<void> _takePhoto() async {
    setState(() {
      _takingPhoto = true;
      _photoError = null;
      _photoFix = ShopDeviceFix.none;
    });
    try {
      final photo = await _device.takePhoto();
      if (!mounted || photo == null) return;
      _usePhoto(photo);
    } on ShopDeviceException catch (error) {
      if (!mounted) return;
      setState(() {
        _photoError = error.message;
        _photoFix = error.fix;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _photoError = 'Could not open the camera. Try again.');
    } finally {
      if (mounted) setState(() => _takingPhoto = false);
    }
  }

  Future<void> _getLocation() async {
    setState(() {
      _locating = true;
      _location = null;
      _locationError = null;
      _locationFix = ShopDeviceFix.none;
    });
    try {
      final location = await _device.currentLocation();
      if (!mounted) return;
      final String? problem;
      if (location.isMocked &&
          defaultTargetPlatform == TargetPlatform.android) {
        problem =
            'Mock location detected. Turn off mock location apps and retry.';
      } else if (location.accuracy > kMaxGpsAccuracyMeters) {
        problem =
            'Location is only accurate to ${location.accuracy.round()} m. '
            'It must be within ${kMaxGpsAccuracyMeters.round()} m. Turn on '
            'precise location, move near a door or outside, and retry.';
      } else {
        problem = null;
      }
      setState(() {
        _locationError = problem;
        _location = problem == null ? location : null;
        _uploadFailed = false;
        _submitError = null;
      });
    } on ShopDeviceException catch (error) {
      if (!mounted) return;
      setState(() {
        _locationError = error.message;
        _locationFix = error.fix;
      });
    } catch (_) {
      if (!mounted) return;
      setState(
        () => _locationError = 'Could not get your location. Please try again.',
      );
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  Future<void> _submit() async {
    final name = _shopName.text.trim();
    final photo = _photo;
    final location = _location;
    setState(() {
      _nameError = name.isEmpty;
      if (photo == null) _photoError = 'Take a photo of your shop.';
      if (location == null) {
        _locationError ??= 'Add your current location.';
      }
      _submitError = null;
    });
    if (name.isEmpty || photo == null || location == null) return;

    setState(() => _submitting = true);
    final api = ref.read(shopVerificationApiProvider);
    try {
      await api.submit(
        shopName: name,
        photoBytes: photo.bytes,
        filename: photo.filename,
        latitude: location.latitude,
        longitude: location.longitude,
        gpsAccuracyMeters: location.accuracy,
        capturedAt: location.capturedAt,
      );
      if (!mounted) return;
      _apply(
        ShopVerification(
          status: 'pending',
          shopName: name,
          submittedAt: DateTime.now(),
        ),
      );
      unawaited(_refreshProfile());
    } catch (error) {
      // A 422 can mean an earlier attempt reached the server after all.
      if (error is ValidationException) {
        try {
          final current = await api.status();
          if (!mounted) return;
          if (current.status == 'pending' || current.status == 'verified') {
            _apply(current);
            unawaited(_refreshProfile());
            return;
          }
        } catch (_) {
          // Fall through and show the original error.
        }
      }
      if (!mounted) return;
      setState(() {
        _uploadFailed = true;
        _submitError = presentApiError(error);
      });
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final verification = _verification;

    if (widget.gate) {
      // A push refreshes the profile; fetch the reason that goes with it.
      ref.listen(
        sessionControllerProvider.select((s) => s.user?.shopVerificationStatus),
        (_, status) {
          if (status != null && status != _verification?.status) {
            unawaited(_refresh());
          }
        },
      );
    }

    final Widget body;
    if (verification != null) {
      body = ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          if (widget.gate) ...[
            Text(
              'Verify your shop to use the app',
              style: AppTypography.h3(color: palette.textInk),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.lg),
          ],
          ...switch (verification.status) {
            'pending' => [
              _StatusCard(
                icon: Icons.hourglass_top,
                color: palette.brandPrimary,
                title: widget.gate ? 'Under review' : 'Verification pending',
                message: _isCustomer
                    ? 'We are reviewing your shop. You stay a customer until it '
                          'is approved.'
                    : 'We are reviewing your shop. You will be notified.',
                shopName: verification.shopName,
              ),
            ],
            'verified' => [
              _StatusCard(
                icon: Icons.verified_outlined,
                color: palette.brandPrimary,
                title: 'Shop verified',
                message:
                    'Your shop is approved. To change its location, contact '
                    'support.',
                shopName: verification.shopName,
              ),
            ],
            _ => _form(verification),
          },
          if (widget.gate &&
              (verification.status == 'pending' ||
                  verification.status == 'verified')) ...[
            const SizedBox(height: AppSpacing.lg),
            ..._problem(_refreshError, ShopDeviceFix.none),
            AppButton(
              label: 'Refresh',
              icon: Icons.refresh,
              isLoading: _refreshing,
              onPressed: _refreshing ? null : _refresh,
            ),
          ],
        ],
      );
    } else if (_loadError != null) {
      body = Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(_loadError!, textAlign: TextAlign.center),
              const SizedBox(height: AppSpacing.lg),
              AppButton(label: 'Try again', onPressed: _load),
            ],
          ),
        ),
      );
    } else {
      body = Center(
        child: CircularProgressIndicator(color: palette.brandPrimary),
      );
    }

    return Scaffold(
      backgroundColor: palette.pageBackgroundCool,
      appBar: widget.gate
          ? AppBar(
              automaticallyImplyLeading: false,
              title: const Text('Shop Verification'),
            )
          : AppBackTopBar(
              title: _isCustomer ? 'Apply as a shop' : 'Shop Verification',
            ),
      body: SafeArea(top: false, child: body),
      bottomNavigationBar: widget.gate
          ? SafeArea(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  TextButton(
                    onPressed: () => showLogoutConfirmation(context),
                    child: const Text('Log out'),
                  ),
                  TextButton(
                    onPressed: () => showDeleteAccountConfirmation(context),
                    child: Text(
                      'Delete account',
                      style: TextStyle(color: palette.danger),
                    ),
                  ),
                ],
              ),
            )
          : null,
    );
  }

  List<Widget> _form(ShopVerification verification) {
    final palette = AppPalette.of(context);
    final declined =
        verification.status == 'rejected' || verification.status == 'revoked';
    final reason = verification.reason?.trim() ?? '';
    final photo = _photo;
    final location = _location;

    return [
      if (declined)
        _StatusCard(
          icon: Icons.error_outline,
          color: palette.danger,
          title: verification.status == 'rejected'
              ? 'Verification rejected'
              : 'Verification revoked',
          message: reason.isEmpty
              ? 'Please submit your shop details again.'
              : 'Reason: $reason',
        )
      else
        const Text(
          'Stand at your shop, take a photo of it and add your location.',
        ),
      if (_isCustomer) ...[
        const SizedBox(height: AppSpacing.sm),
        const Text('You stay a customer until your application is approved.'),
      ],
      const SizedBox(height: AppSpacing.lg),
      AuthTextField(
        label: 'Shop name',
        controller: _shopName,
        leadingIcon: Icons.storefront_outlined,
        requiredMark: true,
        maxLength: 150,
        readOnly: _submitting,
        hasError: _nameError,
        errorText: 'Enter your shop name.',
        onChanged: (_) {
          if (_nameError) setState(() => _nameError = false);
        },
      ),
      const SizedBox(height: AppSpacing.lg),
      if (photo != null) ...[
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Image.memory(
            photo.bytes,
            height: 200,
            width: double.infinity,
            fit: BoxFit.cover,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
      ],
      AppButton(
        label: photo == null ? 'Take shop photo' : 'Retake photo',
        icon: Icons.camera_alt_outlined,
        variant: AppButtonVariant.secondary,
        isLoading: _takingPhoto,
        onPressed: _busy ? null : _takePhoto,
      ),
      ..._problem(_photoError, _photoFix),
      const SizedBox(height: AppSpacing.lg),
      if (location != null) ...[
        Text('Location added (accurate to ${location.accuracy.round()} m)'),
        const SizedBox(height: AppSpacing.sm),
      ],
      AppButton(
        label: location == null ? 'Use current location' : 'Update location',
        icon: Icons.my_location,
        variant: AppButtonVariant.secondary,
        isLoading: _locating,
        onPressed: _busy ? null : _getLocation,
      ),
      ..._problem(_locationError, _locationFix),
      const SizedBox(height: AppSpacing.xl),
      ..._problem(_submitError, ShopDeviceFix.none),
      const SizedBox(height: AppSpacing.sm),
      AppButton(
        label: _uploadFailed
            ? 'Retry upload'
            : declined
            ? 'Resubmit'
            : 'Submit',
        variant: AppButtonVariant.brandFilled,
        isLoading: _submitting,
        onPressed: _busy ? null : _submit,
      ),
    ];
  }

  List<Widget> _problem(String? message, ShopDeviceFix fix) {
    if (message == null) return const [];
    return [
      const SizedBox(height: AppSpacing.xs),
      Text(
        message,
        style: AppTypography.caption(color: AppPalette.of(context).danger),
      ),
      if (fix != ShopDeviceFix.none)
        TextButton(
          onPressed: () => _device.openSettings(fix),
          child: const Text('Open settings'),
        ),
    ];
  }
}

class _StatusCard extends StatelessWidget {
  const _StatusCard({
    required this.icon,
    required this.color,
    required this.title,
    required this.message,
    this.shopName,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String message;
  final String? shopName;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: palette.borderDefault),
        boxShadow: AppShadows.soft,
      ),
      child: Column(
        children: [
          Icon(icon, size: 40, color: color),
          const SizedBox(height: AppSpacing.md),
          Text(
            title,
            style: AppTypography.h4(color: palette.textInk),
            textAlign: TextAlign.center,
          ),
          if (shopName != null && shopName!.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              shopName!,
              style: AppTypography.bodySemibold(color: palette.textInk),
              textAlign: TextAlign.center,
            ),
          ],
          const SizedBox(height: AppSpacing.sm),
          Text(
            message,
            style: AppTypography.bodyRegular(color: palette.textSecondary),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
