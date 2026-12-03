import 'package:url_launcher/url_launcher.dart';

/// Helper service for launching external map applications.
class MapService {
  /// Opens Google Maps with a given latitude/longitude or search query.
  /// Returns [true] if Google Maps was launched successfully, [false] otherwise.
  static Future<bool> openGoogleMaps({double? lat, double? lng}) async {
    final Uri uri;
    if (lat != null && lng != null) {
      uri = Uri.parse(
        'https://www.google.com/maps/search/?api=1&query=$lat,$lng',
      );
    } else {
      uri = Uri.parse('https://www.google.com/maps');
    }

    try {
      if (await canLaunchUrl(uri)) {
        return await launchUrl(
          uri,
          mode: LaunchMode.externalApplication,
        );
      }
    } catch (_) {}
    return false;
  }
}
