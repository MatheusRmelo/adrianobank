import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/app_icons.dart';
import '../../../core/widgets/kit.dart';
import '../domain/authenticator.dart';
import 'preferences_cubit.dart';
import '../../../l10n/l10n.dart';

/// Mostra o motivo quando a autenticação não libera. Devolve se liberou.
bool reportAuth(BuildContext context, AuthResult result) {
  final message = switch (result) {
    AuthResult.success => null,
    AuthResult.denied => context.l10n.authDenied,
    AuthResult.unavailable => context.l10n.authUnavailable,
    AuthResult.lockedOut => context.l10n.authLockedOut,
    AuthResult.failed => context.l10n.authFailed,
  };
  if (message != null && context.mounted) {
    showToast(context, message, icon: AppIcons.lock);
  }
  return result == AuthResult.success;
}

/// Botão de olho, igual em todas as telas com valores.
class PrivacyButton extends StatelessWidget {
  const PrivacyButton({this.foreground, this.background, super.key});

  final Color? foreground;
  final Color? background;

  @override
  Widget build(BuildContext context) {
    final hidden = context.select<PreferencesCubit, bool>(
      (cubit) => cubit.state.hideBalance,
    );
    return RoundButton(
      icon: hidden ? AppIcons.hide : AppIcons.show,
      label: hidden ? context.l10n.showValues : context.l10n.hideValues,
      foreground: foreground,
      background: background,
      onTap: () async {
        final result = await context.read<PreferencesCubit>().toggleBalance();
        if (context.mounted) reportAuth(context, result);
      },
    );
  }
}
