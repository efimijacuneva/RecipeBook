/// Reads [key] from [json] as trimmed text.
///
/// Returns null when the value is missing, null or blank, because TheMealDB
/// uses all three to mean "no value".
String? readText(Map<String, dynamic> json, String key) {
  final text = json[key]?.toString().trim() ?? '';
  return text.isEmpty ? null : text;
}
