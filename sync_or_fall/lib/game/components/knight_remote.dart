import 'dart:async';
import 'package:flame/components.dart';
import 'package:sync_or_fall/game/components/knight_local.dart';
import '../sync_or_fall_game.dart';
import '../game_constants.dart';

// Knight partner — posisinya diupdate dari socket, bukan dari input
class KnightRemote extends SpriteAnimationGroupComponent<KnightAnimState>
    with HasGameRef<SyncOrFallGame> {

  // ── Sprite sheet config (sama persis dengan Knight1, beda file) ──
  static const double frameW   = 80.0;
  static const double frameH   = 80.0;
  static const int idleFrames  = 15;  // Knight2_Idle.png → 1200 ÷ 80 = 15
  static const int runFrames   = 15;  // Knight2_Run.png  → 1200 ÷ 80 = 15
  static const int jumpFrames  = 4;   // Knight2_Jump.png → 360  ÷ 80 = 4
  static const int fallFrames  = 4;   // Knight2_Fall.png → 360  ÷ 80 = 4

  // Posisi target (dari server) — di-interpolasi smooth
  Vector2 _targetPosition;
  String  _targetAnim  = 'idle';
  bool    _facingRight = true;

  static const double lerpSpeed = 14.0;

  KnightRemote({required Vector2 position})
      : _targetPosition = position.clone(),
        super(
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

    final idleSheet = await gameRef.loadSpriteAnimation(
      'Knight2_Idle.png',
      SpriteAnimationData.sequenced(
        amount: idleFrames,
        stepTime: 0.10,
        textureSize: Vector2(frameW, frameH),
      ),
    );

    final runSheet = await gameRef.loadSpriteAnimation(
      'Knight2_Run.png',
      SpriteAnimationData.sequenced(
        amount: runFrames,
        stepTime: 0.06,
        textureSize: Vector2(frameW, frameH),
      ),
    );

    final jumpSheet = await gameRef.loadSpriteAnimation(
      'Knight2_Jump.png',
      SpriteAnimationData.sequenced(
        amount: jumpFrames,
        stepTime: 0.10,
        textureSize: Vector2(frameW, frameH),
        loop: false,
      ),
    );

    final fallSheet = await gameRef.loadSpriteAnimation(
      'Knight2_Fall.png',
      SpriteAnimationData.sequenced(
        amount: fallFrames,
        stepTime: 0.12,
        textureSize: Vector2(frameW, frameH),
      ),
    );

    animations = {
      KnightAnimState.idle : idleSheet,
      KnightAnimState.run  : runSheet,
      KnightAnimState.jump : jumpSheet,
      KnightAnimState.fall : fallSheet,
    };
    current = KnightAnimState.idle;
  }

  void applyRemoteUpdate({
    required double x,
    required double y,
    required String facing,
    required String animState,
  }) {
    _targetPosition = Vector2(x, y);
    _facingRight    = facing == 'right';
    _targetAnim     = animState;
  }

  @override
  void update(double dt) {
    super.update(dt);
    position.lerp(_targetPosition, lerpSpeed * dt);
    scale.x = _facingRight ? 1 : -1;
    current = _animFromString(_targetAnim);
  }

  KnightAnimState _animFromString(String s) {
    switch (s) {
      case 'run':  return KnightAnimState.run;
      case 'jump': return KnightAnimState.jump;
      case 'fall': return KnightAnimState.fall;
      default:     return KnightAnimState.idle;
    }
  }
}