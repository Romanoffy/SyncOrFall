import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'screens/menu_screen.dart';
import 'screens/lobby_screen.dart';
import 'screens/how_to_play_screen.dart';
import 'screens/game_screen.dart';
import 'screens/splash_screen.dart';

void main() {
  runApp(const SyncOrFallApp());
}

class SyncOrFallApp extends StatelessWidget {
  const SyncOrFallApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Sync or Fall',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(),
      routerConfig: _router,
    );
  }
}

final _router = GoRouter(
  initialLocation: '/splash',        // mulai dari splash
  routes: [
    GoRoute(path: '/splash', builder: (_, __) => const SplashScreen()),
    GoRoute(path: '/', builder: (_, __) => const MenuScreen()),
    GoRoute(path: '/lobby', builder: (_, __) => const LobbyScreen()),
    GoRoute(path: '/how-to-play', builder: (_, __) => const HowToPlayScreen()),
    GoRoute(
      path: '/game',
      builder: (context, state) {
        final extra = state.extra as Map;
        return GameScreen(
          roomCode: extra['roomCode'],
          initialGameState: extra['gameState'],
          mySocketId: extra['socketId'],
        );
      },
    ),
  ],
);