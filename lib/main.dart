import 'package:flutter/material.dart';

import 'app/app_router.dart';
import 'app/app_routes.dart';
import 'core/theme/theme.dart';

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
      initialRoute: AppRoutes.splash,
      onGenerateRoute: onGenerateAppRoute,
    );
  }
}
