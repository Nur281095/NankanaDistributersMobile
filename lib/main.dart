import 'package:flutter/material.dart';

import 'core/theme/theme.dart';
import 'core/widgets/component_library_preview_screen.dart';

void main() {
  runApp(const NankanaApp());
}

class NankanaApp extends StatelessWidget {
  const NankanaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Nankana Distributors',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      // Phase 0: temporary home so tokens/components can be reviewed on
      // device. Later phases replace this with the real navigation shell
      // (splash -> auth -> bottom-nav shell).
      home: const ComponentLibraryPreviewScreen(),
    );
  }
}
