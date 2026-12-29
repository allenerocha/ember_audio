// Copyright (C) 2026 Morning Light Development LLC
// SPDX-License-Identifier: AGPL-3.0-or-later
// See LICENSE.md and COPYING.iOS for additional Section 7 permissions.

import 'package:ember_audio/core/constants/app_constants.dart';
import 'package:ember_audio/features/subscription/presentation/bloc/subscription_bloc.dart';
import 'package:ember_audio/features/subscription/presentation/bloc/subscription_event.dart';
import 'package:ember_audio/features/subscription/presentation/bloc/subscription_state.dart';
import 'package:ember_audio/l10n/app_localizations.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:lottie/lottie.dart';
import 'package:url_launcher/url_launcher.dart';

/// Premium paywall bottom sheet offering Ember Pro subscriptions.
class ProPaywallSheet extends StatefulWidget {
  const ProPaywallSheet({super.key});

  /// Displays the Ember Pro paywall modal.
  static Future<bool> show(BuildContext context) async {
    final result = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const ProPaywallSheet(),
    );
    return result ??
        (context.mounted
            ? context.read<SubscriptionBloc>().state.isPro
            : false);
  }

  @override
  State<ProPaywallSheet> createState() => _ProPaywallSheetState();
}

class _ProPaywallSheetState extends State<ProPaywallSheet> {
  int _selectedPlanIndex = 2; // Default to Annual (index 2)
  bool _isSuccess = false;

