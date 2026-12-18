import 'package:material_ui/material_ui.dart';

import 'app/samaveda_app.dart';
import 'core/backend/backend.dart';
import 'core/preview/preview_mode.dart';
import 'core/sound/soloud_sound.dart';
import 'core/sound/sound_port.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  PreviewMode.checkCompatible(
    preview: PreviewMode.previewAuth,
    backendEnabled: Backend.enabled,
  );
  await Backend.init();
  await Sound.settings.load();
  Sound.port = SoloudSound(Sound.settings);
  runApp(const SaMaVeDaApp());
}
