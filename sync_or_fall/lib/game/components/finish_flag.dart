import 'dart:async';
import 'dart:math';
import 'package:flame/components.dart';
import 'package:flame/collisions.dart';
import 'package:flutter/material.dart' show Color, Paint;
import '../sync_or_fall_game.dart';
import 'knight_local.dart';

/// Finish flag dirender secara programatik (tanpa PNG eksternal).
/// Saat KnightLocal menyentuh flag → panggil gameRef.onLocalKnightFinished().
class FinishFlag extends PositionComponent
    with HasGameRef<SyncOrFallGame>, CollisionCallbacks {

  static const double _poleW = 6.0;
  static const double _poleH = 80.0;
  static const double _flagW = 36.0;
  static const double _flagH = 22.0;

  late RectangleComponent _pole;
  late RectangleComponent _flag;
  late RectangleComponent _flagAccent;

  double _waveTimer = 0;
  bool   _triggered = false; // cegah trigger lebih dari sekali

  FinishFlag({required Vector2 position})
      : super(
          size: Vector2(_poleW + _flagW + 6, _poleH),
          position: position,
          anchor: Anchor.bottomLeft,
        );

  @override
  Future<void> onLoad() async {
    await super.onLoad();

    // ── Tiang ──────────────────────────────────────────────
    _pole = RectangleComponent(
      size: Vector2(_poleW, _poleH),
      position: Vector2(2, 0),
      paint: Paint()..color = const Color(0xFFB0BEC5),
    );

    // ── Bendera (emas) ─────────────────────────────────────
    _flag = RectangleComponent(
      size: Vector2(_flagW, _flagH),
      position: Vector2(_poleW + 2, 2),
      paint: Paint()..color = const Color(0xFFD4AF37),
    );

    // ── Aksen bawah bendera (coklat gelap) ─────────────────
    _flagAccent = RectangleComponent(
      size: Vector2(_flagW, 4),
      position: Vector2(_poleW + 2, _flagH),
      paint: Paint()..color = const Color(0xFF8B6914),
    );

    addAll([_pole, _flag, _flagAccent]);

    // ── Hitbox deteksi sentuhan ─────────────────────────────
    add(RectangleHitbox(
      size: Vector2(_poleW + _flagW + 6, _poleH),
      position: Vector2.zero(),
    ));
  }

  @override
  void update(double dt) {
    super.update(dt);

    // Animasi bendera naik-turun (sin wave)
    _waveTimer += dt * 2.8;
    final wave = sin(_waveTimer) * 5;
    _flag.position.y       = 2 + wave;
    _flagAccent.position.y = _flagH + wave;
  }

  @override
  void onCollisionStart(
    Set<Vector2> intersectionPoints,
    PositionComponent other,
  ) {
    super.onCollisionStart(intersectionPoints, other);

    // Saat knight lokal menyentuh flag → level selesai
    if (!_triggered && other is KnightLocal) {
      _triggered = true;
      gameRef.onLocalKnightFinished();
    }
  }
}