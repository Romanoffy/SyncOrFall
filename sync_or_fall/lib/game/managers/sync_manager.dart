import '../../services/socket_service.dart';
import '../components/knight_remote.dart';
import '../components/platform.dart';
import '../sync_or_fall_game.dart';

/// Jembatan antara socket events dan komponen game Flame.
class SyncManager {
  final SocketService _socket = SocketService();
  final String roomCode;

  // Referensi ke komponen (diisi setelah game load)
  KnightRemote? remoteKnight;
  Map<String, GamePlatform> platforms = {};

  // Referensi ke game (untuk memanggil callback)
  SyncOrFallGame? _gameRef;
  void attachGame(SyncOrFallGame game) => _gameRef = game;

  SyncManager({required this.roomCode});

  // ── KIRIM ke server ──────────────────────────────────────
  void sendMove({
    required double x,
    required double y,
    required double velocityX,
    required double velocityY,
    required String facing,
    required String animState,
  }) {
    _socket.sendPlayerMove(
      roomCode: roomCode,
      x: x,
      y: y,
      facing: facing,
      animState: animState,
    );
  }

  void sendButtonPress(String buttonId) {
    _socket.sendButtonPress(roomCode, buttonId);
  }

  void sendButtonRelease(String buttonId) {
    _socket.sendButtonRelease(roomCode, buttonId);
  }

  void sendFinished() {
    _socket.sendPlayerFinished(roomCode);
  }

  // ── TERIMA dari server ───────────────────────────────────
  void startListening() {
    // Partner bergerak
    _socket.onPartnerMoved((data) {
      remoteKnight?.applyRemoteUpdate(
        x:         (data['x']  as num).toDouble(),
        y:         (data['y']  as num).toDouble(),
        facing:    data['facing']    ?? 'right',
        animState: data['animState'] ?? 'idle',
      );
    });

    // State platform/button berubah
    _socket.onStateUpdate((data) {
      final platformsData =
          data['platforms'] as Map<String, dynamic>? ?? {};
      platformsData.forEach((id, info) {
        final visible = (info as Map)['visible'] as bool? ?? false;
        platforms[id]?.setVisible(visible);
      });
    });

    // Level selesai (kedua pemain sudah sampai finish)
    _socket.onLevelComplete(() {
      _gameRef?.triggerLevelComplete();
    });
  }

  void dispose() {
    _socket.socket.off('partner_moved');
    _socket.socket.off('state_update');
    _socket.socket.off('level_complete');
    _socket.socket.off('partner_disconnected');
    _socket.socket.off('ready_update');
    _socket.socket.off('waiting_ready');
    _socket.socket.off('game_start');
  }
}