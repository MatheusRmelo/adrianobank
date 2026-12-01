import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/app.dart';
import 'app/dependencies.dart';
import 'core/config/env.dart';
import 'core/database/encrypted_database.dart';
import 'features/preferences/data/shared_preferences_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    final env = Env.fromDefines();
    await initializeDateFormatting('pt_BR');
    final dependencies = buildDependencies(
      env: env,
      database: await EncryptedDatabase(const SecureKeyStore()).open(),
      preferences: SharedPreferencesRepository(
        await SharedPreferences.getInstance(),
      ),
    );
    runApp(AdrianoBankApp(dependencies: dependencies));
  } on EnvException catch (error) {
    runApp(StartupErrorApp(message: '$error'));
  } on Object {
    runApp(
      const StartupErrorApp(message: 'Feche o aplicativo e abra novamente.'),
    );
  }
}
