import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/settings/app_settings_controller.dart';
import '../../core/theme/theme.dart';
import '../../core/utils/support_launcher.dart';
import '../../core/widgets/feedback/app_toast.dart';
import '../../core/widgets/navigation/app_top_bar.dart';
import 'models/account_models.dart';

class SupportScreen extends ConsumerWidget {
  const SupportScreen({super.key});

  factory SupportScreen.fromArgs(Object? args) => const SupportScreen();

  static const _phoneNumbers = ['+923054139739', '+923084777086'];
  static const _supportEmail = 'albasittradersnankanasahib@gmail.com';

  Future<void> _call(BuildContext context) async {
    final phone = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Choose a number to call',
              style: AppTypography.h4(
                color: AppPalette.of(context).textPrimary,
              ),
            ),
            for (final phone in _phoneNumbers)
              ListTile(
                leading: const Icon(Icons.call_outlined),
                title: Text(phone),
                onTap: () => Navigator.of(sheetContext).pop(phone),
              ),
          ],
        ),
      ),
    );
    if (!context.mounted || phone == null) return;

    final ok = await SupportLauncher.call(phone);
    if (!context.mounted) return;
    if (!ok) {
      AppToast.error(context, title: 'Could not open dialer', message: phone);
    }
  }

  Future<void> _whatsapp(BuildContext context) async {
    final ok = await SupportLauncher.whatsapp(SupportLauncher.defaultWhatsapp);
    if (!context.mounted) return;
    if (!ok) {
      AppToast.error(
        context,
        title: 'Could not open WhatsApp',
        message: 'Please install WhatsApp or try calling support.',
      );
    }
  }

  Future<void> _email(BuildContext context) async {
    final ok = await SupportLauncher.email(_supportEmail);
    if (!context.mounted) return;
    if (!ok) {
      AppToast.error(
        context,
        title: 'Could not open mail',
        message: _supportEmail,
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final info = SupportInfo.fromSettings(ref.watch(appSettingsProvider));

    return Scaffold(
      backgroundColor: AppPalette.of(context).pageBackgroundCool,
      appBar: const AppBackTopBar(title: 'Customer Support'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.xl,
          AppSpacing.lg,
          AppSpacing.xxl,
        ),
        children: [
          Center(
            child: Column(
              children: [
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    color: AppPalette.of(context).surfaceTint,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.support_agent_outlined,
                    size: 32,
                    color: AppPalette.of(context).brandPrimary,
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                Text(
                  info.businessName,
                  style: AppTypography.h3(
                    color: AppPalette.of(context).textInk,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  "We're here to help with orders, deliveries, and account "
                  'questions.',
                  style: AppTypography.bodyRegular(
                    color: AppPalette.of(context).textSecondary,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.xl),
          _ActionCard(
            icon: Icons.call_outlined,
            iconBg: AppPalette.of(context).surfaceTint,
            iconColor: AppPalette.of(context).brandPrimary,
            title: 'Call Support',
            subtitle: 'Choose a number to call',
            onTap: () => _call(context),
          ),
          const SizedBox(height: AppSpacing.md),
          _ActionCard(
            icon: Icons.chat,
            iconBg: const Color(0x2625D366),
            iconColor: AppColors.whatsapp,
            title: 'WhatsApp',
            subtitle: SupportLauncher.defaultWhatsapp,
            onTap: () => _whatsapp(context),
          ),
          const SizedBox(height: AppSpacing.md),
          _ActionCard(
            icon: Icons.email_outlined,
            iconBg: AppPalette.of(context).warningBg,
            iconColor: AppPalette.of(context).warningText,
            title: 'Email Us',
            subtitle: _supportEmail,
            onTap: () => _email(context),
          ),
          const SizedBox(height: AppSpacing.xl),
          _PoliciesCard(policies: info.policies),
          const SizedBox(height: AppSpacing.xl),
          const _HoursFooter(),
        ],
      ),
    );
  }
}

class _ActionCard extends StatelessWidget {
  const _ActionCard({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppPalette.of(context).surface,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppPalette.of(context).borderDefault),
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: iconBg,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 20, color: iconColor),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: AppTypography.bodySemibold(
                        color: AppPalette.of(context).textInk,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: AppTypography.caption(
                        color: AppPalette.of(context).textSecondary,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right,
                color: AppPalette.of(context).textTertiary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PoliciesCard extends StatelessWidget {
  const _PoliciesCard({required this.policies});

  final List<SupportPolicy> policies;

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
          Text(
            'Policies',
            style: AppTypography.h4(color: AppPalette.of(context).textInk),
          ),
          const SizedBox(height: AppSpacing.md),
          for (var i = 0; i < policies.length; i++) ...[
            if (i > 0) const SizedBox(height: AppSpacing.md),
            Text(
              policies[i].title,
              style: AppTypography.bodySemibold(
                color: AppPalette.of(context).textInk,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              policies[i].body,
              style: AppTypography.bodyRegular(
                color: AppPalette.of(context).textSecondary,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _HoursFooter extends StatelessWidget {
  const _HoursFooter();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppPalette.of(context).surfaceMuted,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(
            'Business Hours',
            style: AppTypography.bodySemibold(
              color: AppPalette.of(context).textInk,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Monday – Sunday: 9:00 AM – 6:00 PM',
            style: AppTypography.caption(
              color: AppPalette.of(context).textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
          Text(
            'Friday: Closed',
            style: AppTypography.caption(
              color: AppPalette.of(context).textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
