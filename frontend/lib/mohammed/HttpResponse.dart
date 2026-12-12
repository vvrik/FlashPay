
class HttpResponse {
  final int statusCode;
  final String body;
  final Map<String, dynamic>? json;

  HttpResponse({
    required this.statusCode,
    required this.body,
    this.json,
  });

  bool get isSuccess =>
      statusCode >= 200 && statusCode < 300;

  bool get isError => !isSuccess;

  String get errorMessage {
    final j = json;
    if(j == null) return "Unexpected error ($statusCode)";
    final fields = j['fields'];
    if(fields is Map && fields.isNotEmpty) {
      return fields.values.join('\n');
    }
    return (j['message'] ?? 'Unexpected error ($statusCode)').toString();
  }
}