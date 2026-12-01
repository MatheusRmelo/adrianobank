import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/format/formatters.dart';
import '../../../../core/widgets/app_icons.dart';
import '../../../../core/widgets/state_views.dart';
import 'sync_cubit.dart';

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
          message:
              'Sem conexão. Os dados são de $when e podem estar '
              'desatualizados.',
        );
      }
      if (failure != null) {
        return NoticeBanner(
          icon: AppIcons.refresh,
          message:
              '${failureMessage(failure)} Os dados são de $when e podem '
              'estar desatualizados.',
        );
      }
      if (meta.isIncomplete) {
        return NoticeBanner(
          icon: AppIcons.warning,
          message:
              'Parte das transações não pôde ser lida '
              '(${meta.inconsistentItems}). Saldo e totais podem estar '
              'incompletos.',
        );
      }
      return const SizedBox.shrink();
    },
  );
}
