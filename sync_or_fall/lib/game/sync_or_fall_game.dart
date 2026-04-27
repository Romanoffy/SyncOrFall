import 'dart:async';
import 'package:flame/experimental.dart';
import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flame/camera.dart';
import 'package:flutter/material.dart';
import 'components/knight_local.dart';
import 'components/knight_remote.dart';
import 'worlds/level_one.dart';
import 'managers/sync_manager.dart';
import 'game_constants.dart';

class SyncOrFallGame extends FlameGame
    with HasKeyboardHandlerComponents, HasCollisionDetection {

  // Data dari lobby
  final String roomCode;
  final String mySocketId;
  final bool isHost;            // host = P1 (knight kiri)

  // Komponen utama
  late KnightLocal  localKnight;
  late KnightRemote remoteKnight;
  late LevelOne     level;

  // Callback ke Flutter widget
  final VoidCallback onLevelComplete;
  final VoidCallback onPartnerDisconnected;
  final VoidCallback onLocalFell;

  // SyncManager — jembatan socket ↔ game
  late SyncManager syncManager;

  // Spawn point knight lokal
  late Vector2 _spawnPoint;

  // Flag: sudah finish atau belum
  bool _levelFinished = false;

  SyncOrFallGame({
    required this.roomCode,
    required this.mySocketId,
    required this.isHost,
    required this.onLevelComplete,
    required this.onPartnerDisconnected,
    required this.onLocalFell,
  });

  @override
  Color backgroundColor() => const Color(0xFF0D0118);

  @override
  Future<void> onLoad() async {
    await super.onLoad();

    // Setup SyncManager (harus sebelum level di-load agar platform bisa register)
    syncManager = SyncManager(roomCode: roomCode);
    syncManager.attachGame(this); // hubungkan ke game agar bisa panggil triggerLevelComplete()

    // Spawn point berbeda untuk host (P1) dan guest (P2)
    _spawnPoint         = isHost ? spawnP1 : spawnP2;
    final partnerSpawn  = isHost ? spawnP2 : spawnP1;

    // ── World ─────────────────────────────────────────────
    level = LevelOne();

    localKnight  = KnightLocal(position: _spawnPoint.clone());
    remoteKnight = KnightRemote(position: partnerSpawn.clone());

    // Daftarkan remoteKnight ke syncManager
    syncManager.remoteKnight = remoteKnight;

    // Tambahkan knights ke level world
    level.add(localKnight);
    level.add(remoteKnight);

    // ── Camera ────────────────────────────────────────────
    camera = CameraComponent.withFixedResolution(
      world: level,
      width:  GameConstants.worldWidth,
      height: GameConstants.worldHeight,
    );
    camera.follow(
      localKnight,
      maxSpeed: 500,
      snap: false,
    );
    camera.setBounds(
      Rectangle.fromLTWH(
        0, 0,
        GameConstants.worldWidth,
        GameConstants.worldHeight,
      ),
    );

    addAll([camera, level]);

    // Mulai listen socket events
    syncManager.startListening();
  }

  // ─── EVENTS dari komponen ─────────────────────────────────

  void onLocalKnightFell() {
    localKnight.respawn(_spawnPoint.clone());
    onLocalFell();
  }

  void onLocalKnightFinished() {
    if (_levelFinished) return;
    syncManager.sendFinished();
    // Level complete callback dipanggil ketika server konfirmasi (via level_complete event)
    // atau bisa langsung jika single player testing:
    // onLevelComplete();
  }

  // Dipanggil dari SyncManager saat server emit 'level_complete'
  void triggerLevelComplete() {
    if (_levelFinished) return;
    _levelFinished = true;
    onLevelComplete();
  }

  @override
  void onRemove() {
    syncManager.dispose();
    super.onRemove();
  }
}