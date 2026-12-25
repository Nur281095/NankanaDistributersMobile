import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/settings/app_settings_controller.dart';
import '../../../core/theme/theme.dart';

class CustomerAreaField extends ConsumerStatefulWidget {
  const CustomerAreaField({
    super.key,
    required this.value,
    required this.onChanged,
    this.requiredMark = false,
    this.errorText,
  });

  final String? value;
  final ValueChanged<String?>? onChanged;
  final bool requiredMark;
  final String? errorText;

  @override
  ConsumerState<CustomerAreaField> createState() => _CustomerAreaFieldState();
}

class _CustomerAreaFieldState extends ConsumerState<CustomerAreaField> {
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _loading = ref.read(appSettingsProvider)?.customerAreas.isNotEmpty != true;
    if (_loading) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) unawaited(_fetchAreas());
      });
    }
  }

  Future<void> _fetchAreas() async {
    try {
      await ref.read(appSettingsControllerProvider.notifier).load();
    } catch (_) {
      // An empty list after a failed load shows an inline retry.
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _retry() async {
    setState(() => _loading = true);
    await _fetchAreas();
  }

  @override
  Widget build(BuildContext context) {
    final areas = ref.watch(appSettingsProvider)?.customerAreas ?? const [];
    final selected = areas.any((area) => area.value == widget.value)
        ? widget.value
        : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text.rich(
          TextSpan(
            text: 'Area',
            children: [
              if (widget.requiredMark)
                TextSpan(
                  text: ' *',
                  style: TextStyle(color: AppPalette.of(context).danger),
                ),
            ],
          ),
          style: AppTypography.bodySemibold(
            color: AppPalette.of(context).textInk,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        DropdownButtonFormField<String>(
          initialValue: selected,
          isExpanded: true,
          menuMaxHeight: 320,
          hint: const Text('Select your area'),
          icon: const Icon(Icons.keyboard_arrow_down),
          style: AppTypography.input(color: AppPalette.of(context).textInk),
          decoration: InputDecoration(
            prefixIcon: const Icon(Icons.location_on_outlined, size: 18),
            prefixIconConstraints: const BoxConstraints(minWidth: 44),
            filled: true,
            fillColor: AppPalette.of(context).surface,
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: 14,
            ),
            border: OutlineInputBorder(borderRadius: AppRadius.smRadius),
            enabledBorder: OutlineInputBorder(
              borderRadius: AppRadius.smRadius,
              borderSide: BorderSide(
                color: AppPalette.of(context).borderDefault,
              ),
            ),
            errorText: widget.errorText,
          ),
          items: [
            for (final area in areas)
              DropdownMenuItem(value: area.value, child: Text(area.label)),
          ],
          onChanged: areas.isEmpty ? null : widget.onChanged,
        ),
        if (areas.isEmpty)
          Row(
            children: [
              Expanded(
                child: Text(
                  _loading ? 'Loading areas…' : 'Could not load areas.',
                  style: AppTypography.caption(
                    color: AppPalette.of(context).textSecondary,
                  ),
                ),
              ),
              if (!_loading)
                TextButton(onPressed: _retry, child: const Text('Retry')),
            ],
          ),
      ],
    );
  }
}
