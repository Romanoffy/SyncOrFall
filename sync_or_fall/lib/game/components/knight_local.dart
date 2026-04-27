import 'dart:async';
import 'package:flame/components.dart';
import 'package:flame/collisions.dart';
import 'package:flutter/services.dart';
import '../sync_or_fall_game.dart';
import '../game_constants.dart';
import 'platform.dart';
import 'button_tile.dart';

enum KnightAnimState { idle, run, jump, fall }

class KnightLocal extends SpriteAnimationGroupComponent<KnightAnimState>
    with HasGameRef<SyncOrFallGame>, CollisionCallbacks, KeyboardHandler {
  // Sprite sheet config — sesuaikan dengan sprite sheet-mu
  // Asumsikan layout: idle=4 frame, run=8 frame, jump=3 frame, fall=2 frame
  // Lebar tiap frame = 64px, tinggi = 64px
  static const double frameW = 80.0;
  static const double frameH = 80.0;

// Jumlah frame per animasi:
  static const int idleFrames = 15; // Knight1_Idle.png  → 1200 ÷ 80 = 15
  static const int runFrames = 15; // Knight1_Run.png   → 1200 ÷ 80 = 15
  static const int jumpFrames = 4; // Knight1_Jump.png  → 360  ÷ 80 = 4
  static const int fallFrames = 4;

  // Physics state
  Vector2 velocity = Vector2.zero();
  bool _isOnGround = false;
  String? _currentButtonId;

  // Input state
  bool _moveLeft = false;
  bool _moveRight = false;
  bool _jumpPressed = false;

  // Arah hadap (untuk flip sprite)
  bool _facingRight = true;

  // Mobile input (dipanggil dari MobileControls widget)
  void setMoveLeft(bool v) => _moveLeft = v;
  void setMoveRight(bool v) => _moveRight = v;
  void triggerJump() => _jumpPressed = true;

  // Throttle sync ke server
  double _syncTimer = 0;

  KnightLocal({required Vector2 position})
      : super(
          size: Vector2(
            GameConstants.knightWidth,
            GameConstants.knightHeight,
          ),
          position: position,
          anchor: Anchor.bottomCenter,
        );

  @override
  Future<void> onLoad() async {
    await super.onLoad();

    // ── Load sprite sheet ──────────────────────────────────
    // Ganti path sesuai nama file asset sprite sheet-mu
    final idleSheet = await gameRef.loadSpriteAnimation(
      'Knight1_Idle.png',
      SpriteAnimationData.sequenced(
        amount: idleFrames,
        stepTime: 0.10,
        textureSize: Vector2(frameW, frameH),
      ),
    );

    final runSheet = await gameRef.loadSpriteAnimation(
      'Knight1_Run.png',
      SpriteAnimationData.sequenced(
        amount: runFrames,
        stepTime: 0.06,
        textureSize: Vector2(frameW, frameH),
      ),
    );

    final jumpSheet = await gameRef.loadSpriteAnimation(
      'Knight1_Jump.png',
      SpriteAnimationData.sequenced(
        amount: jumpFrames,
        stepTime: 0.10,
        textureSize: Vector2(frameW, frameH),
        loop: false,
      ),
    );

    final fallSheet = await gameRef.loadSpriteAnimation(
      'Knight1_Fall.png',
      SpriteAnimationData.sequenced(
        amount: fallFrames,
        stepTime: 0.12,
        textureSize: Vector2(frameW, frameH),
      ),
    );

    animations = {
      KnightAnimState.idle: idleSheet,
      KnightAnimState.run: runSheet,
      KnightAnimState.jump: jumpSheet,
      KnightAnimState.fall: fallSheet,
    };
    current = KnightAnimState.idle;

    // ── Hitbox ────────────────────────────────────────────
    add(RectangleHitbox(
      size: Vector2(
        GameConstants.knightWidth - 8,
        GameConstants.knightHeight - 4,
      ),
      position: Vector2(4, 2),
    ));
  }

  // ─── UPDATE LOOP ────────────────────────────────────────
  @override
  void update(double dt) {
    super.update(dt);

    _applyInput(dt);
    _applyGravity(dt);
    _applyMovement(dt);
    _updateAnimationState();
    _clampToWorld();
    _handleFallDeath();
    _sendSyncIfNeeded(dt);
  }

  void _applyInput(double dt) {
    final control = _isOnGround ? 1.0 : GameConstants.airControl;

    if (_moveLeft) {
      velocity.x -= GameConstants.moveSpeed * control * dt * 10;
      _facingRight = false;
      scale.x = -1; // flip sprite kiri
    }
    if (_moveRight) {
      velocity.x += GameConstants.moveSpeed * control * dt * 10;
      _facingRight = true;
      scale.x = 1;
    }

    // Friction saat tidak ada input horizontal
    if (!_moveLeft && !_moveRight) {
      velocity.x *= _isOnGround
          ? GameConstants.groundFriction
          : 0.92; // friction udara sedikit lebih sedikit
    }

    // Clamp kecepatan horizontal
    velocity.x = velocity.x.clamp(
      -GameConstants.moveSpeed,
      GameConstants.moveSpeed,
    );

    // Jump
    if (_jumpPressed && _isOnGround) {
      velocity.y = GameConstants.jumpForce;
      _isOnGround = false;
    }
    _jumpPressed = false; // reset setiap frame
  }

  void _applyGravity(double dt) {
    if (!_isOnGround) {
      velocity.y += GameConstants.gravity * dt;
      velocity.y = velocity.y.clamp(
        -2000,
        GameConstants.maxFallSpeed,
      );
    }
  }

  void _applyMovement(double dt) {
    position += velocity * dt;
  }

  void _updateAnimationState() {
    if (!_isOnGround) {
      current = velocity.y < 0 ? KnightAnimState.jump : KnightAnimState.fall;
    } else if (velocity.x.abs() > 20) {
      current = KnightAnimState.run;
    } else {
      current = KnightAnimState.idle;
    }
  }

  void _clampToWorld() {
    // Jangan keluar kiri/kanan world
    position.x = position.x.clamp(
      GameConstants.knightWidth / 2,
      GameConstants.worldWidth - GameConstants.knightWidth / 2,
    );
  }

  void _handleFallDeath() {
    // Jatuh ke bawah layar = respawn
    if (position.y > GameConstants.worldHeight + 100) {
      gameRef.onLocalKnightFell();
    }
  }

  void _sendSyncIfNeeded(double dt) {
    _syncTimer += dt * 1000; // ms
    if (_syncTimer >= GameConstants.syncIntervalMs) {
      _syncTimer = 0;
      gameRef.syncManager.sendMove(
        x: position.x,
        y: position.y,
        velocityX: velocity.x,
        velocityY: velocity.y,
        facing: _facingRight ? 'right' : 'left',
        animState: current?.name ?? 'idle',
      );
    }
  }

  // ─── KEYBOARD (web & desktop) ────────────────────────────
  @override
  bool onKeyEvent(KeyEvent event, Set<LogicalKeyboardKey> keysPressed) {
    _moveLeft = keysPressed.contains(LogicalKeyboardKey.arrowLeft) ||
        keysPressed.contains(LogicalKeyboardKey.keyA);
    _moveRight = keysPressed.contains(LogicalKeyboardKey.arrowRight) ||
        keysPressed.contains(LogicalKeyboardKey.keyD);

    final jumpKeys = {
      LogicalKeyboardKey.arrowUp,
      LogicalKeyboardKey.keyW,
      LogicalKeyboardKey.space,
    };
    if (event is KeyDownEvent && jumpKeys.contains(event.logicalKey)) {
      _jumpPressed = true;
    }

    return true;
  }

  // ─── COLLISION ──────────────────────────────────────────
  @override
  void onCollisionStart(
    Set<Vector2> intersectionPoints,
    PositionComponent other,
  ) {
    super.onCollisionStart(intersectionPoints, other);

    if (other is GamePlatform && other.isVisible) {
      _resolveCollisionWithPlatform(other);
    }

    if (other is ButtonTile) {
      // _isOnButton = true;
      _currentButtonId = other.buttonId;
      gameRef.syncManager.sendButtonPress(other.buttonId);
      other.activate();
    }
  }

  @override
  void onCollisionEnd(PositionComponent other) {
    super.onCollisionEnd(other);

    if (other is ButtonTile && _currentButtonId == other.buttonId) {
      // _isOnButton = false;
      _currentButtonId = null;
      gameRef.syncManager.sendButtonRelease(other.buttonId);
      other.deactivate();
    }

    if (other is GamePlatform) {
      // Cek apakah masih ada kontak dengan tanah lain
      // (disederhanakan: reset grounded di awal frame berikutnya)
      _isOnGround = false;
    }
  }

  void _resolveCollisionWithPlatform(GamePlatform platform) {
    // Hanya mendarat dari atas
    final myBottom = position.y;
    final platTop = platform.position.y;
    final tolerance = 16.0;

    if ((myBottom - platTop).abs() < tolerance && velocity.y >= 0) {
      position.y = platTop;
      velocity.y = 0;
      _isOnGround = true;
    }
  }

  // Dipanggil dari luar (respawn)
  void respawn(Vector2 spawnPoint) {
    position = spawnPoint.clone();
    velocity = Vector2.zero();
    _isOnGround = false;
  }
}
