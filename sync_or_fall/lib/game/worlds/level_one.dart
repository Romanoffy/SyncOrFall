import 'dart:async';
import 'package:flame/components.dart';
import 'package:flutter/material.dart';
import '../sync_or_fall_game.dart';
import '../components/platform.dart';
import '../components/button_tile.dart';
import '../components/finish_flag.dart';
import '../game_constants.dart';

// Titik spawn
final Vector2 spawnP1 = Vector2(100, 580);
final Vector2 spawnP2 = Vector2(160, 580);

// Data bangunan kota untuk background
class _Building {
  final double x, w, h;
  final int color;
  const _Building(this.x, this.w, this.h, this.color);
}

class LevelOne extends World with HasGameRef<SyncOrFallGame> {

  late Map<String, GamePlatform> platforms;

  @override
  Future<void> onLoad() async {
    await super.onLoad();
    platforms = {};
    _buildBackground();
    _buildLevel();
  }

  // ── BACKGROUND ──────────────────────────────────────────
  void _buildBackground() {
    // Gradient langit malam
    add(RectangleComponent(
      size: Vector2(GameConstants.worldWidth, GameConstants.worldHeight),
      position: Vector2.zero(),
      paint: Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF0D0118),
            Color(0xFF1A0A2E),
            Color(0xFF2D0D4E),
          ],
        ).createShader(Rect.fromLTWH(
          0, 0, GameConstants.worldWidth, GameConstants.worldHeight)),
    ));

    _addStars();
    _addCitySilhouettes();

    // Efek void / lava di bawah layar
    add(RectangleComponent(
      size: Vector2(GameConstants.worldWidth, 60),
      position: Vector2(0, GameConstants.worldHeight - 10),
      paint: Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0x00FF1744), Color(0xFFFF1744)],
        ).createShader(Rect.fromLTWH(0, 0, GameConstants.worldWidth, 60)),
    ));
  }

  void _addStars() {
    const starData = [
      // [x, y, size*10]
      [50.0, 30.0, 15.0], [150.0, 80.0, 20.0], [280.0, 20.0, 15.0],
      [400.0, 60.0, 20.0], [520.0, 40.0, 15.0], [650.0, 90.0, 25.0],
      [770.0, 15.0, 15.0], [850.0, 70.0, 20.0], [980.0, 35.0, 15.0],
      [1100.0, 55.0, 20.0], [1230.0, 25.0, 15.0], [1350.0, 85.0, 25.0],
      [1480.0, 45.0, 15.0], [1600.0, 20.0, 20.0], [1750.0, 65.0, 15.0],
      [1880.0, 30.0, 20.0], [2000.0, 75.0, 15.0], [2130.0, 40.0, 25.0],
      [2280.0, 55.0, 15.0], [2380.0, 20.0, 20.0],
      [120.0, 140.0, 15.0], [340.0, 120.0, 20.0], [560.0, 150.0, 15.0],
      [780.0, 130.0, 20.0], [1000.0, 110.0, 15.0], [1220.0, 145.0, 25.0],
      [1440.0, 120.0, 15.0], [1660.0, 135.0, 20.0], [1880.0, 145.0, 15.0],
      [2100.0, 125.0, 20.0],
    ];

    for (final s in starData) {
      add(RectangleComponent(
        size: Vector2(s[2] / 10, s[2] / 10),
        position: Vector2(s[0], s[1]),
        paint: Paint()..color = Colors.white.withOpacity(0.75),
      ));
    }
  }

  void _addCitySilhouettes() {
    const buildings = [
      _Building(0,    60,  180, 0xFF1E0A3C),
      _Building(50,   80,  220, 0xFF2A0F4A),
      _Building(120,  50,  160, 0xFF1A082E),
      _Building(200,  70,  250, 0xFF1E0A3C),
      _Building(260,  90,  190, 0xFF250C40),
      _Building(340,  60,  280, 0xFF1A082E),
      _Building(380,  55,  210, 0xFF2A0F4A),
      _Building(450,  100, 300, 0xFF1E0A3C), // gedung tinggi
      _Building(540,  60,  170, 0xFF250C40),
      _Building(610,  75,  230, 0xFF1A082E),
      _Building(700,  85,  260, 0xFF2A0F4A),
      _Building(780,  50,  180, 0xFF1E0A3C),
      _Building(860,  90,  320, 0xFF1A082E), // tertinggi
      _Building(940,  60,  200, 0xFF250C40),
      _Building(1020, 70,  240, 0xFF2A0F4A),
      _Building(1100, 55,  175, 0xFF1E0A3C),
      _Building(1170, 80,  220, 0xFF1A082E),
      _Building(1260, 65,  265, 0xFF250C40),
      _Building(1340, 90,  195, 0xFF2A0F4A),
      _Building(1440, 75,  250, 0xFF1E0A3C),
      _Building(1530, 60,  185, 0xFF1A082E),
      _Building(1600, 85,  230, 0xFF250C40),
      _Building(1700, 70,  270, 0xFF2A0F4A),
      _Building(1780, 50,  165, 0xFF1E0A3C),
      _Building(1860, 80,  240, 0xFF1A082E),
      _Building(1960, 95,  290, 0xFF250C40),
      _Building(2050, 60,  175, 0xFF2A0F4A),
      _Building(2130, 75,  220, 0xFF1E0A3C),
      _Building(2220, 85,  255, 0xFF1A082E),
      _Building(2310, 90,  195, 0xFF250C40),
    ];

    final groundY = GameConstants.worldHeight - 10;

    for (final b in buildings) {
      final topY = groundY - b.h;

      // Body bangunan
      add(RectangleComponent(
        size: Vector2(b.w, b.h),
        position: Vector2(b.x, topY),
        paint: Paint()..color = Color(b.color),
      ));

      // Lampu jendela
      _addWindowLights(b.x, topY, b.w, b.h);
    }
  }

  void _addWindowLights(double bx, double topY, double bw, double bh) {
    const windowSize = 3.0;
    const rowStep    = 20.0;
    const colCount   = 4;
    final colSpacing = (bw - windowSize) / (colCount - 1);

    int row = 0;
    for (double wy = 10.0; wy < bh - 15; wy += rowStep) {
      for (int col = 0; col < colCount; col++) {
        if ((row + col) % 3 != 0) {
          final isWarm = (row + col) % 5 != 0;
          add(RectangleComponent(
            size: Vector2(windowSize, windowSize),
            position: Vector2(bx + col * colSpacing, topY + wy),
            paint: Paint()
              ..color = isWarm
                  ? const Color(0xFFFF8C42).withOpacity(0.7)
                  : const Color(0xFF69D5FF).withOpacity(0.6),
          ));
        }
      }
      row++;
    }
  }

  // ── LEVEL LAYOUT ─────────────────────────────────────────
  void _buildLevel() {
    // GROUND — lantai solid
    _addGround(x: 0,    y: 610, w: 320);   // lantai kiri (spawn)
    _addGround(x: 460,  y: 610, w: 260);   // lantai tengah-kiri
    _addGround(x: 880,  y: 610, w: 300);   // lantai tengah-kanan
    _addGround(x: 1320, y: 610, w: 680);   // lantai akhir (finish)

    // GAP 1 (320–460): 1 pemain pijak button_1 → platform_1 muncul
    _addButton(id: 'button_1', x: 240, y: 594, color: const Color(0xFF4A9EFF));
    _addPlatform(id: 'platform_1', x: 330, y: 558, w: 120, sync: false);

    // GAP 2 (720–880): kedua pemain harus pijak BERSAMAAN → platform_sync
    _addButton(id: 'button_2', x: 500, y: 594, color: const Color(0xFFFF6B35));
    _addButton(id: 'button_3', x: 830, y: 594, color: const Color(0xFFFF6B35));
    _addPlatform(id: 'platform_sync', x: 730, y: 548, w: 140, sync: true);

    // STEP PLATFORMS (menuju finish)
    _addGround(x: 1000, y: 520, w: 130);   // step 1
    _addGround(x: 1170, y: 440, w: 130);   // step 2
    _addButton(id: 'button_4', x: 1040, y: 504, color: const Color(0xFF4CAF50));
    _addPlatform(id: 'platform_2', x: 1100, y: 400, w: 60, sync: false);

    // FINISH FLAG
    add(FinishFlag(position: Vector2(1950, 610)));
  }

  // ─── HELPERS ─────────────────────────────────────────────
  void _addGround({required double x, required double y, required double w}) {
    add(GamePlatform(
      platformId: 'ground_${x.toInt()}',
      position: Vector2(x, y),
      size: Vector2(w, GameConstants.platformHeight),
      isVisible: true,
      isSolid: true,
    ));
  }

  void _addPlatform({
    required String id,
    required double x,
    required double y,
    required double w,
    required bool sync,
  }) {
    final p = GamePlatform(
      platformId: id,
      position: Vector2(x, y),
      size: Vector2(w, GameConstants.platformHeight),
      isVisible: false,
      isSyncPlatform: sync,
    );
    add(p);
    platforms[id] = p;
    gameRef.syncManager.platforms[id] = p;
  }

  void _addButton({
    required String id,
    required double x,
    required double y,
    required Color color,
  }) {
    add(ButtonTile(
      buttonId: id,
      position: Vector2(x, y),
      color: color,
    ));
  }
}