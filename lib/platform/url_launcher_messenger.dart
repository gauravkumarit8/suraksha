import 'package:url_launcher/url_launcher.dart';

import '../core/ports.dart';

/// Opens the system SMS composer / dialer. Requires no SMS or CALL_PHONE
/// permission: the person always presses Send / Call themselves.
class UrlLauncherMessenger implements MessageLauncher {
  @override
  Future<bool> openSms(List<String> phones, String body) async {
    if (phones.isEmpty) return false;
    // encodeComponent writes spaces as %20 (Uri.queryParameters would write
    // '+', which some SMS apps show literally).
    final uri = Uri.parse(
      'sms:${phones.join(',')}?body=${Uri.encodeComponent(body)}',
    );
    try {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      return false;
    }
  }

  @override
  Future<bool> dial(String number) async {
    try {
      return await launchUrl(
        Uri(scheme: 'tel', path: number),
        mode: LaunchMode.externalApplication,
      );
    } catch (_) {
      return false;
    }
  }
}
