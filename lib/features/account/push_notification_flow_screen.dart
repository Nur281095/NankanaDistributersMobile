import 'package:flutter/material.dart';

import '../../core/theme/theme.dart';
import '../../core/widgets/navigation/app_top_bar.dart';

/// Dev/annotation screen documenting the push-notification opt-in flow —
/// Figma `4:350`. Reachable from Account → Developer Tools only; not part
/// of the customer-facing navigation.
class PushNotificationFlowScreen extends StatelessWidget {
  const PushNotificationFlowScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppPalette.of(context).pageBackgroundCool,
      appBar: const AppBackTopBar(title: 'Push Notification Flow'),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              color: AppPalette.of(context).alertBannerBg,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: AppPalette.of(context).alertBannerBorder,
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.info_outline,
                  size: 18,
                  color: AppPalette.of(context).brandDark,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    'Developer reference for how push registration should '
                    'behave. Nothing on this screen makes real network '
                    'calls.',
                    style: AppTypography.bodyRegular(
                      color: AppPalette.of(context).textSecondary,
                    ),
                    softWrap: true,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          const _StepCard(
            number: 1,
            title: 'Login',
            body:
                'The customer signs in successfully and lands on the '
                'Home tab. The app checks whether a push token has already '
                'been registered for this device.',
            icon: Icons.login,
          ),
          const SizedBox(height: AppSpacing.lg),
          const _StepCard(
            number: 2,
            title: 'OS Permission Prompt',
            body:
                'If no token is registered, the app requests '
                'notification permission. The OS renders its own native '
                'dialog — mocked below for reference.',
            icon: Icons.notifications_active_outlined,
            trailing: _MockPermissionDialog(),
          ),
          const SizedBox(height: AppSpacing.lg),
          const _StepCard(
            number: 3,
            title: 'Silent Device Registration',
            body:
                'On permission grant, the device token is POSTed to the '
                'backend silently — no loading state or toast is shown to '
                'the customer.',
            icon: Icons.cloud_upload_outlined,
            trailing: _CodeBlock(
              code:
                  'POST /api/v1/devices/token\n'
                  'Authorization: Bearer <session_token>\n'
                  'Content-Type: application/json\n\n'
                  '{\n'
                  '  "token": "<fcm_or_apns_token>",\n'
                  '  "platform": "android" // or "ios"\n'
                  '}\n\n'
                  'DELETE /api/v1/devices/token\n'
                  '{ "token": "<same_token>" }',
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          const _StepCard(
            number: 4,
            title: 'Continue to Home',
            body:
                'Whether permission is granted or denied, the flow '
                'continues to Home uninterrupted. Denial never blocks the '
                'customer.',
            icon: Icons.home_outlined,
          ),
          const SizedBox(height: AppSpacing.xl),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              color: AppPalette.of(context).surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppPalette.of(context).borderDefault),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.logout,
                      size: 18,
                      color: AppPalette.of(context).danger,
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Expanded(
                      child: Text(
                        'Logout Behavior',
                        style: AppTypography.bodySemibold(
                          color: AppPalette.of(context).textInk,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'The registered device token is unregistered from the '
                  'backend on logout so a signed-out device stops '
                  'receiving account-specific pushes. Re-registration '
                  'happens silently again on next login.',
                  style: AppTypography.bodyRegular(
                    color: AppPalette.of(context).textSecondary,
                  ),
                  softWrap: true,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StepCard extends StatelessWidget {
  const _StepCard({
    required this.number,
    required this.title,
    required this.body,
    required this.icon,
    this.trailing,
  });

  final int number;
  final String title;
  final String body;
  final IconData icon;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppPalette.of(context).surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppPalette.of(context).borderDefault),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 32,
                height: 32,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.brandDark,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  '$number',
                  style: AppTypography.bodySemibold(
                    color: AppColors.textOnDark,
                  ),
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          icon,
                          size: 16,
                          color: AppPalette.of(context).brandDark,
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Expanded(
                          child: Text(
                            title,
                            style: AppTypography.bodySemibold(
                              color: AppPalette.of(context).textInk,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      body,
                      style: AppTypography.bodyRegular(
                        color: AppPalette.of(context).textSecondary,
                      ),
                      softWrap: true,
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (trailing != null) ...[
            const SizedBox(height: AppSpacing.md),
            trailing!,
          ],
        ],
      ),
    );
  }
}

/// Static visual mock of the OS notification-permission dialog — not a
/// real [showDialog], just a reference for what the customer sees.
class _MockPermissionDialog extends StatelessWidget {
  const _MockPermissionDialog();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppPalette.of(context).surfaceReadonly,
        borderRadius: AppRadius.smRadius,
        border: Border.all(color: AppPalette.of(context).borderDefault),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '"Al Basit Traders" Would Like to Send You Notifications',
            style: AppTypography.bodySemibold(
              color: AppPalette.of(context).textInk,
            ),
            softWrap: true,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Notifications may include alerts, sounds, and icon badges for '
            'order updates and offers.',
            style: AppTypography.caption(
              color: AppPalette.of(context).textSecondary,
            ),
            softWrap: true,
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(
                child: Text(
                  "Don't Allow",
                  style: AppTypography.bodySemibold(
                    color: AppPalette.of(context).textSecondary,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Container(
                width: 1,
                height: 20,
                color: AppPalette.of(context).borderDefault,
              ),
              Expanded(
                child: Text(
                  'Allow',
                  style: AppTypography.bodySemibold(
                    color: AppPalette.of(context).brandDark,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Monospace, wrap-safe request payload preview.
class _CodeBlock extends StatelessWidget {
  const _CodeBlock({required this.code});

  final String code;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.textInk,
        borderRadius: AppRadius.smRadius,
      ),
      child: SelectableText(
        code,
        style: const TextStyle(
          fontFamily: 'monospace',
          fontSize: 12,
          height: 18 / 12,
          color: Colors.white,
        ),
      ),
    );
  }
}
