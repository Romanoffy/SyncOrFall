import 'dart:async';
import 'package:flame/components.dart';
import 'package:flame/collisions.dart';
import 'package:flutter/material.dart';
import '../sync_or_fall_game.dart';

/// Platform yang dirender secara programatik — tanpa file PNG eksternal.
/// Tipe:
///   isSolid=true          → ground biasa (ungu gelap + border pink neon)
///   isSyncPlatform=true   → butuh 2 pemain (biru, berkedip saat tidak aktif)
///   keduanya false        → platform tunggal (oranye)
class GamePlatform extends PositionComponent
    with HasGameRef<SyncOrFallGame>, CollisionCallbacks {

  final String platformId;
  bool isVisible;

  // Jenis platform
  final bool isSyncPlatform;   // butuh KEDUA pemain
  final bool isSolid;          // tidak bisa dimatikan (ground biasa)

  // Komponen visual
  late RectangleComponent _body;
  late RectangleComponent _topStrip;
  RectangleHitbox? _hitbox;

  // Untuk animasi berkedip (sync platform)
  double _blinkTimer = 0;
  bool   _blinkOn    = true;

  GamePlatform({
    required this.platformId,
    required Vector2 position,
    required Vector2 size,
    this.isVisible = true,
    this.isSyncPlatform = false,
    this.isSolid = false,
  }) : super(position: position, size: size);

  // ── Warna berdasarkan tipe ──────────────────────────────
  Color get _bodyColor {
    if (isSolid)        return const Color(0xFF5C2D8A); // ungu gelap
    if (isSyncPlatform) return const Color(0xFF0066BB); // biru
    return const Color(0xFFBB4400);                     // oranye
  }

  Color get _topColor {
    if (isSolid)        return const Color(0xFFFF4FE8); // pink neon
    if (isSyncPlatform) return const Color(0xFF00CFFF); // cyan neon
    return const Color(0xFFFF8C42);                     // oranye terang
  }

  @override
  Future<void> onLoad() async {
    await super.onLoad();

    // Body utama platform
    _body = RectangleComponent(
      size: size,
      paint: Paint()..color = _bodyColor,
    );

    // Strip atas yang lebih terang
    _topStrip = RectangleComponent(
      size: Vector2(size.x, 4),
      paint: Paint()..color = _topColor,
    );

    addAll([_body, _topStrip]);

    // Hitbox & opacity
    if (isVisible) {
      _addHitbox();
    } else {
      _body.opacity    = 0;
      _topStrip.opacity = 0;
    }
  }

  void _addHitbox() {
    _hitbox = RectangleHitbox(
      size: size,
      isSolid: true,
    );
    add(_hitbox!);
  }

  @override
  void update(double dt) {
    super.update(dt);

    // Sync platform: berkedip saat tidak aktif agar terlihat ada
    if (isSyncPlatform && !isVisible) {
      _blinkTimer += dt;
      if (_blinkTimer >= 0.6) {
        _blinkTimer = 0;
        _blinkOn = !_blinkOn;
        final alpha = _blinkOn ? 0.25 : 0.0;
        _body.opacity    = alpha;
        _topStrip.opacity = alpha;
      }
    }
  }

  /// Dipanggil dari SyncManager saat state dari server berubah
  void setVisible(bool visible) {
    if (isVisible == visible) return;
    isVisible = visible;

    if (visible) {
      _body.opacity    = 1.0;
      _topStrip.opacity = 1.0;
      if (_hitbox == null || !contains(_hitbox!)) {
        _addHitbox();
      }
    } else {
      _body.opacity    = 0.0;
      _topStrip.opacity = 0.0;
      _hitbox?.removeFromParent();
      _hitbox = null;
    }
  }
}