import 'dart:async';
import 'package:flame/components.dart';
import 'package:flame/collisions.dart';
import 'package:flutter/material.dart' show Color, Paint;
import 'package:sync_or_fall/game/game_constants.dart';
import '../sync_or_fall_game.dart';

/// Button yang dirender secara programatik — tanpa file PNG eksternal.
/// State OFF: merah dengan border gelap
/// State ON : hijau neon (sedang diinjak)
class ButtonTile extends PositionComponent
    with HasGameRef<SyncOrFallGame>, CollisionCallbacks {

  final String buttonId;
  final Color offColor;
  bool _activated = false;

  // Visual sub-components
  late RectangleComponent _base;
  late RectangleComponent _indicator;

  ButtonTile({
    required this.buttonId,
    required Vector2 position,
    Color color = const Color(0xFFFF1744), // default merah
  })  : offColor = color,
        super(
          position: position,
          size: Vector2(
            GameConstants.buttonWidth,
            GameConstants.buttonHeight,
          ),
        );

  @override
  Future<void> onLoad() async {
    await super.onLoad();

    // Base hitam
    _base = RectangleComponent(
      size: size,
      paint: Paint()..color = const Color(0xFF1A0A2E),
    );

    // Indikator berwarna di atasnya (sedikit lebih kecil agar ada border)
    _indicator = RectangleComponent(
      size: Vector2(size.x - 4, size.y - 4),
      position: Vector2(2, 2),
      paint: Paint()..color = offColor,
    );

    addAll([_base, _indicator]);
    add(RectangleHitbox());
  }

  void activate() {
    if (_activated) return;
    _activated = true;
    _indicator.paint = Paint()..color = const Color(0xFF69F0AE); // hijau neon
  }

  void deactivate() {
    if (!_activated) return;
    _activated = false;
    _indicator.paint = Paint()..color = offColor;
  }

  bool get isActivated => _activated;
}