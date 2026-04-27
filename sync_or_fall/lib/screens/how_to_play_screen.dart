import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

class HowToPlayScreen extends StatelessWidget {
  const HowToPlayScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Background
          // Image.asset('assets/images/castle_bg.png', fit: BoxFit.cover),
          Container(color: const Color(0xFF0D1525)),

          SafeArea(
            child: Column(
              children: [
                // Header
                Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 12),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: () => context.pop(),
                        icon: const Icon(Icons.arrow_back_ios,
                            color: Color(0xFFD4AF37), size: 20),
                      ),
                      Expanded(
                        child: Text(
                          'How to Play',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.cinzel(
                            fontSize: 26,
                            color: const Color(0xFFD4AF37),
                            fontWeight: FontWeight.bold,
                            letterSpacing: 2,
                          ),
                        ),
                      ),
                      // Spacer biar judul tetap center
                      const SizedBox(width: 48),
                    ],
                  ),
                ),

                // Konten scrollable
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 8),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 600),
                        child: Column(
                          children: [
                            // === OBJECTIVE ===
                            _InfoCard(
                              color: const Color(0xFFD4AF37),
                              icon: Icons.emoji_events,
                              title: 'Objective',
                              child: Text(
                                'Work together with your teammate to reach the finish. '
                                'Both players must coordinate to activate buttons that '
                                'control platforms, creating pathways to cross gaps and obstacles.',
                                style: _bodyStyle(),
                              ),
                            ),
                            const SizedBox(height: 16),

                            // === CORE MECHANICS ===
                            _InfoCard(
                              color: const Color(0xFF4A9EFF),
                              icon: Icons.bolt,
                              title: 'Core Mechanics',
                              child: Column(
                                children: [
                                  _NumberedItem(
                                    number: 1,
                                    color: const Color(0xFF4A9EFF),
                                    title: 'Buttons & Platforms',
                                    desc:
                                        'Stand on colored buttons to activate corresponding platforms. '
                                        'Each button controls specific platforms — work together to create safe paths.',
                                  ),
                                  const SizedBox(height: 12),
                                  _NumberedItem(
                                    number: 2,
                                    color: const Color(0xFFFF6B35),
                                    title: 'Synchronization',
                                    desc:
                                        'Some platforms require both players to activate different buttons simultaneously. '
                                        'Communication and timing are essential!',
                                  ),
                                  const SizedBox(height: 12),
                                  _NumberedItem(
                                    number: 3,
                                    color: const Color(0xFF4CAF50),
                                    title: 'Reach the Finish',
                                    desc:
                                        'Both players must reach the finish to complete the level. '
                                        'Make sure neither player gets left behind!',
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 16),

                            // === CONTROLS ===
                            _InfoCard(
                              color: const Color(0xFF9C27B0),
                              icon: Icons.gamepad,
                              title: 'Controls',
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Web/Desktop
                                  Expanded(
                                    child: _ControlBox(
                                      title: 'Web / Desktop',
                                      items: const [
                                        _ControlItem(
                                            action: 'Move Left/Right',
                                            keys: 'A/D  or  ←/→'),
                                        _ControlItem(
                                            action: 'Jump',
                                            keys: 'W  or  ↑  or  Space'),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  // Mobile
                                  Expanded(
                                    child: _ControlBox(
                                      title: 'Mobile',
                                      items: const [
                                        _ControlItem(
                                            action: 'Move',
                                            keys: 'Virtual Joystick'),
                                        _ControlItem(
                                            action: 'Jump',
                                            keys: 'Jump Button'),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 16),

                            // === PRO TIPS ===
                            _InfoCard(
                              color: const Color(0xFF4CAF50),
                              icon: Icons.people,
                              title: 'Pro Tips',
                              child: Column(
                                children: [
                                  _TipItem(
                                      '💬  Communicate with your teammate — coordination is key!'),
                                  _TipItem(
                                      '🧠  Plan your moves before executing them'),
                                  _TipItem(
                                      '⚠️  Watch out for gaps — falling means restarting'),
                                  _TipItem(
                                      '👣  Some platforms disappear when you step off the button'),
                                ],
                              ),
                            ),
                            const SizedBox(height: 32),

                            // Tombol mulai
                            SizedBox(
                              width: double.infinity,
                              height: 52,
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFFD4AF37),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                                onPressed: () => context.push('/lobby'),
                                child: Text(
                                  'PLAY NOW',
                                  style: GoogleFonts.cinzel(
                                    color: Colors.black87,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15,
                                    letterSpacing: 2,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 24),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  TextStyle _bodyStyle() => GoogleFonts.nunito(
        fontSize: 14,
        color: Colors.white70,
        height: 1.6,
      );
}

// ─── WIDGETS PEMBANTU ────────────────────────────────────────

class _InfoCard extends StatelessWidget {
  final Color color;
  final IconData icon;
  final String title;
  final Widget child;

  const _InfoCard({
    required this.color,
    required this.icon,
    required this.title,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF1A2640),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header card
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              const SizedBox(width: 12),
              Text(
                title,
                style: GoogleFonts.cinzel(
                  fontSize: 17,
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }
}

class _NumberedItem extends StatelessWidget {
  final int number;
  final Color color;
  final String title;
  final String desc;

  const _NumberedItem({
    required this.number,
    required this.color,
    required this.title,
    required this.desc,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 26,
          height: 26,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(6),
          ),
          alignment: Alignment.center,
          child: Text(
            '$number',
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                  style: GoogleFonts.nunito(
                    fontSize: 14,
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  )),
              const SizedBox(height: 4),
              Text(desc,
                  style: GoogleFonts.nunito(
                    fontSize: 13,
                    color: Colors.white60,
                    height: 1.5,
                  )),
            ],
          ),
        ),
      ],
    );
  }
}

class _ControlBox extends StatelessWidget {
  final String title;
  final List<_ControlItem> items;

  const _ControlBox({required this.title, required this.items});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.white10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: GoogleFonts.nunito(
                fontSize: 13,
                color: Colors.white,
                fontWeight: FontWeight.bold,
              )),
          const SizedBox(height: 10),
          ...items,
        ],
      ),
    );
  }
}

class _ControlItem extends StatelessWidget {
  final String action;
  final String keys;

  const _ControlItem({required this.action, required this.keys});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(action,
              style: GoogleFonts.nunito(
                  fontSize: 12, color: Colors.white54)),
          const SizedBox(height: 4),
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.white10,
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(keys,
                style: GoogleFonts.sourceCodePro(
                  fontSize: 12,
                  color: Colors.white70,
                )),
          ),
        ],
      ),
    );
  }
}

class _TipItem extends StatelessWidget {
  final String text;
  const _TipItem(this.text);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        text,
        style: GoogleFonts.nunito(
          fontSize: 13,
          color: Colors.white70,
          height: 1.5,
        ),
      ),
    );
  }
}