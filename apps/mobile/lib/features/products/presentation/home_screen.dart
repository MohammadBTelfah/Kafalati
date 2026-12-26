import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/motion/motion.dart';
import '../../../core/router/routes.dart';
import '../../../core/text/search_text.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/time/today.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../auth/presentation/user_avatar.dart';
import '../../reminders/presentation/reminder_controller.dart';
import '../../reminders/presentation/reminders_off_notice.dart';
import '../../shell/presentation/app_shell.dart';
import '../../sync/presentation/sync_controller.dart';
import '../../sync/presentation/sync_status.dart';
import '../data/product_providers.dart';
import '../domain/product.dart';
import 'message_paper.dart';
import 'product_loader.dart';
import 'product_row.dart';
import 'product_swipe.dart';
import 'receipt_carousel.dart';
import 'status_label.dart';
import 'warranty_overview.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final _search = TextEditingController();
  final _scroll = ScrollController();
  WarrantyStatus? _status;

  /// The rows arrive one after another only once, not on every search or scroll.
  bool _introduced = false;

  @override
  void initState() {
    super.initState();
    _search.addListener(() => setState(() {}));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      unawaited(ref.read(cleanUpProvider)());
      final auth = ref.read(authControllerProvider).value;
      if (auth is! SignedIn || !auth.photoFailed) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context).photoFailedAfterRegister),
          duration: const Duration(seconds: 8),
        ),
      );
    });
  }

  @override
  void dispose() {
    _search.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _showAll() {
    _search.clear();
    setState(() => _status = null);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final auth = ref.watch(authControllerProvider).value;
    final products = ref.watch(productsProvider);
    final sync = ref.watch(syncControllerProvider);
    if (!_introduced && (products.value?.isNotEmpty ?? false)) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _introduced = true);
    }
    void add() => context.go(Routes.newProduct);

    return Scaffold(
      appBar: AppBar(
        leading: const MenuButton(),
        title: Text(l10n.homeTitle),
        actions: [
          if (auth is SignedIn)
            IconButton(
              tooltip: l10n.myPage,
              onPressed: () => context.go(Routes.myPage),
              icon: UserAvatar(user: auth.user, size: 36),
            ),
        ],
      ),
      body: switch (products) {
        AsyncValue(hasError: true) => LoadErrorPaper(
          onRetry: () => reloadProducts(ref),
        ),
        AsyncValue(value: null) => const Center(
          child: CircularProgressIndicator(),
        ),
        // A new phone: the products are on their way.
        AsyncValue(value: []) when sync.running && !sync.ready => Center(
          child: Semantics(
            label: l10n.syncLoading,
            child: const CircularProgressIndicator(),
          ),
        ),
        AsyncValue(value: []) => Column(
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 20, 20, 0),
              child: SyncIssuesNotice(),
            ),
            Expanded(
              child: MessagePaper(
                title: l10n.homeEmptyTitle,
                body: l10n.homeEmptyBody,
                action: FilledButton(
                  onPressed: add,
                  child: Text(l10n.addProduct),
                ),
              ),
            ),
          ],
        ),
        AsyncValue(value: final all?) => _ProductList(
          all: all,
          search: _search,
          status: _status,
          onStatus: (status) => setState(() => _status = status),
          onShowAll: _showAll,
          scroll: _scroll,
          introduce: !_introduced,
        ),
      },
    );
  }
}

class _ProductList extends ConsumerWidget {
  const _ProductList({
    required this.all,
    required this.search,
    required this.status,
    required this.onStatus,
    required this.onShowAll,
    required this.scroll,
    required this.introduce,
  });

  final List<Product> all;
  final TextEditingController search;
  final WarrantyStatus? status;
  final ValueChanged<WarrantyStatus?> onStatus;
  final VoidCallback onShowAll;
  final ScrollController scroll;
  final bool introduce;

  static const _maxWidth = 640.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final today = ref.watch(todayProvider);
    final query = searchText(search.text);
    // Sorted by the end of the warranty.
    final covered = [
      for (final product in all)
        if (product.daysLeft(today) >= 0) product,
    ];
    // Results come first while searching.
    final featured = query.isEmpty
        ? covered.take(ReceiptCarousel.maxReceipts).toList()
        : const <Product>[];
    final single = featured.length == 1 ? featured.single : null;
    final shown = [
      for (final product in all)
        // A receipt alone above already shows it, unless the user filters the list.
        if ((status == null
                ? product.id != single?.id
                : product.status(today) == status) &&
            (query.isEmpty || product.matches(query)))
          product,
    ];
    final width = MediaQuery.sizeOf(context).width;
    final side = width > _maxWidth + 40 ? (width - _maxWidth) / 2 : 20.0;

