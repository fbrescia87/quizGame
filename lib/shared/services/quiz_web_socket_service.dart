import 'dart:async';
import 'dart:convert';

import 'package:web_socket_channel/web_socket_channel.dart';

import '../../features/game/data/quiz_event.dart';

abstract class QuizSocketClient {
  Stream<QuizEvent> get events;

  Future<void> connect(Uri uri);

  void send(Map<String, dynamic> payload);

  Future<void> close();
}

class QuizWebSocketService implements QuizSocketClient {
  WebSocketChannel? _channel;
  StreamSubscription<dynamic>? _subscription;
  final _events = StreamController<QuizEvent>.broadcast();

  @override
  Stream<QuizEvent> get events => _events.stream;

  @override
  Future<void> connect(Uri uri) async {
    await close();

    final channel = WebSocketChannel.connect(uri);
    _channel = channel;
    await channel.ready;

    _subscription = channel.stream.listen(
      (data) {
        try {
          _events.add(QuizEvent.fromRaw(data));
        } on FormatException catch (error) {
          _events.add(
            QuizEvent.local('LOCAL_PARSE_ERROR', reason: error.message),
          );
        }
      },
      onError: (Object error) {
        _events.add(
          QuizEvent.local('LOCAL_CONNECTION_ERROR', reason: error.toString()),
        );
      },
      onDone: () {
        _events.add(QuizEvent.local('LOCAL_CONNECTION_CLOSED'));
      },
    );
  }

  @override
  void send(Map<String, dynamic> payload) {
    final channel = _channel;
    if (channel == null) {
      throw StateError('WebSocket non connesso');
    }
    channel.sink.add(jsonEncode(payload));
  }

  @override
  Future<void> close() async {
    await _subscription?.cancel();
    _subscription = null;
    final channel = _channel;
    _channel = null;
    await channel?.sink.close();
  }
}
