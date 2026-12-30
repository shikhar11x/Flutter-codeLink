import 'package:socket_io_client/socket_io_client.dart' as IO;
import '../constants/app_constants.dart';

class SocketService {
  SocketService._();

  static IO.Socket? _socket;

  static IO.Socket get socket {
    _socket ??= IO.io(
      AppConstants.socketUrl,
      IO.OptionBuilder()
          .setTransports(['websocket'])
          .disableAutoConnect()
          .build(),
    );
    return _socket!;
  }

  static bool get isConnected => _socket?.connected ?? false;

  static void connect() {
    if (!socket.connected) socket.connect();
  }

  static void disconnect() {
    socket.disconnect();
  }

  // ── Emit ──
  static void joinPad(
    String slug,
    String userName,
    String color, {
    String? token,
  }) {
    socket.emit('join_pad', {
      'slug': slug,
      'userName': userName,
      'color': color,
      if (token != null) 'token': token,
    });
  }

  /// Login ke baad server ko batao ki ab hum kaun hain.
  static void identify(String token) {
    socket.emit('identify', {'token': token});
  }

  static void sendCodeChange(String slug, String content) {
    socket.emit('code_change', {'slug': slug, 'content': content});
  }

  static void sendCursorMove(String slug, int line, int column) {
    socket.emit('cursor_move', {'slug': slug, 'line': line, 'column': column});
  }

  static void sendLanguageChange(String slug, String language) {
    socket.emit('language_change', {'slug': slug, 'language': language});
  }

  static void sendLock(String slug, int minutes) {
    socket.emit('pad_lock', {'slug': slug, 'minutes': minutes});
  }

  static void sendUnlock(String slug) {
    socket.emit('pad_unlock', {'slug': slug});
  }

  // ── Listen ──
  /// Pehli connection aur har reconnect pe chalta hai.
  static void onConnect(void Function() callback) {
    socket.on('connect', (_) => callback());
  }

  static void onCodeUpdate(Function(String) callback) {
    socket.on('code_update', (data) => callback(data['content']));
  }

  static void onUsersUpdate(Function(List) callback) {
    socket.on('users_update', (data) => callback(data));
  }

  static void onPadInit(Function(Map) callback) {
    socket.on('pad_init', (data) => callback(data));
  }

  static void onLanguageUpdate(Function(String) callback) {
    socket.on('language_update', (data) => callback(data['language']));
  }

  static void onCursorUpdate(Function(Map<String, dynamic>) callback) {
    socket.on('cursor_update', (data) {
      callback(Map<String, dynamic>.from(data as Map));
    });
  }

  static void onLockState(Function(Map<String, dynamic>) callback) {
    socket.on('pad_lock_state', (data) {
      callback(Map<String, dynamic>.from(data as Map));
    });
  }

  static void onLockError(Function(String code, String message) callback) {
    socket.on('lock_error', (data) {
      final m = Map<String, dynamic>.from(data as Map);
      callback(
        (m['code'] ?? '').toString(),
        (m['message'] ?? 'Something went wrong').toString(),
      );
    });
  }

  /// Lock ki wajah se hamara edit reject hua.
  static void onEditDenied(Function(Map<String, dynamic>) callback) {
    socket.on('edit_denied', (data) {
      callback(Map<String, dynamic>.from(data as Map));
    });
  }

  static void offAll() {
    socket.off('connect');
    socket.off('code_update');
    socket.off('users_update');
    socket.off('pad_init');
    socket.off('language_update');
    socket.off('cursor_update');
    socket.off('pad_lock_state');
    socket.off('lock_error');
    socket.off('edit_denied');
  }
}
