import 'dart:async';
import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

/// Opens verified external official links safely in the device browser when
/// connectivity is available, with clear offline feedback otherwise.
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

    final bool online = await _hasHostConnectivity(uri.host);
    if (!online) {
      if (context.mounted) {
        _showMessage(
          context,
          'You appear to be offline. Connect to the internet to open ${uri.host}.',
        );
      }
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

  static Future<bool> _hasHostConnectivity(String host) async {
    if (host.isEmpty) {
      return false;
    }
    try {
      final List<InternetAddress> result = await InternetAddress.lookup(host)
          .timeout(const Duration(seconds: 3));
      return result.isNotEmpty && result.first.rawAddress.isNotEmpty;
    } on SocketException {
      return false;
    } on TimeoutException {
      return false;
    }
  }

  static void _showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}
