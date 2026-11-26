import 'package:material_ui/material_ui.dart';

import 'app/samaveda_app.dart';
import 'core/backend/backend.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Backend.init();
  runApp(const SaMaVeDaApp());
}
