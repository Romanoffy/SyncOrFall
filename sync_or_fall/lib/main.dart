import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'dart:io' show Platform;

// Mengecek URL backend berdasarkan platform (Web / Android / iOS / Desktop)
String getBackendUrl() {
  if (kIsWeb) {
    return 'http://localhost:3000/api';
  }
  try {
    if (Platform.isAndroid) {
      return 'http://10.0.2.2:3000/api'; // Android Emulator alias untuk localhost komputer
    }
  } catch (_) {
    // Ignore error if Platform is not supported
  }
  return 'http://127.0.0.1:3000/api';
}

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Sync or Fall',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      home: const BackendTestScreen(),
    );
  }
}

class BackendTestScreen extends StatefulWidget {
  const BackendTestScreen({super.key});

  @override
  State<BackendTestScreen> createState() => _BackendTestScreenState();
}

class _BackendTestScreenState extends State<BackendTestScreen> {
  String _statusMessage = 'Belum terhubung ke backend';
  bool _isLoading = false;

  Future<void> _pingBackend() async {
    setState(() {
      _isLoading = true;
      _statusMessage = 'Menghubungkan ke API...';
    });

    final url = getBackendUrl();

    try {
      final response = await http
          .get(Uri.parse(url))
          .timeout(const Duration(seconds: 5));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          _statusMessage =
              '✅ Berhasil Terhubung!\n\n'
              'Pesan: ${data['message']}\n'
              'Versi: ${data['version']}\n'
              'Waktu: ${data['timestamp']}';
        });
      } else {
        setState(() {
          _statusMessage = '❌ Gagal. Status Code: ${response.statusCode}';
        });
      }
    } catch (e) {
      setState(() {
        _statusMessage =
            '❌ Error koneksi:\n$e\n\n(Pastikan backend Express.js sudah jalan: npm run dev)';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sync or Fall Dashboard'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.sync_alt, size: 80, color: Colors.teal),
              const SizedBox(height: 24),
              Text(
                'Status Koneksi Frontend - Backend',
                style: Theme.of(context).textTheme.titleLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.teal.shade200, width: 2),
                ),
                width: double.infinity,
                child: Text(
                  _statusMessage,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 16, height: 1.5),
                ),
              ),
              const SizedBox(height: 32),
              ElevatedButton.icon(
                onPressed: _isLoading ? null : _pingBackend,
                icon: _isLoading
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(strokeWidth: 3),
                      )
                    : const Icon(Icons.network_ping),
                label: const Text('Cek Koneksi Backend'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 32,
                    vertical: 16,
                  ),
                  textStyle: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                  elevation: 2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
