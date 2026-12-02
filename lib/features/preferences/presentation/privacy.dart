import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/app_icons.dart';
import '../../../core/widgets/kit.dart';
import '../domain/authenticator.dart';
import 'preferences_cubit.dart';

/// Mostra o motivo quando a autenticação não libera. Devolve se liberou.
bool reportAuth(BuildContext context, AuthResult result) {
  final message = switch (result) {
    AuthResult.success => null,
    AuthResult.denied => 'Não foi possível confirmar que é você',
    AuthResult.unavailable =>
      'Cadastre uma biometria ou um bloqueio de tela no aparelho',
    AuthResult.lockedOut => 'Muitas tentativas. Tente de novo mais tarde',
    AuthResult.failed => 'A verificação não abriu. Tente de novo',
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
      label: hidden ? 'Exibir valores' : 'Ocultar valores',
      foreground: foreground,
      background: background,
      onTap: () async {
        final result = await context.read<PreferencesCubit>().toggleBalance();
        if (context.mounted) reportAuth(context, result);
      },
    );
  }
}
