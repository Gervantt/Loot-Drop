import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';

import '../blocs/game_detail/game_detail_cubit.dart';
import '../blocs/stores/stores_cubit.dart';
import '../core/routing/app_routes.dart';
import '../core/theme/app_tokens.dart';
import '../core/theme/loot_theme.dart';
import '../models/game_detail.dart';
import '../repositories/deals_repository.dart';
import '../widgets/cheapest_ever_card.dart';
import '../widgets/deal_card.dart';
import '../widgets/error_view.dart';
import '../widgets/fill_remaining_sliver.dart';
import '../widgets/game_image.dart';
import '../widgets/game_meta.dart';
import '../widgets/store_price_row.dart';

/// Pushed full-screen route: header image (Hero from the card), cheapest-ever
/// block and every store's price. Has its own cubit, created for this screen.
class GameDetailScreen extends StatelessWidget {
  const GameDetailScreen({super.key, required this.args});

  final GameDetailArgs args;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      // create is a callback → context.read is right here.
      create: (context) => GameDetailCubit(context.read<DealsRepository>(), args.gameID)..load(),
      child: _GameDetailView(args: args),
    );
  }
}

class _GameDetailView extends StatelessWidget {
  const _GameDetailView({required this.args});

  final GameDetailArgs args;

  @override
  Widget build(BuildContext context) {
    final margin = AppSpace.screenMargin(context);
    return Scaffold(
      body: BlocBuilder<GameDetailCubit, GameDetailState>(
        builder: (context, state) {
          final detail = state is GameDetailLoaded ? state.detail : null;
          return CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: _Header(args: args, detail: detail),
              ),
              switch (state) {
                GameDetailLoading() => FillRemainingSliver(
                  child: _LoadingBody(title: args.title, margin: margin),
                ),
                GameDetailError(:final message) => FillRemainingSliver(
                  child: ErrorView(
                    title: 'Couldn’t load prices',
                    message: message,
                    onRetry: () => context.read<GameDetailCubit>().retry(),
                  ),
                ),
                GameDetailLoaded(:final detail) => SliverPadding(
                  // Bottom padding keeps the last row clear of the FAB.
                  padding: EdgeInsets.fromLTRB(margin, AppSpace.lg, margin, 112),
                  sliver: SliverToBoxAdapter(
                    child: _DetailBody(args: args, detail: detail),
                  ),
                ),
              },
            ],
          );
        },
      ),
    );
  }
}

/// Full-width image under the status bar, with a round back button on top.
class _Header extends StatelessWidget {
  const _Header({required this.args, required this.detail});

  final GameDetailArgs args;
  final GameDetail? detail;

  @override
  Widget build(BuildContext context) {
    final loot = LootTheme.of(context);
    // Prefer the card's URL so the Hero flies the very same picture.
    final url = args.imageUrl ?? detail?.imageUrl ?? '';
    return Stack(
      children: [
        Hero(
          tag: DealCard.heroTag(args.gameID),
          child: GameImage(url: url, fallbackUrl: args.fallbackImageUrl ?? detail?.thumb),
        ),
        Positioned(
          top: MediaQuery.paddingOf(context).top + AppSpace.sm,
          left: AppSpace.sm,
          child: Material(
            color: loot.imageScrim,
            shape: const CircleBorder(),
            child: IconButton(
              tooltip: 'Back',
              color: loot.onImageScrim,
              icon: const Icon(Icons.arrow_back),
              onPressed: () => Navigator.of(context).maybePop(),
            ),
          ),
        ),
      ],
    );
  }
}

class _LoadingBody extends StatelessWidget {
  const _LoadingBody({required this.title, required this.margin});

  final String? title;
  final double margin;

  @override
  Widget build(BuildContext context) {
    final known = title;
    return Padding(
      padding: EdgeInsets.fromLTRB(margin, AppSpace.lg, margin, AppSpace.lg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (known != null)
            Text(
              known,
              style: Theme.of(context).textTheme.titleLarge,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: AppSpace.xxl),
            child: Center(child: CircularProgressIndicator()),
          ),
        ],
      ),
    );
  }
}

class _DetailBody extends StatelessWidget {
  const _DetailBody({required this.args, required this.detail});

  final GameDetailArgs args;
  final GameDetail detail;

  Future<void> _open(BuildContext context, String url) async {
    final messenger = ScaffoldMessenger.of(context);
    final opened = await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    if (!opened) {
      messenger.showSnackBar(const SnackBar(content: Text('Couldn’t open the store page.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final rating = args.steamRatingText;
    final count = detail.deals.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(detail.title, style: text.titleLarge, maxLines: 3, overflow: TextOverflow.ellipsis),
        if (rating != null || args.metacriticScore > 0) ...[
          const SizedBox(height: 6),
          Wrap(
            spacing: AppSpace.md,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (rating != null) RatingLabel(text: '$rating on Steam', fontSize: 13),
              if (args.metacriticScore > 0) McChip(score: args.metacriticScore),
            ],
          ),
        ],
        const SizedBox(height: AppSpace.lg),
        CheapestEverCard(detail: detail),
        const SizedBox(height: AppSpace.lg),
        Row(
          children: [
            Expanded(child: Text('Prices in stores', style: text.titleMedium)),
            Text(
              count == 1 ? '1 store' : '$count stores',
              style: text.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ],
        ),
        const SizedBox(height: AppSpace.sm),
        if (detail.deals.isNotEmpty)
          Card(
            child: BlocBuilder<StoresCubit, StoresState>(
              builder: (context, stores) => Column(
                children: [
                  for (var i = 0; i < detail.deals.length; i++) ...[
                    if (i > 0) const Divider(),
                    StorePriceRow(
                      price: detail.deals[i],
                      store: stores.byId(detail.deals[i].storeID),
                      isBest: i == 0,
                      onOpen: () => _open(context, detail.deals[i].redirectUrl),
                    ),
                  ],
                ],
              ),
            ),
          ),
      ],
    );
  }
}
