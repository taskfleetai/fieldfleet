import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../config/demo_config.dart';
import '../../theme/theme.dart';

/// Persistent disclosure shown only in TaskFleet's public read-only build.
class ReadOnlyDemoBanner extends StatelessWidget {
  const ReadOnlyDemoBanner({
    super.key,
    required this.child,
    this.enabled = DemoConfig.isReadOnly,
  });

  final Widget child;
  final bool enabled;

  Future<void> _openSource() async {
    await launchUrl(
      Uri.parse(DemoConfig.sourceUrl),
      mode: LaunchMode.externalApplication,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!enabled) return child;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          container: true,
          label:
              'Public read-only demo. Sample data only. Changes are disabled.',
          child: Material(
            color: const Color(0xFFFFF3D6),
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.base,
                  vertical: AppSpacing.xs,
                ),
                child: Wrap(
                  alignment: WrapAlignment.center,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: AppSpacing.sm,
                  children: [
                    const Icon(
                      Icons.visibility_outlined,
                      size: 18,
                      color: Color(0xFF7A4B00),
                    ),
                    const Text(
                      'Public read-only demo — sample data only; changes are disabled.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Color(0xFF5F3A00),
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    TextButton(
                      onPressed: _openSource,
                      style: TextButton.styleFrom(
                        foregroundColor: const Color(0xFF7A4B00),
                        visualDensity: VisualDensity.compact,
                      ),
                      child: const Text('View source'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        Expanded(child: child),
      ],
    );
  }
}
