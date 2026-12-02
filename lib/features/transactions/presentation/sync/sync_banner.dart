import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/format/formatters.dart';
import '../../../../core/widgets/app_icons.dart';
import '../../../../core/widgets/state_views.dart';
import 'sync_cubit.dart';
import '../../../../l10n/l10n.dart';

/// Avisa quando os dados exibidos podem não refletir a realidade.
class SyncBanner extends StatelessWidget {
  const SyncBanner({required this.formatters, super.key});

  final Formatters formatters;

  @override
  Widget build(BuildContext context) => BlocBuilder<SyncCubit, SyncState>(
    builder: (context, state) {
      final meta = state.meta;
      if (meta == null) return const SizedBox.shrink();
      final failure = state.failure;
      final when = formatters.dateTime(meta.syncedAt);
      if (!state.isOnline) {
        return NoticeBanner(
          icon: AppIcons.offline,
          message: context.l10n.syncOffline(when),
        );
      }
      if (failure != null) {
        return NoticeBanner(
          icon: AppIcons.refresh,
          message: context.l10n.syncFailed(
            failureMessage(context, failure),
            when,
          ),
        );
      }
      if (meta.isIncomplete) {
        return NoticeBanner(
          icon: AppIcons.warning,
          message: context.l10n.syncIncomplete(meta.inconsistentItems),
        );
      }
      return const SizedBox.shrink();
    },
  );
}
