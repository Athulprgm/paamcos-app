import 'package:url_launcher/url_launcher.dart';

/// Safe `tel:` / `mailto:` launch helpers. Every method returns `true` when
/// the platform handled the request, so callers can surface a snackbar.
class UrlLauncherHelper {
  UrlLauncherHelper._();

  static Future<bool> call(String? phone) async {
    final String raw = (phone ?? '').trim();
    if (raw.isEmpty) return false;
    final String digits = raw.replaceAll(RegExp(r'[^\d+]'), '');
    if (digits.isEmpty) return false;
    return _launch(Uri(scheme: 'tel', path: digits));
  }

  static Future<bool> whatsapp(String? phone, {String? message}) async {
    final String raw = (phone ?? '').trim();
    if (raw.isEmpty) return false;
    final String digits = raw.replaceAll(RegExp(r'\D'), '');
    if (digits.isEmpty) return false;
    final String phoneWithCountry = digits.length == 10 ? '91$digits' : digits;
    final Uri uri = Uri.parse(
        'https://wa.me/$phoneWithCountry${message != null && message.isNotEmpty ? '?text=${Uri.encodeComponent(message)}' : ''}');
    return _launch(uri);
  }

  static Future<bool> email(
    String? address, {
    String? subject,
    String? body,
  }) async {
    final String raw = (address ?? '').trim();
    if (raw.isEmpty || !raw.contains('@')) return false;
    return _launch(
      Uri(
        scheme: 'mailto',
        path: raw,
        queryParameters: <String, String>{
          if (subject != null && subject.isNotEmpty) 'subject': subject,
          if (body != null && body.isNotEmpty) 'body': body,
        },
      ),
    );
  }

  /// Opens an in-app route link carried inside a notification deep link.
  static Future<bool> openExternal(String url) async {
    final Uri? uri = Uri.tryParse(url);
    if (uri == null) return false;
    return _launch(uri);
  }

  static Future<bool> _launch(Uri uri) async {
    try {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      return false;
    }
  }
}
