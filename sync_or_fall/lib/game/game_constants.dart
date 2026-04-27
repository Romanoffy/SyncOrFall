class GameConstants {
  // Physics
  static const double gravity         = 1800.0;  // pixel/s²
  static const double maxFallSpeed    = 900.0;
  static const double jumpForce       = -620.0;
  static const double moveSpeed       = 220.0;
  static const double groundFriction  = 0.78;    // 0-1, makin kecil makin licin
  static const double airControl      = 0.55;    // kontrol saat di udara

  // Knight size
  static const double knightWidth     = 36.0;
  static const double knightHeight    = 52.0;

  // World
  static const double tileSize        = 32.0;
  static const double worldWidth      = 2400.0;
  static const double worldHeight     = 700.0;

  // Platform
  static const double platformHeight  = 20.0;

  // Button
  static const double buttonWidth     = 48.0;
  static const double buttonHeight    = 16.0;

  // Network — kirim posisi tiap N ms
  static const int syncIntervalMs     = 50;      // 20 kali/detik
}