  @override
  void initState() {
    super.initState();
    if (context.read<SubscriptionBloc>().state.isPro) {
      _isSuccess = true;
    }
    context.read<SubscriptionBloc>().add(
      const SubscriptionProductsLoadRequested(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final mediaQuery = MediaQuery.of(context);

    return BlocConsumer<SubscriptionBloc, SubscriptionState>(
      listenWhen: (prev, curr) =>
          (!prev.isPro && curr.isPro) ||
          (prev.errorMessage != curr.errorMessage && curr.errorMessage != null),
      listener: (context, state) {
        if (state.isPro) {
          setState(() {
            _isSuccess = true;
          });
        } else if (state.errorMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage!),
              backgroundColor: theme.colorScheme.error,
            ),
          );
          context.read<SubscriptionBloc>().add(
            const SubscriptionClearMessages(),
          );
        }
      },
      builder: (context, state) {
        final products = state.products;
        final weeklyProduct = products
            .where((p) => p.id.contains('weekly'))
            .firstOrNull;
        final monthlyProduct = products
            .where((p) => p.id.contains('monthly'))
            .firstOrNull;
        final annualProduct = products
            .where((p) => p.id.contains('annual') || p.id.contains('yearly'))
            .firstOrNull;

        final weeklyPriceText = weeklyProduct?.price ?? r'$2.99 / wk';
        final monthlyPriceText = monthlyProduct?.price ?? r'$8.99 / mo';
        final annualPriceText = annualProduct?.price ?? r'$49.99 / yr';

        return Container(
          constraints: BoxConstraints(maxHeight: mediaQuery.size.height * 0.90),
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: SafeArea(
            top: false,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 350),
              switchInCurve: Curves.easeOutCubic,
              switchOutCurve: Curves.easeInCubic,
              child: _isSuccess
                  ? _buildCelebrationContent(context, theme, l10n)
                  : _buildPaywallContent(
                      context,
                      theme,
                      l10n,
                      state,
                      weeklyPriceText,
                      monthlyPriceText,
                      annualPriceText,
                      annualProduct,
                      monthlyProduct,
                      weeklyProduct,
                    ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildCelebrationContent(
    BuildContext context,
    ThemeData theme,
    AppLocalizations l10n,
  ) {
    return Semantics(
      container: true,
      liveRegion: true,
      child: ListView(
        key: const ValueKey('celebration_content'),
        shrinkWrap: true,
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
        children: [
          // Top drag handle
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: theme.colorScheme.onSurfaceVariant.withValues(
                  alpha: 0.3,
                ),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Hero Header Badge
          Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFC2410C), Color(0xFF9A3412)],
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFC2410C).withValues(alpha: 0.35),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.whatshot, color: Colors.white, size: 18),
                  const SizedBox(width: 6),
                  Text(
                    l10n.emberPro,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.5,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Animated Flame Icon
          Center(
            child: Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  width: 190,
                  height: 190,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        const Color(0xFFFF5722).withValues(alpha: 0.25),
                        const Color(0xFFFF9800).withValues(alpha: 0.08),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
                SizedBox(
                  width: 170,
                  height: 170,
                  child: ExcludeSemantics(
                    child: Lottie.asset(
                      AppAssets.successConfetti,
                      animate: !MediaQuery.disableAnimationsOf(context),
                      fit: BoxFit.contain,
                      repeat: false,
                      reverse: true,
                      delegates: LottieDelegates(
                        values: [
                          ValueDelegate.color(const [
                            'Background Circle',
                            '**',
                          ], value: theme.colorScheme.primaryContainer),
                          ValueDelegate.strokeColor(const [
                            'Tick',
                            '**',
                          ], value: theme.colorScheme.onPrimaryContainer),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Headline
          Text(
            l10n.proUnlockedTitle,
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            l10n.emberProActivated,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 24),

          // Unlocked perks card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerHighest.withValues(
                alpha: 0.35,
              ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: theme.colorScheme.outlineVariant.withValues(alpha: 0.5),
              ),
            ),
            child: Column(
              children: [
                _buildFeatureRow(
                  theme,
                  icon: Icons.public,
                  title: l10n.proFeatureCrossNetworkRelayTitle,
                  subtitle: l10n.proFeatureCrossNetworkRelayDesc,
                ),
                const SizedBox(height: 12),
                _buildFeatureRow(
                  theme,
                  icon: Icons.bolt,
                  title: l10n.proFeatureSyncPlaybackTitle,
                  subtitle: l10n.proFeatureSyncPlaybackDesc,
                ),
                const SizedBox(height: 12),
                _buildFeatureRow(
                  theme,
                  icon: Icons.image_outlined,
                  title: l10n.proFeatureArtworkStreamingTitle,
                  subtitle: l10n.proFeatureArtworkStreamingDesc,
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Action button
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                backgroundColor: theme.colorScheme.primary,
              ),
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(
                l10n.getStarted,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaywallContent(
    BuildContext context,
    ThemeData theme,
    AppLocalizations l10n,
    SubscriptionState state,
    String weeklyPriceText,
    String monthlyPriceText,
    String annualPriceText,
    ProductDetails? annualProduct,
    ProductDetails? monthlyProduct,
    ProductDetails? weeklyProduct,
  ) {
    return ListView(
      key: const ValueKey('paywall_content'),
      shrinkWrap: true,
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
      children: [
        // Top drag handle
        Center(
          child: Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ),
        const SizedBox(height: 20),

        // Hero Header Badge
        Center(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFC2410C), Color(0xFF9A3412)],
              ),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFFC2410C).withValues(alpha: 0.3),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.whatshot, color: Colors.white, size: 18),
                const SizedBox(width: 6),
                Text(
                  l10n.emberPro,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.5,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),

        // Headline
        Text(
          l10n.proPaywallHeadline,
          textAlign: TextAlign.center,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
            letterSpacing: -0.5,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          l10n.proPaywallSubheadline,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 24),

        // Feature List
        _buildFeatureRow(
          theme,
          icon: Icons.public,
          title: l10n.proFeatureCrossNetworkRelayTitle,
          subtitle: l10n.proFeatureCrossNetworkRelayDesc,
        ),
        const SizedBox(height: 14),
        _buildFeatureRow(
          theme,
          icon: Icons.bolt,
          title: l10n.proFeatureSyncPlaybackTitle,
          subtitle: l10n.proFeatureSyncPlaybackDesc,
        ),
        const SizedBox(height: 14),
        _buildFeatureRow(
          theme,
          icon: Icons.image_outlined,
          title: l10n.proFeatureArtworkStreamingTitle,
          subtitle: l10n.proFeatureArtworkStreamingDesc,
        ),
        const SizedBox(height: 14),
        _buildFeatureRow(
          theme,
          icon: Icons.group_outlined,
          title: l10n.proFeatureUnlimitedFriendsTitle,
          subtitle: l10n.proFeatureUnlimitedFriendsDesc,
        ),
        const SizedBox(height: 24),

        // Plan Selection Cards
        _buildPlanTile(
          theme: theme,
          isSelected: _selectedPlanIndex == 2,
          title: l10n.proPlanAnnual,
          subtitle: r'~$4.16 / mo • ~$0.96 / wk',
          price: annualPriceText,
          badge: l10n.proPlanAnnualBadge,
          onTap: () => setState(() => _selectedPlanIndex = 2),
        ),
        const SizedBox(height: 12),
        _buildPlanTile(
          theme: theme,
          isSelected: _selectedPlanIndex == 1,
          title: l10n.proPlanMonthly,
          subtitle: r'~$2.07 / wk',
          price: monthlyPriceText,
          badge: l10n.proPlanMonthlyBadge,
          onTap: () => setState(() => _selectedPlanIndex = 1),
        ),
        const SizedBox(height: 12),
        _buildPlanTile(
          theme: theme,
          isSelected: _selectedPlanIndex == 0,
          title: l10n.proPlanWeekly,
          subtitle: l10n.proPlanWeeklySubtitle,
          price: weeklyPriceText,
          badge: null,
          onTap: () => setState(() => _selectedPlanIndex = 0),
        ),
        const SizedBox(height: 24),

        // Purchase CTA Button
        SizedBox(
          width: double.infinity,
          child: FilledButton(
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              backgroundColor: theme.colorScheme.primary,
            ),
            onPressed: (state.isPurchasing || state.isLoading)
                ? null
                : () {
                    ProductDetails? selectedProduct =
                        switch (_selectedPlanIndex) {
                          2 => annualProduct,
                          1 => monthlyProduct,
                          0 => weeklyProduct,
                          _ => annualProduct,
                        };

                    if (selectedProduct != null) {
                      context.read<SubscriptionBloc>().add(
                        SubscriptionPurchaseRequested(selectedProduct),
                      );
                    } else {
                      context.read<SubscriptionBloc>().add(
                        const SubscriptionProductsLoadRequested(),
                      );
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(l10n.proPlansLoadFailed),
                          backgroundColor: theme.colorScheme.error,
                        ),
                      );
                    }
                  },
            child: (state.isPurchasing || state.isLoading)
                ? const SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: Colors.white,
                    ),
                  )
                : Text(
                    l10n.proContinueButton,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
          ),
        ),
        const SizedBox(height: 12),

        // Restore Purchases & Close
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextButton(
              onPressed: state.isLoading
                  ? null
                  : () {
                      context.read<SubscriptionBloc>().add(
                        const SubscriptionRestoreRequested(),
                      );
                    },
              child: Text(l10n.restorePurchases),
            ),
            ExcludeSemantics(
              child: Text(
                '•',
                style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
              ),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(l10n.notNow),
            ),
          ],
        ),
        const SizedBox(height: 6),

        // StoreKit / Google Play Auto-Renewal & Payment Terms (Guideline 3.1.2 compliance)
        Builder(
          builder: (context) {
            final isApplePlatform =
                defaultTargetPlatform == TargetPlatform.iOS ||
                defaultTargetPlatform == TargetPlatform.macOS;
            final selectedRate = switch (_selectedPlanIndex) {
              0 => l10n.proRateWeekly(weeklyPriceText),
              1 => l10n.proRateMonthly(monthlyPriceText),
              _ => l10n.proRateAnnual(annualPriceText),
            };
            final paymentTerms = isApplePlatform
                ? l10n.proAutoRenewalTermsApple(selectedRate)
                : l10n.proAutoRenewalTermsGoogle(selectedRate);
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Text(
                paymentTerms,
                textAlign: TextAlign.center,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant.withValues(
                    alpha: 0.8,
                  ),
                  fontSize: 10,
                  height: 1.35,
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 8),

        // Legal links: Terms of Use (iOS App Store EULA), License (AGPL-3.0) & Privacy Policy
        Builder(
          builder: (context) {
            final isApplePlatform =
                defaultTargetPlatform == TargetPlatform.iOS ||
                defaultTargetPlatform == TargetPlatform.macOS;
            final linkStyle = TextStyle(
              fontSize: 11,
              decoration: TextDecoration.underline,
              color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.85),
            );
            final separator = ExcludeSemantics(
              child: Text(
                '•',
                style: TextStyle(
                  fontSize: 10,
                  color: theme.colorScheme.onSurfaceVariant.withValues(
                    alpha: 0.5,
                  ),
                ),
              ),
            );
            return Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                if (isApplePlatform) ...[
                  TextButton(
                    style: TextButton.styleFrom(
                      visualDensity: VisualDensity.compact,
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                    ),
                    onPressed: () =>
                        _launchLegalUrl(AppConstants.appleStandardEulaUrl),
                    child: Text(l10n.termsOfUseEula, style: linkStyle),
                  ),
                  separator,
                ],
                TextButton(
                  style: TextButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                  ),
                  onPressed: () => _launchLegalUrl(AppConstants.licenseUrl),
                  child: Text(l10n.licenseAgplLabel, style: linkStyle),
                ),
                separator,
                TextButton(
                  style: TextButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                  ),
                  onPressed: () =>
                      _launchLegalUrl(AppConstants.privacyPolicyUrl),
                  child: Text(l10n.privacyPolicy, style: linkStyle),
                ),
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _buildFeatureRow(
    ThemeData theme, {
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: theme.colorScheme.primary.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 20, color: theme.colorScheme.primary),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: TextStyle(
                  color: theme.colorScheme.onSurfaceVariant,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPlanTile({
    required ThemeData theme,
    required bool isSelected,
    required String title,
    required String subtitle,
    required String price,
    required String? badge,
    required VoidCallback onTap,
  }) {
    return MergeSemantics(
      child: Semantics(
        button: true,
        selected: isSelected,
        inMutuallyExclusiveGroup: true,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Material(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(16),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: onTap,
                borderRadius: BorderRadius.circular(16),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(
                    vertical: 14,
                    horizontal: 16,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? theme.colorScheme.primary.withValues(alpha: 0.08)
                        : theme.colorScheme.surfaceContainerHighest.withValues(
                            alpha: 0.35,
                          ),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isSelected
                          ? theme.colorScheme.primary
                          : theme.colorScheme.outlineVariant.withValues(
                              alpha: 0.5,
                            ),
                      width: isSelected ? 2 : 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        isSelected
                            ? Icons.check_circle
                            : Icons.radio_button_unchecked,
                        color: isSelected
                            ? theme.colorScheme.primary
                            : theme.colorScheme.onSurfaceVariant.withValues(
                                alpha: 0.5,
                              ),
                        size: 22,
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              title,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                                color: isSelected
                                    ? theme.colorScheme.primary
                                    : null,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              subtitle,
                              style: TextStyle(
                                fontSize: 12,
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        price,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            if (badge != null)
              Positioned(
                top: -9,
                right: 14,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFC2410C),
                    borderRadius: BorderRadius.circular(8),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFC2410C).withValues(alpha: 0.35),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Text(
                    badge,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w900,
                      fontSize: 10,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _launchLegalUrl(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }
}
