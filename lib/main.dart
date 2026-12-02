import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/app.dart';
import 'app/dependencies.dart';
import 'core/config/env.dart';
import 'core/database/encrypted_database.dart';
import 'core/observability/observability.dart';
import 'features/preferences/data/shared_preferences_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final Env env;
  try {
    env = Env.fromDefines();
  } on EnvException catch (error) {
    runApp(StartupErrorApp(message: '$error'));
    return;
  }
  await runObserved(env, () => _start(env));
}

Future<void> _start(Env env) async {
  try {
    await initializeDateFormatting();
    final dependencies = buildDependencies(
      env: env,
      database: await EncryptedDatabase(const SecureKeyStore()).open(),
      preferences: SharedPreferencesRepository(
        await SharedPreferences.getInstance(),
      ),
      reporter: reporterFor(env),
    );
    runApp(AdrianoBankApp(dependencies: dependencies));
  } on Object catch (error, stackTrace) {
    reporterFor(env).report(error, stackTrace);
    runApp(const StartupErrorApp());
  }
}
