import 'package:flutter/material.dart';
import 'package:migraine_tracker/config/app_config.dart';
import 'package:migraine_tracker/core/l10n/l10n.dart';
import 'package:migraine_tracker/features/premium/domain/premium.dart';

String premiumFeatureName(AppLocalizations l10n, PremiumFeature f) =>
    switch (f) {
      PremiumFeature.shareLink => l10n.premiumFeatureShareLink,
      PremiumFeature.experiments => l10n.premiumFeatureExperiments,
      PremiumFeature.extendedFactors => l10n.premiumFeatureExtendedFactors,
      PremiumFeature.backup => l10n.premiumFeatureBackup,
      PremiumFeature.insights => l10n.premiumFeatureInsights,
      PremiumFeature.selfAudit => l10n.premiumFeatureSelfAudit,
      PremiumFeature.healthSync => l10n.premiumFeatureHealthSync,
      PremiumFeature.watch => l10n.premiumFeatureWatch,
    };

String premiumFeatureHint(AppLocalizations l10n, PremiumFeature f) =>
    switch (f) {
      PremiumFeature.shareLink => l10n.premiumFeatureShareLinkHint,
      PremiumFeature.experiments => l10n.premiumFeatureExperimentsHint,
      PremiumFeature.extendedFactors => l10n.premiumFeatureExtendedFactorsHint,
      PremiumFeature.backup => l10n.premiumFeatureBackupHint,
      PremiumFeature.insights => l10n.premiumFeatureInsightsHint,
      PremiumFeature.selfAudit => l10n.premiumFeatureSelfAuditHint,
      PremiumFeature.healthSync => l10n.premiumFeatureHealthSyncHint,
      PremiumFeature.watch => l10n.premiumFeatureWatchHint,
    };

IconData premiumFeatureIcon(PremiumFeature f) => switch (f) {
  PremiumFeature.shareLink => Icons.link,
  PremiumFeature.experiments => Icons.science_outlined,
  PremiumFeature.extendedFactors => Icons.air,
  PremiumFeature.backup => Icons.cloud_upload_outlined,
  PremiumFeature.insights => Icons.insights_outlined,
  PremiumFeature.selfAudit => Icons.fact_check_outlined,
  PremiumFeature.healthSync => Icons.favorite_outline,
  PremiumFeature.watch => Icons.watch_outlined,
};

/// The button label: the period and price, and the free trial when the
/// store offers one.
String premiumOfferLabel(AppLocalizations l10n, PremiumOffer offer) {
  final base = switch (offer.period) {
    PremiumPeriod.monthly => l10n.premiumOfferMonthly(offer.priceText),
    PremiumPeriod.annual => l10n.premiumOfferAnnual(offer.priceText),
    PremiumPeriod.other => l10n.premiumOfferOther(offer.priceText),
  };
  final trial = offer.trialDays;
  return trial == null ? base : l10n.premiumOfferTrial(base, trial);
}

/// Null for a cancelled purchase: the person changed their mind, so
/// nothing is shown.
String? purchaseErrorText(AppLocalizations l10n, PurchaseError e) =>
    switch (e) {
      PurchaseError.cancelled => null,
      PurchaseError.notAllowed => l10n.premiumErrorNotAllowed,
      PurchaseError.pending => l10n.premiumErrorPending,
      PurchaseError.network => l10n.accountErrorNetwork,
      PurchaseError.storeProblem => l10n.premiumErrorStore,
      PurchaseError.unavailable => l10n.premiumUnavailable,
      PurchaseError.unknown => l10n.accountErrorUnknown,
    };
