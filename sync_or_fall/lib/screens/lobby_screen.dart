import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/socket_service.dart';

class LobbyScreen extends StatefulWidget {
  const LobbyScreen({super.key});

  @override
  State<LobbyScreen> createState() => _LobbyScreenState();
}

class _LobbyScreenState extends State<LobbyScreen> with TickerProviderStateMixin {
  final _socket = SocketService();
  final _codeController = TextEditingController();

  String? _roomCode;
  bool _isHost       = false;
  bool _isWaiting    = false;   // sudah buat/join room, menunggu partner
  bool _isReadyPhase = false;   // kedua pemain sudah di room, fase ready
  bool _iAmReady     = false;   // apakah saya sudah tekan READY
  bool _partnerReady = false;   // apakah partner sudah tekan READY
  bool _allReady     = false;   // kedua-duanya sudah READY
  String _mySocketId = '';
  String _statusMessage = '';

  // Animasi tombol READY
  late AnimationController _pulseCtrl;
  late Animation<double>   _pulseAnim;

  @override
  void initState() {
    super.initState();

    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..repeat(reverse: true);
    _pulseAnim = Tween<double>(begin: 1.0, end: 1.06).animate(
      CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut),
    );

    _socket.connect();
    _mySocketId = _socket.socket.id ?? '';

    // Saat socket connect, ambil ID (gunakan .on karena onConnect tidak tersedia di semua versi)
    _socket.socket.on('connect', (_) {
      if (mounted) setState(() => _mySocketId = _socket.socket.id ?? '');
    });

    // Partner bergabung ke room
    _socket.socket.on('partner_joined', (_) {
      setState(() => _statusMessage = 'Partner terhubung! Menunggu kedua pemain...');
    });

    // Server minta semua pemain ready
    _socket.onWaitingReady((data) {
      setState(() {
        _isReadyPhase = true;
        _isWaiting    = false;
        _statusMessage = 'Kedua pemain terhubung!';
      });
    });

    // Update status ready dari server
    _socket.onReadyUpdate((data) {
      final readyList = (data['readyPlayers'] as List?) ?? [];
      if (mounted) setState(() {
        _allReady = data['allReady'] == true;
        if (_mySocketId.isNotEmpty) {
          _iAmReady     = readyList.contains(_mySocketId);
          _partnerReady = readyList.any((id) => id != _mySocketId);
        }
        if (_allReady) {
          _statusMessage = _isHost
              ? 'Semua siap! Kamu bisa memulai game.'
              : 'Semua siap! Menunggu host memulai...';
        }
      });
    });

    // Game dimulai
    _socket.onGameStart((data) {
      if (mounted) {
        context.push('/game', extra: {
          'roomCode': _roomCode,
          'gameState': data,
          'socketId': _socket.socket.id,
        });
      }
    });

