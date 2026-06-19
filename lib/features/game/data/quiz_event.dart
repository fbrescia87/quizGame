import 'dart:convert';

class QuizEvent {
  const QuizEvent({required this.type, required this.payload});

  final String type;
  final Map<String, dynamic> payload;

  factory QuizEvent.fromRaw(dynamic raw) {
    final decoded = raw is String ? jsonDecode(raw) : raw;
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Evento WebSocket non valido');
    }

    final type = decoded['type'];
    if (type is! String || type.isEmpty) {
      throw const FormatException('Evento WebSocket senza type');
    }

    return QuizEvent(type: type, payload: decoded);
  }

  factory QuizEvent.local(String type, {String? reason}) {
    final payload = <String, dynamic>{'type': type};
    if (reason != null) {
      payload['reason'] = reason;
    }
    return QuizEvent(type: type, payload: payload);
  }

  String? stringValue(String key) {
    final value = payload[key];
    return value?.toString();
  }

  int? intValue(String key) {
    final value = payload[key];
    if (value is int) {
      return value;
    }
    if (value is num) {
      return value.toInt();
    }
    return int.tryParse(value?.toString() ?? '');
  }

  bool? boolValue(String key) {
    final value = payload[key];
    if (value is bool) {
      return value;
    }
    if (value is String) {
      return value.toLowerCase() == 'true';
    }
    return null;
  }
}
