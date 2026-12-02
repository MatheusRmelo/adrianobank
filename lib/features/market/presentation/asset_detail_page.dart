import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/format/formatters.dart';
import '../../../core/money/money.dart';
import '../../../core/widgets/app_icons.dart';
import '../../../core/widgets/app_theme.dart';
import '../../../core/widgets/kit.dart';
import '../../../core/widgets/loading.dart';
import '../../../core/widgets/state_views.dart';
import '../../preferences/presentation/privacy.dart';
import '../domain/market.dart';
import 'asset_position_card.dart';
import 'market_cubit.dart';
import '../../../l10n/l10n.dart';

class AssetDetailPage extends StatelessWidget {
  const AssetDetailPage({
    required this.asset,
    required this.formatters,
    super.key,
  });

  final CryptoAsset asset;
  final Formatters formatters;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Column(
      children: [
        PageHeader(
          title: '${asset.label} · ${asset.symbol}',
          trailing: const PrivacyButton(),
        ),
        Expanded(
          child: LoadingGate(
            loading: context.select<AssetHistoryCubit, bool>(
              (cubit) =>
                  cubit.state.history == null && cubit.state.failure == null,
            ),
            child: SingleChildScrollView(
              child: Column(
                children: [
                  BlocBuilder<AssetHistoryCubit, AssetHistoryState>(
                    builder: (context, state) {
                      final history = state.history;
                      final failure = state.failure;
                      return history != null
                          ? _History(history: history, formatters: formatters)
                          : failure != null
                          ? MessageView.failure(
                              failure,
                              onRetry: context.read<AssetHistoryCubit>().load,
                            )
                          : const SkeletonList(count: 3);
                    },
                  ),
                  AssetPositionCard(asset: asset, formatters: formatters),
                ],
              ),
            ),
          ),
        ),
      ],
    ),
  );
}

class _History extends StatefulWidget {
  const _History({required this.history, required this.formatters});

  final Cached<List<PricePoint>> history;
  final Formatters formatters;

  @override
  State<_History> createState() => _HistoryState();
}

class _HistoryState extends State<_History> {
  int? _selected;

  @override
  Widget build(BuildContext context) {
    final points = widget.history.value;
    final formatters = widget.formatters;
    final point = points[_selected ?? points.length - 1];
    String price(PricePoint p) => formatters.money(Money.fromDecimal(p.price));
    final sorted = [...points]..sort((a, b) => a.price.compareTo(b.price));
    final muted = context.texts.bodySmall?.copyWith(
      color: context.colors.muted,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.history.isStale)
          NoticeBanner(
            icon: AppIcons.offline,
            message: context.l10n.historyStale(
              formatters.dateTime(widget.history.fetchedAt),
            ),
          ),
        Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                context.l10n.priceAt(formatters.dateTime(point.time)),
                style: muted,
              ),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(price(point), style: context.texts.displaySmall),
              ),
              const SizedBox(height: 24),
              Semantics(
                label: context.l10n.priceSemantics(
                  price(sorted.first),
                  price(sorted.last),
                ),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    void select(double x) => setState(
                      () => _selected =
                          (x / constraints.maxWidth * (points.length - 1))
                              .round()
                              .clamp(0, points.length - 1),
                    );
                    return GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTapDown: (d) => select(d.localPosition.dx),
                      onHorizontalDragUpdate: (d) => select(d.localPosition.dx),
                      child: CustomPaint(
                        size: Size(constraints.maxWidth, 180),
                        painter: _LinePainter(
                          points: points,
                          selected: _selected,
                          color: context.colors.chartIncome,
                          guide: context.colors.muted,
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 8),
              Text(
                context.l10n.priceRange(
                  price(sorted.first),
                  price(sorted.last),
                ),
                style: muted,
              ),
              const SizedBox(height: 8),
              Text(context.l10n.coinGeckoAttribution, style: muted),
            ],
          ),
        ),
      ],
    );
  }
}

class _LinePainter extends CustomPainter {
  _LinePainter({
    required this.points,
    required this.selected,
    required this.color,
    required this.guide,
  });

  final List<PricePoint> points;
  final int? selected;
  final Color color;
  final Color guide;

  @override
  void paint(Canvas canvas, Size size) {
    // double apenas para posicionar pixels.
    final values = [for (final p in points) p.price.toDouble()];
    final low = values.reduce((a, b) => a < b ? a : b);
    final high = values.reduce((a, b) => a > b ? a : b);
    Offset at(int i) => Offset(
      points.length == 1
          ? size.width / 2
          : size.width * i / (points.length - 1),
      high == low
          ? size.height / 2
          : 8 + (size.height - 16) * (1 - (values[i] - low) / (high - low)),
    );

    final path = Path()..moveTo(at(0).dx, at(0).dy);
    for (var i = 1; i < points.length; i++) {
      path.lineTo(at(i).dx, at(i).dy);
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..strokeJoin = StrokeJoin.round,
    );

    final marker = at(selected ?? points.length - 1);
    if (selected != null) {
      canvas.drawLine(
        Offset(marker.dx, 0),
        Offset(marker.dx, size.height),
        Paint()..color = guide,
      );
    }
    canvas.drawCircle(marker, 4, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_LinePainter old) =>
      old.points != points || old.selected != selected || old.color != color;
}
