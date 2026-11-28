import 'package:material_ui/material_ui.dart';

import 'app/samaveda_app.dart';
import 'core/backend/backend.dart';
import 'core/preview/preview_mode.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  PreviewMode.checkCompatible(
    preview: PreviewMode.enabled,
    backendEnabled: Backend.enabled,
  );
  await Backend.init();
  runApp(const SaMaVeDaApp());
}
