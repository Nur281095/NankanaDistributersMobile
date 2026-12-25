import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/session_controller.dart';
import '../../../core/network/api_endpoints.dart';
import '../../../core/network/network_providers.dart';
import '../../../core/theme/theme.dart';

class ProfileAvatar extends ConsumerWidget {
  const ProfileAvatar({
    super.key,
    required this.initials,
    required this.size,
    required this.textStyle,
    this.preview,
  });

  final String initials;
  final double size;
  final TextStyle textStyle;
  final Uint8List? preview;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionControllerProvider);
    final photo = session.user?.profilePhoto;
    final token = session.token;
    final fallback = Center(child: Text(initials, style: textStyle));
    Widget image = fallback;

    if (preview case final bytes?) {
      image = Image.memory(
        bytes,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => fallback,
      );
    } else if (photo != null && token != null) {
      final baseUrl = ref.watch(appConfigProvider).apiBaseUrl;
      image = Image.network(
        '$baseUrl${ApiEndpoints.authProfilePhoto(photo)}',
        headers: {'Authorization': 'Bearer $token'},
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => fallback,
      );
    }

    return SizedBox.square(
      dimension: size,
      child: ClipOval(
        child: ColoredBox(color: AppColors.accentOrange, child: image),
      ),
    );
  }
}
