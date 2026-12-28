import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

/// Opens verified external official links safely in the device browser.
class LinkLauncherService {
  LinkLauncherService._();

  static Future<void> openOfficialUrl(
    BuildContext context,
    String urlString,
  ) async {
    final Uri? uri = Uri.tryParse(urlString);
    if (uri == null || (uri.scheme != 'https' && uri.scheme != 'http')) {
      _showMessage(context, 'Invalid link address.');
      return;
    }

    try {
      final bool launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched && context.mounted) {
        _showMessage(context, 'Could not open $urlString in a browser.');
      }
    } catch (_) {
      if (context.mounted) {
        _showMessage(
          context,
          'Unable to open link right now. Please check your browser or internet connection.',
        );
      }
    }
  }

  static void _showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }
}
