import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/socket_service.dart';
import 'package:flame/game.dart';
import '../game/sync_or_fall_game.dart';

class GameScreen extends StatefulWidget {
  final String roomCode;
  final Map initialGameState;
  final String mySocketId;

  const GameScreen({
    super.key,
    required this.roomCode,
    required this.initialGameState,
    required this.mySocketId,
  });

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  final _socket = SocketService();
  bool _levelComplete = false;
  bool _partnerDisconnected = false;
  bool _isPaused = false;

  // Nanti akan diisi instance FlameGame
  late SyncOrFallGame _game;

@override
void initState() {
  super.initState();

  final playerIds = (widget.initialGameState['playerIds'] as List);
  final isHost    = playerIds.isNotEmpty &&
                    playerIds[0] == widget.mySocketId;

  _game = SyncOrFallGame(
    roomCode: widget.roomCode,
    mySocketId: widget.mySocketId,
    isHost: isHost,
    onLevelComplete: () {
      if (mounted) setState(() => _levelComplete = true);
    },
    onPartnerDisconnected: () {
      if (mounted) setState(() => _partnerDisconnected = true);
    },
    onLocalFell: () {
      // Opsional: tampilkan notif kecil "Kamu jatuh!"
    },
  );

  // Socket listeners — SyncManager sudah handle partner_moved & state_update
  _socket.onLevelComplete(() {
    if (mounted) setState(() => _levelComplete = true);
  });
  _socket.onPartnerDisconnected(() {
    if (mounted) setState(() => _partnerDisconnected = true);
  });
}


  @override
  void dispose() {
    super.dispose();
  }

  void _togglePause() {
    setState(() => _isPaused = !_isPaused);
  }

