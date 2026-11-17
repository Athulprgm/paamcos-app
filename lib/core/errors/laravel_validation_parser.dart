/// Extracts Laravel HTTP 422 payloads into a flat `field -> message` map.
///
/// Accepted shapes:
/// ```json
/// { "errors": { "mobile": ["The mobile must be 10 digits."] } }
/// { "message": "The given data was invalid.", "errors": { ... } }
/// { "mobile": ["The mobile must be 10 digits."] }
/// { "errors": "Something went wrong" }
/// ```
class LaravelValidationParser {
  LaravelValidationParser._();

  static Map<String, String> parse(dynamic data) {
    final Map<String, String> out = <String, String>{};
    if (data is! Map) return out;

    final Map<String, dynamic> root = Map<String, dynamic>.from(data);

    // `errors` may be a map of lists, a map of strings or a plain string.
    final dynamic errors = root['errors'] ?? root['data']?['errors'];
    if (errors is Map) {
      errors.forEach((key, value) {
        final String field = key.toString();
        if (value is List && value.isNotEmpty) {
          out[field] = value.first.toString();
        } else if (value is String && value.trim().isNotEmpty) {
          out[field] = value;
        }
      });
      if (out.isNotEmpty) return out;
    } else if (errors is String && errors.trim().isNotEmpty) {
      out['_form'] = errors;
      return out;
    }

    // Bare `{ "field": ["msg"] }` payloads.
    root.forEach((key, value) {
      if (value is List && value.isNotEmpty && value.first is String) {
        out[key] = value.first.toString();
      } else if (value is String && key != 'message' && key != 'status') {
        out[key] = value;
      }
    });

    return out;
  }

  /// First available message anywhere in the payload (form level banner text).
  static String? firstMessage(dynamic data) {
    if (data is! Map) return null;
    final Map<String, dynamic> root = Map<String, dynamic>.from(data);
    final dynamic message = root['message'] ?? root['error'] ?? root['detail'];
    if (message is String && message.trim().isNotEmpty) return message;

    final Map<String, String> errors = parse(data);
    if (errors.containsKey('_form')) return errors['_form'];
    if (errors.isNotEmpty) return errors.values.first;
    return null;
  }

  /// Reads a top level scalar (used by the 403 status trap interceptor).
  static dynamic read(dynamic data, String key) {
    if (data is Map) {
      final dynamic direct = data[key];
      if (direct != null) return direct;
      final dynamic nested = data['data'];
      if (nested is Map && nested[key] != null) return nested[key];
      final dynamic errors = data['errors'];
      if (errors is Map && errors[key] != null) {
        final dynamic value = errors[key];
        if (value is List && value.isNotEmpty) return value.first;
        return value;
      }
    }
    return null;
  }
}