    return RefreshIndicator(
      onRefresh: ref.read(syncControllerProvider.notifier).sync,
      child: CustomScrollView(
        controller: scroll,
        physics: const AlwaysScrollableScrollPhysics(),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        slivers: [
          SliverToBoxAdapter(
            child: _Collapsing(
              scroll: scroll,
              child: _Summary(all: all, side: side),
            ),
          ),
          SliverPadding(
            padding: EdgeInsets.fromLTRB(side, 16, side, 0),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SyncIssuesNotice(),
                  if (featured.isNotEmpty) ...[
                    Entrance(
                      index: 0,
                      play: introduce,
                      child: single == null
                          ? ReceiptCarousel(products: featured, today: today)
                          : ProductSwipe(
                              key: ValueKey(single.id),
                              product: single,
                              child: WarrantyReceipt(
                                product: single,
                                today: today,
                              ),
                            ),
                    ),
                    const SizedBox(height: 20),
                    WarrantyOverview(
                      covered: covered,
                      today: today,
                      introduce: introduce,
                    ),
                  ],
                  if (ref.watch(reminderControllerProvider) == false) ...[
                    const RemindersOffNotice(),
                    const SizedBox(height: 20),
                  ],
                  TextField(
                    controller: search,
                    textInputAction: TextInputAction.search,
                    decoration: InputDecoration(
                      hintText: l10n.searchHint,
                      filled: true,
                      fillColor: context.colors.surface,
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: context.colors.border),
                      ),
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: search.text.isEmpty
                          ? null
                          : IconButton(
                              tooltip: l10n.clearSearch,
                              onPressed: search.clear,
                              icon: const Icon(Icons.close),
                            ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  _StatusFilter(
                    all: all,
                    selected: status,
                    onSelected: onStatus,
                  ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: EdgeInsets.fromLTRB(side, 4, side, 32),
            sliver: shown.isEmpty && (status != null || query.isNotEmpty)
                ? SliverToBoxAdapter(
                    child: MessagePaper(
                      title: l10n.noResultsTitle,
                      body: l10n.noResultsBody,
                      action: OutlinedButton(
                        onPressed: onShowAll,
                        child: Text(l10n.showAll),
                      ),
                    ),
                  )
                : SliverList.separated(
                    itemCount: shown.length,
                    itemBuilder: (_, index) => Entrance(
                      key: ValueKey(shown[index].id),
                      // After the receipt above.
                      index: index + 1,
                      play: introduce,
                      child: ProductSwipe(
                        product: shown[index],
                        child: ProductRow(shown[index]),
                      ),
                    ),
                    separatorBuilder: (_, _) =>
                        Divider(height: 1, color: context.colors.border),
                  ),
          ),
        ],
      ),
    );
  }
}

/// Scrolls away more slowly than the page and fades, so the header seems to fold up. The
/// height stays free, because large text needs more of it.
class _Collapsing extends StatelessWidget {
  const _Collapsing({required this.scroll, required this.child});

  final ScrollController scroll;
  final Widget child;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: context.colors.background,
    child: ClipRect(
      child: reduceMotion(context)
          ? child
          : AnimatedBuilder(
              animation: scroll,
              child: child,
              builder: (_, child) {
                final offset = scroll.hasClients
                    ? scroll.offset.clamp(0.0, 200.0)
                    : 0.0;
                return Opacity(
                  opacity: (1 - offset / 110).clamp(0.0, 1.0),
                  alwaysIncludeSemantics: true,
                  child: Transform.translate(
                    offset: Offset(0, offset * 0.5),
                    child: child,
                  ),
                );
              },
            ),
    ),
  );
}

/// What needs attention, in one sentence.
class _Summary extends ConsumerWidget {
  const _Summary({required this.all, required this.side});

  final List<Product> all;
  final double side;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final today = ref.watch(todayProvider);
    final soon = all.where((p) => p.status(today) == WarrantyStatus.soon);
    return Container(
      color: context.colors.background,
      padding: EdgeInsets.fromLTRB(side, 4, side, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            soon.isEmpty ? l10n.summaryValid : l10n.summarySoon(soon.length),
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 4),
          const SyncStatusLine(),
        ],
      ),
    );
  }
}

class _StatusFilter extends ConsumerWidget {
  const _StatusFilter({
    required this.all,
    required this.selected,
    required this.onSelected,
  });

  final List<Product> all;
  final WarrantyStatus? selected;
  final ValueChanged<WarrantyStatus?> onSelected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final today = ref.watch(todayProvider);
    int count(WarrantyStatus status) =>
        all.where((product) => product.status(today) == status).length;

    // One line that scrolls sideways, so the products stay near the top.
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      clipBehavior: Clip.none,
      child: Row(
        spacing: 8,
        children: [
          ChoiceChip(
            label: Text('${l10n.filterAll} ${all.length}'),
            selected: selected == null,
            onSelected: (_) => onSelected(null),
          ),
          for (final status in const [
            WarrantyStatus.soon,
            WarrantyStatus.valid,
            WarrantyStatus.expired,
          ])
            ChoiceChip(
              label: Text('${status.label(l10n)} ${count(status)}'),
              selected: selected == status,
              onSelected: (on) => onSelected(on ? status : null),
            ),
        ],
      ),
    );
  }
}
