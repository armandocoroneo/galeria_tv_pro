import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../services/wifi_server_service.dart';

class WifiShareScreen extends StatefulWidget {
  const WifiShareScreen({super.key});

  @override
  State<WifiShareScreen> createState() => _WifiShareScreenState();
}

class _WifiShareScreenState extends State<WifiShareScreen> {
  late WifiServerService _server;
  String? _url;
  bool _loading = true;
  final List<String> _receivedFiles = [];

  @override
  void initState() {
    super.initState();
    _server = WifiServerService(
      onFileReceived: (name) {
        if (mounted) {
          setState(() => _receivedFiles.insert(0, name));
        }
      },
    );
    _startServer();
  }

  Future<void> _startServer() async {
    final url = await _server.start();
    if (mounted) {
      setState(() {
        _url = url;
        _loading = false;
      });
    }
  }

  @override
  void dispose() {
    _server.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: const Text('Recibir Archivos por Wi-Fi'),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF00E676)))
          : _url == null
              ? const Center(
                  child: Text('Sin conexión Wi-Fi o Red Local', style: TextStyle(fontSize: 20)),
                )
              : Row(
                  children: [
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: QrImageView(data: _url!, size: 200),
                          ),
                          const SizedBox(height: 18),
                          const Text('Escanea el QR o abre en tu navegador:', style: TextStyle(color: Colors.white70)),
                          const SizedBox(height: 6),
                          Text(_url!, style: const TextStyle(color: Color(0xFF00E676), fontSize: 24, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 6),
                          const Text('Guardado en: Download/GaleriaTV', style: TextStyle(color: Colors.white38, fontSize: 13)),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Container(
                        margin: const EdgeInsets.all(24),
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0xFF1E1E1E),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Recibidos (${_receivedFiles.length}):', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                            const Divider(color: Colors.white24),
                            Expanded(
                              child: _receivedFiles.isEmpty
                                  ? const Center(child: Text('Esperando archivos...', style: TextStyle(color: Colors.white38)))
                                  : ListView.builder(
                                      itemCount: _receivedFiles.length,
                                      itemBuilder: (_, i) => ListTile(
                                        leading: const Icon(Icons.check_circle, color: Color(0xFF00E676)),
                                        title: Text(_receivedFiles[i], maxLines: 1, overflow: TextOverflow.ellipsis),
                                      ),
                                    ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
    );
  }
}
