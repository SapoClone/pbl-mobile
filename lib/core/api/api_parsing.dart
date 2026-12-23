import 'dart:convert';

List<Map<String, dynamic>> apiItems(Map<String, dynamic> response) {
  final value =
      response['data'] ??
      response['items'] ??
      response['rows'] ??
      response['series'] ??
      response['points'];
  if (value is Map) return apiItems(Map<String, dynamic>.from(value));
  if (value is! List) return const [];
  return value
      .whereType<Map>()
      .map((item) => Map<String, dynamic>.from(item))
      .toList(growable: false);
}

Map<String, dynamic> apiMap(Object? value) =>
    value is Map ? Map<String, dynamic>.from(value) : const {};

String apiString(
  Map<String, dynamic> value,
  List<String> keys, [
  String fallback = '',
]) {
  for (final key in keys) {
    final candidate = value[key];
    if (candidate != null && candidate.toString().isNotEmpty) {
      return normalizeApiText(candidate.toString());
    }
  }
  return normalizeApiText(fallback);
}

String normalizeApiText(String input) {
  var value = input.trim();
  for (var attempt = 0; attempt < 2 && _looksLikeMojibake(value); attempt++) {
    try {
      final decoded = utf8.decode(latin1.encode(value));
      if (decoded == value) break;
      value = decoded;
    } on FormatException {
      break;
    } on ArgumentError {
      break;
    }
  }

  final normalized = switch (value.toLowerCase()) {
    'chi nhánh chính' => 'Main branch',
    'hải châu' => 'Downtown',
    'thanh khê' => 'Westside',
    'sơn trà' => 'Riverside',
    _ => value,
  };
  return normalized
      .replaceFirst(RegExp('áo thun', caseSensitive: false), 'T-Shirt')
      .replaceFirst(RegExp('quần jean', caseSensitive: false), 'Jeans')
      .replaceFirst(RegExp('váy nữ', caseSensitive: false), "Women's Dress")
      .replaceFirst(RegExp('áo hoodie', caseSensitive: false), 'Hoodie')
      .replaceFirst(RegExp('áo polo', caseSensitive: false), 'Polo Shirt')
      .replaceFirst(RegExp('phụ kiện', caseSensitive: false), 'Accessories');
}

bool _looksLikeMojibake(String value) =>
    value.contains('Ã') ||
    value.contains('Â') ||
    value.contains('Ä') ||
    value.contains('Æ') ||
    value.contains('áº') ||
    value.contains('á»') ||
    value.codeUnits.any((unit) => unit >= 0x80 && unit <= 0x9F);

num apiNumber(
  Map<String, dynamic> value,
  List<String> keys, [
  num fallback = 0,
]) {
  for (final key in keys) {
    final candidate = value[key];
    if (candidate is num) return candidate;
    final parsed = num.tryParse(candidate?.toString() ?? '');
    if (parsed != null) return parsed;
  }
  return fallback;
}

String apiError(Object error) {
  final text = error.toString();
  return text.startsWith('DioException')
      ? 'Unable to load data from the server. Please try again.'
      : text;
}