    // Partner disconnect
    _socket.onPartnerDisconnected(() {
      if (mounted) {
        setState(() {
          _isReadyPhase = false;
          _isWaiting    = true;
          _iAmReady     = false;
          _partnerReady = false;
          _allReady     = false;
          _statusMessage = 'Partner terputus. Menunggu partner baru...';
        });
      }
    });
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    _codeController.dispose();
    super.dispose();
  }

  void _createRoom() {
    _socket.createRoom((response) {
      if (response['success'] == true) {
        setState(() {
          _roomCode     = response['roomCode'];
          _isWaiting    = true;
          _isHost       = true;
          _statusMessage = 'Menunggu partner bergabung...';
        });
      } else {
        setState(() => _statusMessage = response['error'] ?? 'Gagal membuat room');
      }
    });
  }

  void _joinRoom() {
    final code = _codeController.text.trim().toUpperCase();
    if (code.length != 6) {
      setState(() => _statusMessage = 'Kode harus 6 karakter');
      return;
    }
    _socket.joinRoom(code, (response) {
      if (response['success'] == true) {
        setState(() {
          _roomCode     = code;
          _isWaiting    = true;
          _isHost       = false;
          _statusMessage = 'Bergabung ke room... menunggu partner';
        });
      } else {
        setState(() => _statusMessage = response['error'] ?? 'Gagal bergabung');
      }
    });
  }

  void _sendReady() {
    if (_iAmReady || _roomCode == null) return;
    _socket.sendReady(_roomCode!, (response) {
      // State diupdate lewat ready_update event
    });
  }

  void _startGame() {
    if (!_allReady || !_isHost || _roomCode == null) return;
    setState(() => _statusMessage = 'Memulai game...');
    _socket.sendStartGame(_roomCode!, (response) {
      if (response['success'] != true) {
        setState(() => _statusMessage = response['error'] ?? 'Gagal memulai game');
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Background
          Image.asset('assets/images/castle_bg.jpg', fit: BoxFit.cover),
          Container(color: Colors.black.withOpacity(0.60)),

          // Konten
          Center(
            child: SingleChildScrollView(
              child: Container(
                width: 380,
                padding: const EdgeInsets.all(32),
                decoration: BoxDecoration(
                  color: const Color(0xFF1A2035).withOpacity(0.94),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: const Color(0xFFD4AF37).withOpacity(0.45),
                    width: 1.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFD4AF37).withOpacity(0.12),
                      blurRadius: 30,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 350),
                  child: _isReadyPhase
                      ? _buildReadyPhase()
                      : _isWaiting
                          ? _buildWaitingPhase()
                          : _buildInitialPhase(),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── FASE AWAL: buat atau join room ───────────────────────
  Widget _buildInitialPhase() {
    return Column(
      key: const ValueKey('initial'),
      mainAxisSize: MainAxisSize.min,
      children: [
        _goldTitle('PLAY ONLINE'),
        const SizedBox(height: 28),

        // Tombol Create Room
        _goldButton(label: 'BUAT ROOM', icon: Icons.add, onTap: _createRoom),
        const SizedBox(height: 16),

        // Divider
        const Row(children: [
          Expanded(child: Divider(color: Colors.white24)),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 12),
            child: Text('atau', style: TextStyle(color: Colors.white38, fontSize: 12)),
          ),
          Expanded(child: Divider(color: Colors.white24)),
        ]),
        const SizedBox(height: 16),

        // Input kode join
        TextField(
          controller: _codeController,
          textCapitalization: TextCapitalization.characters,
          textAlign: TextAlign.center,
          maxLength: 6,
          style: GoogleFonts.sourceCodePro(
            color: Colors.white, fontSize: 22, letterSpacing: 8),
          decoration: InputDecoration(
            counterText: '',
            hintText: 'KODE ROOM',
            hintStyle: GoogleFonts.sourceCodePro(
              color: Colors.white24, letterSpacing: 4, fontSize: 18),
            filled: true,
            fillColor: Colors.white10,
            border: _inputBorder(),
            enabledBorder: _inputBorder(),
            focusedBorder: _inputBorder(focused: true),
          ),
        ),
        const SizedBox(height: 12),
        _outlineButton(label: 'GABUNG ROOM', onTap: _joinRoom),

        if (_statusMessage.isNotEmpty) ...[
          const SizedBox(height: 12),
          Text(_statusMessage,
            style: GoogleFonts.nunito(color: Colors.redAccent, fontSize: 12),
            textAlign: TextAlign.center),
        ],
        const SizedBox(height: 16),
        _backButton(),
      ],
    );
  }

  // ── FASE MENUNGGU PARTNER ────────────────────────────────
  Widget _buildWaitingPhase() {
    return Column(
      key: const ValueKey('waiting'),
      mainAxisSize: MainAxisSize.min,
      children: [
        _goldTitle(_isHost ? 'ROOM DIBUAT' : 'BERGABUNG'),
        const SizedBox(height: 24),

        if (_isHost && _roomCode != null) ...[
          Text('Kode Room-mu:', style: GoogleFonts.nunito(
            color: Colors.white54, fontSize: 13)),
          const SizedBox(height: 8),
          GestureDetector(
            onTap: () {
              Clipboard.setData(ClipboardData(text: _roomCode!));
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Kode disalin!'),
                  backgroundColor: Color(0xFF1A2035),
                  duration: Duration(seconds: 2),
                ));
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
              decoration: BoxDecoration(
                border: Border.all(color: const Color(0xFFD4AF37), width: 1.5),
                borderRadius: BorderRadius.circular(10),
                color: const Color(0xFFD4AF37).withOpacity(0.08),
              ),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Text(_roomCode!,
                  style: GoogleFonts.sourceCodePro(
                    color: const Color(0xFFD4AF37),
                    fontSize: 32, letterSpacing: 10,
                    fontWeight: FontWeight.bold)),
                const SizedBox(width: 10),
                const Icon(Icons.copy, color: Color(0xFFD4AF37), size: 16),
              ]),
            ),
          ),
          const SizedBox(height: 8),
          Text('Bagikan kode ini ke partner-mu',
            style: GoogleFonts.nunito(color: Colors.white30, fontSize: 11)),
        ],

        const SizedBox(height: 24),
        const CircularProgressIndicator(
          color: Color(0xFFD4AF37), strokeWidth: 2),
        const SizedBox(height: 16),
        Text(_statusMessage,
          style: GoogleFonts.nunito(color: Colors.white60, fontSize: 13),
          textAlign: TextAlign.center),
        const SizedBox(height: 20),
        _backButton(),
      ],
    );
  }

  // ── FASE READY ────────────────────────────────────────────
  Widget _buildReadyPhase() {
    return Column(
      key: const ValueKey('ready'),
      mainAxisSize: MainAxisSize.min,
      children: [
        _goldTitle('SIAP TEMPUR?'),
        const SizedBox(height: 8),
        if (_roomCode != null)
          Text('Room: $_roomCode',
            style: GoogleFonts.sourceCodePro(
              color: Colors.white38, fontSize: 12, letterSpacing: 4)),
        const SizedBox(height: 28),

        // Status kedua pemain
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _playerReadyCard(
              label: 'Kamu',
              isReady: _iAmReady,
              isHost: _isHost,
            ),
            _playerReadyCard(
              label: 'Partner',
              isReady: _partnerReady,
              isHost: !_isHost,
            ),
          ],
        ),
        const SizedBox(height: 28),

        // Tombol READY — berkedip jika belum ready
        if (!_iAmReady)
          ScaleTransition(
            scale: _pulseAnim,
            child: _goldButton(
              label: 'SIAP!',
              icon: Icons.check_circle_outline,
              onTap: _sendReady,
            ),
          )
        else
          Container(
            width: double.infinity,
            height: 48,
            decoration: BoxDecoration(
              color: const Color(0xFF69F0AE).withOpacity(0.15),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFF69F0AE), width: 1.5),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.check_circle, color: Color(0xFF69F0AE), size: 18),
                const SizedBox(width: 8),
                Text('SIAP',
                  style: GoogleFonts.cinzel(
                    color: const Color(0xFF69F0AE),
                    fontWeight: FontWeight.bold,
                    letterSpacing: 2,
                  )),
              ],
            ),
          ),

        // Tombol START (hanya host, muncul jika semua ready)
        if (_isHost && _allReady) ...[
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton.icon(
              icon: const Icon(Icons.play_arrow, size: 22),
              label: Text('MULAI GAME!',
                style: GoogleFonts.cinzel(
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                  letterSpacing: 2,
                )),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFD4AF37),
                foregroundColor: Colors.black87,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
                elevation: 4,
              ),
              onPressed: _startGame,
            ),
          ),
        ],

        if (_statusMessage.isNotEmpty) ...[
          const SizedBox(height: 12),
          Text(_statusMessage,
            style: GoogleFonts.nunito(
              color: _allReady
                  ? const Color(0xFF69F0AE)
                  : Colors.white54,
              fontSize: 12,
            ),
            textAlign: TextAlign.center),
        ],
        const SizedBox(height: 16),
        _backButton(),
      ],
    );
  }

  // ─── WIDGET PEMBANTU ─────────────────────────────────────
  Widget _playerReadyCard({
    required String label,
    required bool isReady,
    required bool isHost,
  }) {
    return Container(
      width: 130,
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
      decoration: BoxDecoration(
        color: isReady
            ? const Color(0xFF69F0AE).withOpacity(0.10)
            : Colors.white.withOpacity(0.04),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isReady
              ? const Color(0xFF69F0AE).withOpacity(0.7)
              : Colors.white24,
          width: 1.5,
        ),
      ),
      child: Column(children: [
        Icon(
          isReady ? Icons.check_circle : Icons.radio_button_unchecked,
          color: isReady ? const Color(0xFF69F0AE) : Colors.white38,
          size: 28,
        ),
        const SizedBox(height: 6),
        Text(label,
          style: GoogleFonts.cinzel(
            color: Colors.white70, fontSize: 12, letterSpacing: 1)),
        if (isHost)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: const Color(0xFFD4AF37).withOpacity(0.15),
                borderRadius: BorderRadius.circular(4),
                border: Border.all(
                  color: const Color(0xFFD4AF37).withOpacity(0.5)),
              ),
              child: Text('HOST',
                style: GoogleFonts.cinzel(
                  color: const Color(0xFFD4AF37),
                  fontSize: 9, letterSpacing: 1.5,
                  fontWeight: FontWeight.bold)),
            ),
          ),
        Text(
          isReady ? 'SIAP' : 'BELUM',
          style: GoogleFonts.nunito(
            color: isReady ? const Color(0xFF69F0AE) : Colors.white38,
            fontSize: 11, fontWeight: FontWeight.bold),
        ),
      ]),
    );
  }

  Widget _goldTitle(String text) {
    return Text(text,
      style: GoogleFonts.cinzel(
        color: const Color(0xFFD4AF37),
        fontSize: 22,
        fontWeight: FontWeight.bold,
        letterSpacing: 3,
      ));
  }

  Widget _goldButton({
    required String label,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: ElevatedButton.icon(
        icon: Icon(icon, size: 18),
        label: Text(label,
          style: GoogleFonts.cinzel(
            fontWeight: FontWeight.bold,
            letterSpacing: 1.5,
            fontSize: 13,
          )),
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFD4AF37),
          foregroundColor: Colors.black87,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10)),
        ),
        onPressed: onTap,
      ),
    );
  }

  Widget _outlineButton({
    required String label,
    required VoidCallback onTap,
  }) {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: OutlinedButton(
        style: OutlinedButton.styleFrom(
          foregroundColor: const Color(0xFFD4AF37),
          side: const BorderSide(color: Color(0xFFD4AF37), width: 1.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10)),
        ),
        onPressed: onTap,
        child: Text(label,
          style: GoogleFonts.cinzel(
            fontWeight: FontWeight.bold, letterSpacing: 1.5)),
      ),
    );
  }

  Widget _backButton() {
    return TextButton(
      onPressed: () => context.pop(),
      child: Text('← Kembali',
        style: GoogleFonts.cinzel(color: Colors.white38, fontSize: 12)),
    );
  }

  OutlineInputBorder _inputBorder({bool focused = false}) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: BorderSide(
        color: focused ? const Color(0xFFD4AF37) : Colors.white24),
    );
  }
}