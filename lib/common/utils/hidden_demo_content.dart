bool isHiddenDemoContentName(String value) {
  final normalized = value.toLowerCase();
  return normalized.contains('mon cuoi') ||
      normalized.contains('món cuối') ||
      normalized.contains('demo tranh chap') ||
      normalized.contains('demo tranh chấp');
}

