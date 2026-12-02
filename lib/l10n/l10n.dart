import 'package:material_ui/material_ui.dart';

import 'app_localizations.dart';

export 'app_localizations.dart';

/// Português do Brasil é o padrão; inglês para aparelhos em outro idioma.
const defaultLocale = Locale('pt', 'BR');

/// Textos do app e dos componentes do Flutter (calendário, campos de texto).
final appLocalizations = <LocalizationsDelegate<dynamic>>[
  L10n.delegate,
  ...GlobalMaterialLocalizations.delegates,
];

extension L10nContext on BuildContext {
  L10n get l10n => L10n.of(this);
}

/// Idioma do aparelho quando suportado; senão, português.
Locale resolveLocale(Locale? device, Iterable<Locale> supported) =>
    device?.languageCode == 'en' ? const Locale('en') : defaultLocale;

/// Textos fora da árvore de widgets (ex.: diálogo de biometria do sistema).
L10n l10nFor(Locale locale) => lookupL10n(
  L10n.supportedLocales.any((it) => it.languageCode == locale.languageCode)
      ? locale
      : defaultLocale,
);
