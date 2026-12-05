import 'dart:io';

import 'package:arabic_grammar/core/subscriptions/subscription_controller.dart';
import 'package:arabic_grammar/core/subscriptions/subscription_configuration.dart';
import 'package:arabic_grammar/core/storage/storage_keys.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:purchases_flutter/errors.dart';

void main() {
  test(
    'Android internal access needs no billing or paid entitlement',
    () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      final controller = await SubscriptionController.configureFromEnvironment(
        configuration: const SubscriptionConfiguration(
          androidInternalTestAccess: true,
        ),
      );
      addTearDown(controller.dispose);
      expect(controller.isInternalTestAccess, isTrue);
      expect(controller.hasPlusAccess, isTrue);
      expect(controller.isPlusActive, isFalse);
      expect(controller.isConfigured, isFalse);
      expect(controller.configurationFailed, isFalse);
      expect(
        await controller.restorePurchases(),
        SubscriptionActionResult.notConfigured,
      );
      expect(controller.hasPlusAccess, isTrue);
    },
  );

  test('Android internal flag does not grant iOS access', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    final controller = await SubscriptionController.configureFromEnvironment(
      configuration: const SubscriptionConfiguration(
        androidInternalTestAccess: true,
      ),
    );
    addTearDown(controller.dispose);
    expect(controller.isInternalTestAccess, isFalse);
    expect(controller.hasPlusAccess, isFalse);
  });

  test(
    'Android reviewer access persists without changing billing entitlement',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'android-reviewer-access-',
      );
      Hive.init(directory.path);
      final box = await Hive.openBox<dynamic>('settings');
      addTearDown(() async {
        await box.close();
        await directory.delete(recursive: true);
        debugDefaultTargetPlatformOverride = null;
      });

      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      var controller = SubscriptionController.withGateway(
        const _FakeSubscriptionGateway(),
        settingsBox: box,
      );
      expect(controller.isAndroidReviewerAccess, isFalse);
      expect(await controller.enableAndroidReviewerAccess(), isTrue);
      expect(controller.isAndroidReviewerAccess, isTrue);
      expect(controller.hasPlusAccess, isTrue);
      expect(controller.isPlusActive, isFalse);
      expect(box.get(StorageKeys.androidReviewerAccess), isTrue);
      controller.dispose();

      controller = SubscriptionController.withGateway(
        const _FakeSubscriptionGateway(),
        settingsBox: box,
      );
      expect(controller.isAndroidReviewerAccess, isTrue);
      expect(controller.isPlusActive, isFalse);
      expect(await controller.enableAndroidReviewerAccess(), isFalse);
      controller.dispose();

      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      expect(controller.isAndroidReviewerAccess, isFalse);
    },
  );

  test(
    'restore activates Plus only when the entitlement is returned',
    () async {
      final controller = SubscriptionController.withGateway(
        _FakeSubscriptionGateway(hasPlus: true),
      );

      expect(
        await controller.restorePurchases(),
        SubscriptionActionResult.success,
      );
      expect(controller.isPlusActive, isTrue);
      expect(controller.isRestoring, isFalse);
    },
  );

  test(
    'restore leaves Plus inactive when no active entitlement is found',
    () async {
      final controller = SubscriptionController.withGateway(
        _FakeSubscriptionGateway(hasPlus: false),
      );

      expect(
        await controller.restorePurchases(),
        SubscriptionActionResult.noActiveSubscription,
      );
      expect(controller.isPlusActive, isFalse);
    },
  );

  test(
    'restore reports unavailable when RevenueCat is not configured',
    () async {
      final controller = SubscriptionController.unconfigured();

      expect(
        await controller.restorePurchases(),
        SubscriptionActionResult.notConfigured,
      );
      expect(controller.isPlusActive, isFalse);
    },
  );

  test('restore reports platform errors without granting Plus', () async {
    final controller = SubscriptionController.withGateway(
      _FakeSubscriptionGateway(error: PlatformException(code: 'store_error')),
    );

    expect(
      await controller.restorePurchases(),
      SubscriptionActionResult.failed,
    );
    expect(controller.isPlusActive, isFalse);
    expect(controller.isRestoring, isFalse);
  });

  test('loads store-localized monthly and annual options', () async {
    final controller = SubscriptionController.withGateway(
      const _FakeSubscriptionGateway(
        packages: [
          SubscriptionPackageOption(
            identifier: 'monthly',
            period: SubscriptionPeriod.monthly,
            localizedPrice: r'$3.99',
          ),
          SubscriptionPackageOption(
            identifier: 'annual',
            period: SubscriptionPeriod.annual,
            localizedPrice: r'$29.99',
          ),
        ],
      ),
    );

    await controller.loadOffering();
    expect(controller.offeringStatus, SubscriptionOfferingStatus.available);
    expect(controller.packages.map((item) => item.localizedPrice), [
      r'$3.99',
      r'$29.99',
    ]);
  });

  test(
    'purchase grants Plus only after an active entitlement is returned',
    () async {
      final controller = SubscriptionController.withGateway(
        const _FakeSubscriptionGateway(purchaseHasPlus: true),
      );

      expect(
        await controller.purchase('monthly'),
        SubscriptionActionResult.success,
      );
      expect(controller.isPlusActive, isTrue);
      expect(controller.isPurchasing, isFalse);
    },
  );

  test('purchase cancellation does not grant Plus', () async {
    final controller = SubscriptionController.withGateway(
      _FakeSubscriptionGateway(
        purchaseError: PlatformException(
          code: PurchasesErrorCode.purchaseCancelledError.index.toString(),
        ),
      ),
    );

    expect(
      await controller.purchase('monthly'),
      SubscriptionActionResult.cancelled,
    );
    expect(controller.isPlusActive, isFalse);
  });
}

class _FakeSubscriptionGateway implements SubscriptionGateway {
  const _FakeSubscriptionGateway({
    this.hasPlus = false,
    this.error,
    this.packages = const [],
    this.purchaseHasPlus = false,
    this.purchaseError,
  });

  final bool hasPlus;
  final PlatformException? error;
  final List<SubscriptionPackageOption> packages;
  final bool purchaseHasPlus;
  final PlatformException? purchaseError;

  @override
  Future<List<SubscriptionPackageOption>> loadPackages() async => packages;

  @override
  Future<bool> purchase(String packageIdentifier) async {
    if (purchaseError case final error?) throw error;
    return purchaseHasPlus;
  }

  @override
  Future<bool> restorePlusEntitlement() async {
    if (error case final error?) {
      throw error;
    }
    return hasPlus;
  }
}
