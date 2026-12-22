import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:migraine_tracker/config/app_config.dart';
import 'package:migraine_tracker/features/premium/data/revenuecat_gateway.dart';
import 'package:migraine_tracker/features/premium/domain/premium.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

void main() {
  group('the gate', () {
    test('without Premium every listed feature is closed', () {
      const state = PremiumState(
        status: PremiumStatus.none,
        storeAvailable: true,
      );
      for (final f in AppPremium.features) {
        expect(state.allows(f), isFalse, reason: f.name);
      }
    });

    test('an active subscription opens every feature', () {
      const state = PremiumState(
        status: PremiumStatus(active: true),
        storeAvailable: true,
      );
      for (final f in PremiumFeature.values) {
        expect(state.allows(f), isTrue, reason: f.name);
      }
    });

    test('premium switched off, or a dev build without a store, opens all', () {
      const state = PremiumState(
        status: PremiumStatus.none,
        storeAvailable: false,
        unlockedAll: true,
      );
      for (final f in PremiumFeature.values) {
        expect(state.allows(f), isTrue, reason: f.name);
      }
      expect(AppPremium.unlockWithoutStore(AppFlavor.dev), isTrue);
      expect(AppPremium.unlockWithoutStore(AppFlavor.staging), isFalse);
      expect(AppPremium.unlockWithoutStore(AppFlavor.prod), isFalse);
    });

    test('FR-27 as widened in phase 41: Premium covers the share link, '
        'experiments, extended factors, backup, your factors, the '
        'self-audit, health sync and the watch apps', () {
      expect(AppPremium.features, {
        PremiumFeature.shareLink,
        PremiumFeature.experiments,
        PremiumFeature.extendedFactors,
        PremiumFeature.backup,
        PremiumFeature.insights,
        PremiumFeature.selfAudit,
        PremiumFeature.healthSync,
        PremiumFeature.watch,
      });
      // The always-visible factors stay free.
      for (final free in ['aqi-us', 'aqi-eu', 'uv', 'daylight', 'sun']) {
        expect(AppPremium.extendedFactorKeys, isNot(contains(free)));
      }
    });
  });

  group('RevenueCat', () {
    StoreProduct product({
      IntroductoryPrice? intro,
      SubscriptionOption? option,
    }) => StoreProduct(
      'yearly',
      '',
      'Yearly',
      19.99,
      r'$19.99',
      'USD',
      introductoryPrice: intro,
      defaultOption: option,
    );

    test('a free trial is read from the Play free phase or the App Store '
        'introductory price of zero, in days', () {
      expect(RevenueCatGateway.trialDaysOf(product()), isNull);
      expect(
        RevenueCatGateway.trialDaysOf(
          product(
            option: const SubscriptionOption(
              'yearly:trial',
              'yearly',
              'yearly',
              [],
              [],
              true,
              null,
              false,
              null,
              PricingPhase(
                Period(PeriodUnit.week, 1, 'P1W'),
                RecurrenceMode.nonRecurring,
                1,
                Price('Free', 0, 'USD'),
                OfferPaymentMode.freeTrial,
              ),
              null,
              null,
              null,
            ),
          ),
        ),
        7,
      );
      expect(
        RevenueCatGateway.trialDaysOf(
          product(
            intro: const IntroductoryPrice(
              0,
              'Free',
              'P7D',
              1,
              PeriodUnit.day,
              7,
            ),
          ),
        ),
        7,
      );
      // A discounted first month is not a free trial.
      expect(
        RevenueCatGateway.trialDaysOf(
          product(
            intro: const IntroductoryPrice(
              0.99,
              r'$0.99',
              'P1M',
              1,
              PeriodUnit.month,
              1,
            ),
          ),
        ),
        isNull,
      );
    });

    test('keys are chosen per platform; other platforms have no store', () {
      expect(revenueCatKeyFor(TargetPlatform.android), isEmpty);
      expect(revenueCatKeyFor(TargetPlatform.iOS), isEmpty);
      expect(revenueCatKeyFor(TargetPlatform.linux), isEmpty);
    });

    test('store errors map to what the paywall can say', () {
      expect(
        RevenueCatGateway.errorFor(PurchasesErrorCode.purchaseCancelledError),
        PurchaseError.cancelled,
      );
      expect(
        RevenueCatGateway.errorFor(PurchasesErrorCode.paymentPendingError),
        PurchaseError.pending,
      );
      expect(
        RevenueCatGateway.errorFor(PurchasesErrorCode.offlineConnectionError),
        PurchaseError.network,
      );
      expect(
        RevenueCatGateway.errorFor(PurchasesErrorCode.purchaseNotAllowedError),
        PurchaseError.notAllowed,
      );
      expect(
        RevenueCatGateway.errorFor(PurchasesErrorCode.configurationError),
        PurchaseError.unavailable,
      );
      expect(
        RevenueCatGateway.errorFor(PurchasesErrorCode.unknownBackendError),
        PurchaseError.unknown,
      );
    });
  });
}
