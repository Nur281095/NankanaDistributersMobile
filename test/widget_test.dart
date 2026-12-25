import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nankana_distributers_mobile/core/connectivity/connectivity_service.dart';
import 'package:nankana_distributers_mobile/core/network/network_providers.dart';
import 'package:nankana_distributers_mobile/features/bootstrap/bootstrap_service.dart';
import 'package:nankana_distributers_mobile/main.dart';

class _FakeConnectivity extends ConnectivityService {
  @override
  Future<bool> hasNetworkInterface() async => true;
}

class _FakeBootstrap extends BootstrapService {
  _FakeBootstrap(super.ref);

  @override
  Future<BootstrapResult> run() async {
    return const BootstrapResult(BootstrapDestination.welcome);
  }
}

void main() {
  testWidgets('App boots on splash then reaches welcome', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          connectivityServiceProvider.overrideWithValue(_FakeConnectivity()),
          bootstrapServiceProvider.overrideWith((ref) => _FakeBootstrap(ref)),
        ],
        child: const NankanaApp(),
      ),
    );
    await tester.pump();

    expect(
      find.byWidgetPredicate(
        (widget) =>
            widget is Image &&
            widget.image is AssetImage &&
            (widget.image as AssetImage).assetName ==
                'assets/images/al_basit_brand.png',
      ),
      findsOneWidget,
    );

    // Splash waits at least ~900ms then navigates.
    await tester.pump(const Duration(milliseconds: 1000));
    await tester.pumpAndSettle();

    expect(find.text('Login'), findsOneWidget);
    expect(find.text('Continue as guest'), findsOneWidget);
  });
}
