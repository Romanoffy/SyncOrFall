import 'package:socket_io_client/socket_io_client.dart' as IO;

class SocketService {
  static final SocketService _instance = SocketService._internal();
  factory SocketService() => _instance;
  SocketService._internal();

  late IO.Socket socket;

  // Ganti dengan IP server kamu saat development
  // Untuk production: URL server deploy-mu
  static const String _serverUrl = 'http://localhost:3000';

  void connect() {
    socket = IO.io(_serverUrl, IO.OptionBuilder()
        .setTransports(['websocket'])
        .disableAutoConnect()
        .build());

    socket.connect();

    socket.onConnect((_) {
      print('✅ Terhubung ke server: ${socket.id}');
    });

    socket.onDisconnect((_) {
      print('❌ Terputus dari server');
    });
  }

  // === ROOM ===
  void createRoom(Function(Map) callback) {
    socket.emitWithAck('create_room', {}, ack: (data) {
      callback(data as Map);
    });
  }

  void joinRoom(String roomCode, Function(Map) callback) {
    socket.emitWithAck('join_room', {'roomCode': roomCode}, ack: (data) {
      callback(data as Map);
    });
  }

  // === READY SYSTEM ===
  void sendReady(String roomCode, Function(Map)? callback) {
    socket.emitWithAck('player_ready', {'roomCode': roomCode}, ack: (data) {
      callback?.call(data as Map);
    });
  }

  void sendStartGame(String roomCode, Function(Map)? callback) {
    socket.emitWithAck('start_game', {'roomCode': roomCode}, ack: (data) {
      callback?.call(data as Map);
    });
  }

  void onWaitingReady(Function(Map) callback) {
    socket.on('waiting_ready', (data) => callback(data as Map));
  }

  void onReadyUpdate(Function(Map) callback) {
    socket.on('ready_update', (data) => callback(data as Map));
  }

  // === GAME ===
  void sendPlayerMove({
    required String roomCode,
    required double x,
    required double y,
    required String facing,
    required String animState,
  }) {
    socket.emit('player_move', {
      'roomCode': roomCode,
      'x': x,
      'y': y,
      'facing': facing,
      'animState': animState,
    });
  }

  void sendButtonPress(String roomCode, String buttonId) {
    socket.emit('button_press', {'roomCode': roomCode, 'buttonId': buttonId});
  }

  void sendButtonRelease(String roomCode, String buttonId) {
    socket.emit('button_release', {'roomCode': roomCode, 'buttonId': buttonId});
  }

  void sendPlayerFinished(String roomCode) {
    socket.emit('player_finished', {'roomCode': roomCode});
  }

  // === LISTENERS ===
  void onGameStart(Function(Map) callback) {
    socket.on('game_start', (data) => callback(data as Map));
  }

  void onPartnerMoved(Function(Map) callback) {
    socket.on('partner_moved', (data) => callback(data as Map));
  }

  void onStateUpdate(Function(Map) callback) {
    socket.on('state_update', (data) => callback(data as Map));
  }

  void onLevelComplete(Function callback) {
    socket.on('level_complete', (_) => callback());
  }

  void onPartnerDisconnected(Function callback) {
    socket.on('partner_disconnected', (_) => callback());
  }

  void dispose() {
    socket.dispose();
  }
}