import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app_config.dart';
import 'iap_config.dart';
import 'l10n/app_localizations.dart';
import 'ui_shared.dart';
import 'upgrade/pro_store.dart';

/// What Pro adds. It is deliberately not a list of features the free app
/// withholds from the first save: the free app already gives a complete
/// collage at full quality, so this page sells more paper, more typefaces and
/// no ads.
List<(IconData, String)> proBenefits(AppLocalizations l) => [
  (Icons.block, l.benefitAds),
  (Icons.dashboard_customize_outlined, l.proFramesBenefit),
  (Icons.text_fields, l.benefitFonts),
  (Icons.palette_outlined, l.benefitColours),
];

String planLabel(AppLocalizations l, String productId) => switch (productId) {
  IAPConfig.weekly => l.planWeekly,
  IAPConfig.monthly => l.planMonthly,
  IAPConfig.yearly || IAPConfig.yearlyDiscount => l.planYearly,
  _ => l.planLifetime,
};

/// The one paywall. Prices come from the store and are never invented; with no
/// store, no key or no network it says so and leaves the free app working.
class ProPage extends ConsumerStatefulWidget {
  const ProPage({super.key, this.compact = false, this.discount = false});

  final bool compact;

  /// The discount offer shown immediately when the first paywall closes,
  /// with real discount products. Closing it goes home.
  final bool discount;

  @override
  ConsumerState<ProPage> createState() => _ProPageState();
}

