import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

class MenuScreen extends StatelessWidget {
  const MenuScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Background castle (gunakan gambar dari assets)
          Image.asset('assets/images/castle_bg.jpg', fit: BoxFit.cover),
          // Overlay gelap tipis
          Container(color: Colors.black.withOpacity(0.35)),
          // Konten tengah
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Judul
                Text(
                  'SYNC OR FALL',
                  style: GoogleFonts.cinzel(
                    fontSize: 52,
                    color: const Color(0xFFD4AF37), // Gold
                    fontWeight: FontWeight.bold,
                    letterSpacing: 4,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Two Knights. One Destiny.',
                  style: GoogleFonts.cinzel(
                    fontSize: 16,
                    color: Colors.white70,
                    letterSpacing: 2,
                  ),
                ),
                const SizedBox(height: 48),
                // Tombol Play Online
                _MenuButton(
                  icon: Icons.play_arrow,
                  label: 'PLAY ONLINE',
                  onTap: () => context.push('/lobby'),
                ),
                const SizedBox(height: 16),
                // Tombol How To Play
                _MenuButton(
                  icon: Icons.menu_book,
                  label: 'HOW TO PLAY',
                  onTap: () => context.push('/how-to-play'),
                ),
                const SizedBox(height: 16),
                // Tombol Exit
                _MenuButton(
                  icon: Icons.exit_to_app,
                  label: 'EXIT',
                  onTap: () {
                    // Di web tidak ada exit, di mobile/desktop bisa
                    // SystemNavigator.pop();
                  },
                ),
                const SizedBox(height: 32),
                Text(
                  'Cross-Platform: Web • Desktop • Mobile',
                  style: GoogleFonts.cinzel(
                    fontSize: 11,
                    color: Colors.white38,
                    letterSpacing: 1,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MenuButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _MenuButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 280,
      height: 52,
      child: ElevatedButton.icon(
        icon: Icon(icon, color: Colors.black87, size: 20),
        label: Text(
          label,
          style: GoogleFonts.cinzel(
            color: Colors.black87,
            fontWeight: FontWeight.bold,
            fontSize: 15,
            letterSpacing: 2,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFFD4AF37),
          foregroundColor: Colors.black87,
          elevation: 4,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        onPressed: onTap,
      ),
    );
  }
}