import "dart:collection";
import "dart:convert";
import "package:http/http.dart" as http;
import "package:signup_task/nourhan/models/User.dart";
import "Mapper.dart";
import "HttpResponse.dart";
import 'package:flutter/foundation.dart' show kIsWeb;

const String HOST = kIsWeb ? "http://192.168.1.100:8080/" : "http://192.168.1.100:8080/";

class Requester {
  late Uri _uri;
  late Duration _time;
  late String _method;
  final HashMap<String, String> _map = HashMap();
  final Map<String, dynamic> _body = {};

  Requester() : _time = Duration(seconds: 15), _method = "GET";

  Requester timeOut(Duration cooldown) {
    _time = cooldown;
    return this;
  }

  Requester header(String key, String value) {
    _map[key] = value;
    return this;
  }

  Requester headers(Map<String, String> mapper) {
    _map.addAll(mapper);
    return this;
  }

  Requester apiOf(String api) {
    _uri = Uri.parse((HOST + api));
    return this;
  }

  Requester mappingOf(Mapper type) {
    _method = type.name;
    return this;
  }

  Requester body(Map<String, dynamic> data) {
    _body.addAll(data);
    return this;
  }

  Requester json(Map<String, dynamic> data) {
    _map["Content-Type"] = "application/json";
    _body.addAll(data);
    return this;
  }

  Future<HttpResponse> send() async {
    final c = http.Client();
    try {
      final request = http.Request(_method, _uri);
      request.headers.addAll(_map);
      final token = Session.token;
      if(token != null && !_map.containsKey("Authorization")) {
        request.headers["Authorization"] = "Bearer $token";
      }
      if(_body.isNotEmpty) {
        request.body = jsonEncode(_body);
      }
      final stream = await c.send(request).timeout(_time);
      final response = await http.Response.fromStream(stream);
      Map<String, dynamic>? json;
      try {
        final obj = jsonDecode(response.body);
        if(obj is Map<String, dynamic>) {
          json = obj;
        }
      } catch (_) {}
      return HttpResponse(statusCode: response.statusCode, body: response.body, json: json);
    } finally {
      c.close();
    }
  }

}