  void _exitToMenu() {
    context.go('/');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // ── 1. GAME CANVAS ──────────────────────────────
          GameWidget(game: _game),

          // ── 2. HUD ATAS ─────────────────────────────────
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                  horizontal: 16, vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Room code
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.black54,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                          color: const Color(0xFFD4AF37).withOpacity(0.4)),
                    ),
                    child: Row(children: [
                      const Icon(Icons.link,
                          color: Color(0xFFD4AF37), size: 14),
                      const SizedBox(width: 6),
                      Text(widget.roomCode,
                          style: GoogleFonts.sourceCodePro(
                            color: const Color(0xFFD4AF37),
                            fontSize: 13,
                            letterSpacing: 2,
                            fontWeight: FontWeight.bold,
                          )),
                    ]),
                  ),

                  // Level label (nanti dinamis)
                  Text('Level 1',
                      style: GoogleFonts.cinzel(
                        color: Colors.white70,
                        fontSize: 14,
                        letterSpacing: 2,
                      )),

                  // Tombol pause
                  GestureDetector(
                    onTap: _togglePause,
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.black54,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.white24),
                      ),
                      child: Icon(
                        _isPaused ? Icons.play_arrow : Icons.pause,
                        color: Colors.white70,
                        size: 20,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ── 3. MOBILE CONTROLS (bawah layar) ────────────
          // Hanya tampil di mobile — di web/desktop pakai keyboard
          if (_isMobile(context)) _buildMobileControls(),

          // ── 4. OVERLAY PAUSE ────────────────────────────
          if (_isPaused) _buildPauseOverlay(),

          // ── 5. OVERLAY LEVEL COMPLETE ───────────────────
          if (_levelComplete) _buildLevelCompleteOverlay(),

          // ── 6. OVERLAY PARTNER DISCONNECTED ────────────
          if (_partnerDisconnected) _buildDisconnectedOverlay(),
        ],
      ),
    );
  }

  bool _isMobile(BuildContext context) {
    return MediaQuery.of(context).size.width < 700;
  }

  // ─── MOBILE CONTROLS ─────────────────────────────────────
  Widget _buildMobileControls() {
    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(
              horizontal: 24, vertical: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // D-pad kiri/kanan
              Row(children: [
                _ControlBtn(
                  icon: Icons.arrow_back,
                  onPressed: () => _game.localKnight.setMoveLeft(true),
                  onRelease: () => _game.localKnight.setMoveLeft(false),
                ),
                const SizedBox(width: 8),
                _ControlBtn(
                  icon: Icons.arrow_forward,
                  onPressed: () => _game.localKnight.setMoveRight(true),
                  onRelease: () => _game.localKnight.setMoveRight(false),
                ),
              ]),
              // Tombol jump
              _ControlBtn(
                icon: Icons.keyboard_arrow_up,
                size: 64,
                onPressed: () => _game.localKnight.triggerJump(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ─── OVERLAY PAUSE ───────────────────────────────────────
  Widget _buildPauseOverlay() {
    return Container(
      color: Colors.black.withOpacity(0.75),
      child: Center(
        child: Container(
          width: 280,
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(
            color: const Color(0xFF1A2035),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
                color: const Color(0xFFD4AF37).withOpacity(0.4)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('PAUSED',
                  style: GoogleFonts.cinzel(
                      color: const Color(0xFFD4AF37),
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 3)),
              const SizedBox(height: 24),
              _OverlayButton(
                label: 'LANJUT',
                icon: Icons.play_arrow,
                color: const Color(0xFFD4AF37),
                textColor: Colors.black87,
                onTap: _togglePause,
              ),
              const SizedBox(height: 12),
              _OverlayButton(
                label: 'KELUAR',
                icon: Icons.exit_to_app,
                color: Colors.transparent,
                textColor: Colors.white60,
                border: true,
                onTap: _exitToMenu,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ─── OVERLAY LEVEL COMPLETE ──────────────────────────────
  Widget _buildLevelCompleteOverlay() {
    return Container(
      color: Colors.black.withOpacity(0.8),
      child: Center(
        child: Container(
          width: 300,
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(
            color: const Color(0xFF1A2035),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFD4AF37).withOpacity(0.6)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.emoji_events,
                  color: Color(0xFFD4AF37), size: 56),
              const SizedBox(height: 16),
              Text('LEVEL COMPLETE!',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.cinzel(
                      color: const Color(0xFFD4AF37),
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 2)),
              const SizedBox(height: 8),
              Text('Kedua ksatria berhasil!',
                  style: GoogleFonts.nunito(
                      color: Colors.white60, fontSize: 14)),
              const SizedBox(height: 28),
              _OverlayButton(
                label: 'MAIN LAGI',
                icon: Icons.replay,
                color: const Color(0xFFD4AF37),
                textColor: Colors.black87,
                onTap: () {
                  setState(() => _levelComplete = false);
                  // Nanti: restart game
                },
              ),
              const SizedBox(height: 12),
              _OverlayButton(
                label: 'MENU UTAMA',
                icon: Icons.home,
                color: Colors.transparent,
                textColor: Colors.white60,
                border: true,
                onTap: _exitToMenu,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ─── OVERLAY PARTNER DISCONNECTED ───────────────────────
  Widget _buildDisconnectedOverlay() {
    return Container(
      color: Colors.black.withOpacity(0.85),
      child: Center(
        child: Container(
          width: 300,
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(
            color: const Color(0xFF1A2035),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.redAccent.withOpacity(0.5)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.wifi_off, color: Colors.redAccent, size: 48),
              const SizedBox(height: 16),
              Text('Partner Terputus',
                  style: GoogleFonts.cinzel(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text('Koneksi partner terputus.\nGame tidak dapat dilanjutkan.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.nunito(
                      color: Colors.white54, fontSize: 13, height: 1.6)),
              const SizedBox(height: 28),
              _OverlayButton(
                label: 'KEMBALI KE MENU',
                icon: Icons.home,
                color: const Color(0xFFD4AF37),
                textColor: Colors.black87,
                onTap: _exitToMenu,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── WIDGET PEMBANTU ─────────────────────────────────────────

class _ControlBtn extends StatelessWidget {
  final IconData icon;
  final VoidCallback onPressed;
  final VoidCallback? onRelease;
  final double size;

  const _ControlBtn({
    required this.icon,
    required this.onPressed,
    this.onRelease,
    this.size = 52,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => onPressed(),
      onTapUp: (_) => onRelease?.call(),
      onTapCancel: () => onRelease?.call(),
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.15),
          borderRadius: BorderRadius.circular(size / 4),
          border: Border.all(color: Colors.white24),
        ),
        child: Icon(icon, color: Colors.white70, size: size * 0.45),
      ),
    );
  }
}

class _OverlayButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final Color textColor;
  final VoidCallback onTap;
  final bool border;

  const _OverlayButton({
    required this.label,
    required this.icon,
    required this.color,
    required this.textColor,
    required this.onTap,
    this.border = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 46,
      child: ElevatedButton.icon(
        icon: Icon(icon, size: 18, color: textColor),
        label: Text(label,
            style: GoogleFonts.cinzel(
              color: textColor,
              fontWeight: FontWeight.bold,
              fontSize: 13,
              letterSpacing: 1.5,
            )),
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
            side: border
                ? const BorderSide(color: Colors.white24)
                : BorderSide.none,
          ),
        ),
        onPressed: onTap,
      ),
    );
  }
}