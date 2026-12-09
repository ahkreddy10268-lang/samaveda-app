import 'package:material_ui/material_ui.dart';

import '../../design_system/design_system.dart';

import 'package:url_launcher/url_launcher.dart';

/// Links that leave the app (maps, phone). Tests replace [opener].
abstract final class ExternalLinks {
  static Future<bool> Function(Uri uri) opener = (Uri uri) =>
      launchUrl(uri, mode: LaunchMode.externalApplication);

  /// Google Maps search; opens the Maps app when installed, else the browser.
  static Uri mapsSearch(String query) => Uri.https(
    'www.google.com',
    '/maps/search/',
    <String, String>{'api': '1', 'query': query},
  );

  /// Google Maps directions to [destination] from the current location.
  static Uri mapsDirections(String destination) => Uri.https(
    'www.google.com',
    '/maps/dir/',
    <String, String>{'api': '1', 'destination': destination},
  );

  static Uri phone(String number) =>
      Uri(scheme: 'tel', path: number.replaceAll(' ', ''));

  /// Opens [uri]; says plainly when no app can handle it.
  static Future<void> open(
    BuildContext context,
    Uri uri, {
    required String failure,
  }) async {
    final void Function(String) toast = svToaster(context);
    bool ok;
    try {
      ok = await opener(uri);
    } catch (_) {
      ok = false;
    }
    if (!ok) {
      toast(failure);
    }
  }
}