class _ProPageState extends ConsumerState<ProPage> {
  late Future<Map<String, String?>> _prices;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _prices = _loadPrices();
  }

  List<String> get _ids =>
      widget.discount ? IAPConfig.discountProductIds : IAPConfig.productIds;

  Future<Map<String, String?>> _loadPrices() async {
    final store = ref.read(proProvider);
    await store.ensureReady();
    final entries = await Future.wait([
      for (final id in _ids) store.priceFor(id),
    ]);
    return {for (var i = 0; i < _ids.length; i++) _ids[i]: entries[i]};
  }

  void _close() {
    if (!widget.discount) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(builder: (_) => const ProPage(discount: true)),
      );
    } else {
      Navigator.of(context).popUntil((route) => route.isFirst);
    }
  }

  Future<void> _buy(String productId) async {
    final l = context.l;
    setState(() => _busy = true);
    final store = ref.read(proProvider);
    final outcome = await store.buy(productId);
    if (!mounted) return;
    setState(() => _busy = false);
    if (!mounted) return;
    switch (outcome) {
      case PurchaseOutcome.success:
        notice(context, l.proOwned);
      case PurchaseOutcome.unavailable:
        notice(context, l.proUnavailable);
      case PurchaseOutcome.cancelled:
        break;
      case PurchaseOutcome.failed:
        notice(context, l.proUnavailable);
    }
  }

  Future<void> _restore() async {
    final l = context.l;
    setState(() => _busy = true);
    final store = ref.read(proProvider);
    final ok = await store.restore();
    if (!mounted) return;
    setState(() => _busy = false);
    if (!mounted) return;
    notice(context, ok ? l.restored : l.noPurchases);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final theme = Theme.of(context);
    final store = ref.watch(proProvider);
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _close();
      },
      child: Scaffold(
      appBar: AppBar(
        title: Text(widget.discount ? l.discountTitle : l.proTitle),
        leading: IconButton(
          tooltip: l.close,
          onPressed: _close,
          icon: const Icon(Icons.close),
        ),
      ),
      body: SafeArea(
        top: false,
        child: ListenableBuilder(
          listenable: store,
          builder: (context, _) => ListView(
            padding: const EdgeInsets.fromLTRB(
              AppConfig.pagePadding,
              8,
              AppConfig.pagePadding,
              28,
            ),
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  gradient: LinearGradient(
                    begin: AlignmentDirectional.topStart,
                    end: AlignmentDirectional.bottomEnd,
                    colors: [
                      theme.colorScheme.primary,
                      Color.lerp(theme.colorScheme.primary, AppConfig.ochre, 0.55)!,
                    ],
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.auto_awesome, color: theme.colorScheme.onPrimary),
                    const SizedBox(height: 12),
                    Text(
                      widget.discount ? l.discountTitle : l.proTitle,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        color: theme.colorScheme.onPrimary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      widget.discount ? l.discountSub : l.proIntro,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onPrimary.withValues(alpha: 0.85),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              for (final (icon, label) in proBenefits(l))
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Row(
                    children: [
                      Icon(icon, size: 20, color: theme.colorScheme.primary),
                      const SizedBox(width: 12),
                      Expanded(child: Text(label, style: theme.textTheme.bodyLarge)),
                    ],
                  ),
                ),
              const SizedBox(height: 10),
              if (store.pro)
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceContainerHigh,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.check_circle, color: theme.colorScheme.primary),
                      const SizedBox(width: 12),
                      Expanded(child: Text(l.proOwned)),
                    ],
                  ),
                )
              else
                FutureBuilder<Map<String, String?>>(
                  future: _prices,
                  builder: (context, snapshot) {
                    final prices = snapshot.data;
                    final loading = snapshot.connectionState != ConnectionState.done;
                    if (loading) {
                      return const Padding(
                        padding: EdgeInsets.symmetric(vertical: 24),
                        child: Center(child: CircularProgressIndicator()),
                      );
                    }
                    final anyPrice = prices?.values.any((p) => p != null) ?? false;
                    if (!anyPrice) {
                      return Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.surfaceContainerHigh,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.storefront_outlined, color: theme.colorScheme.onSurfaceVariant),
                            const SizedBox(width: 12),
                            Expanded(child: Text(l.proUnavailable)),
                            TextButton(
                              onPressed: () async {
                                await store.retry();
                                if (mounted) {
                                  setState(() => _prices = _loadPrices());
                                }
                              },
                              child: Text(l.retry),
                            ),
                          ],
                        ),
                      );
                    }
                    return Column(
                      children: [
                        for (final id in _ids)
                          if (prices?[id] != null)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: _PlanTile(
                                label: planLabel(l, id),
                                price: prices![id]!,
                                highlight: id == IAPConfig.lifetime ||
                                    id == IAPConfig.lifetimeDiscount,
                                badge: id == IAPConfig.lifetime ||
                                        id == IAPConfig.lifetimeDiscount
                                    ? l.bestValue
                                    : null,
                                busy: _busy,
                                onTap: () => _buy(id),
                              ),
                            ),
                      ],
                    );
                  },
                ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: _busy ? null : _restore,
                child: Text(l.proRestore),
              ),
              const SizedBox(height: 8),
              Text(
                l.subscriptionNote,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  TextButton(
                    onPressed: () => openExternal(context, AppConfig.terms),
                    child: Text(l.terms),
                  ),
                  TextButton(
                    onPressed: () => openExternal(context, AppConfig.privacy),
                    child: Text(l.privacy),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      ),
    );
  }
}

class _PlanTile extends StatelessWidget {
  const _PlanTile({
    required this.label,
    required this.price,
    required this.onTap,
    required this.busy,
    this.highlight = false,
    this.badge,
  });

  final String label;
  final String price;
  final VoidCallback onTap;
  final bool busy;
  final bool highlight;
  final String? badge;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Material(
      color: highlight
          ? theme.colorScheme.primary.withValues(alpha: 0.1)
          : theme.colorScheme.surfaceContainerHigh,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: busy ? null : onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(label, style: theme.textTheme.titleMedium),
                        if (badge != null) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.primary,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              badge!,
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: theme.colorScheme.onPrimary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              Text(
                price,
                style: theme.textTheme.titleMedium?.copyWith(
                  color: theme.colorScheme.primary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A small Pro badge used in headers: hidden once Pro is active.
class ProBadge extends ConsumerWidget {
  const ProBadge({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final store = ref.watch(proProvider);
    return ListenableBuilder(
      listenable: store,
      builder: (context, _) {
        if (store.pro) return const SizedBox.shrink();
        return IconButton(
          tooltip: context.l.proTitle,
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const ProPage()),
          ),
          icon: const Icon(Icons.auto_awesome_outlined),
        );
      },
    );
  }
}
