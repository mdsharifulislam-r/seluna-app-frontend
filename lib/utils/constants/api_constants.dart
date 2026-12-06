abstract final class ApiConstants {
  static const connectTimeout = Duration(seconds: 60);
  static const receiveTimeout = Duration(seconds: 60);
  static const authorization = 'Authorization';
  static const bearer = 'Bearer';
  static const contentType = 'Content-Type';
  static const applicationJson = 'application/json';
  static const multipartFormData = 'multipart/form-data';
  static const googleMapApiKey = '';

  /// Base host URL for media / sockets
  static const String defaultHost = 'https://shariful5003.binarybards.online';

  /// Resolves relative media paths e.g. `/image/x.jpg` or `/api/v1/place/photo?...` to absolute URLs.
  static String? resolveMediaUrl(String? raw, {String host = defaultHost}) {
    if (raw == null || raw.trim().isEmpty) return null;
    final trimmed = raw.trim();
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return trimmed;
    }
    if (trimmed.startsWith('/api/')) {
      return '$host$trimmed';
    }
    if (trimmed.startsWith('/files/')) {
      return '$host$trimmed';
    }
    if (trimmed.startsWith('places/')) {
      final encoded = Uri.encodeComponent(trimmed);
      return '$host/api/v1/place/photo?name=$encoded&maxWidthPx=1200';
    }
    final path = trimmed.startsWith('/') ? trimmed : '/$trimmed';
    return '$host/files$path';
  }
}
