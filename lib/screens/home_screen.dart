import 'package:flutter/material.dart';
import '../models/media_item.dart';
import '../services/storage_service.dart';
import '../widgets/tv_focus_card.dart';
import 'viewer_screen.dart';
import 'wifi_share_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final List<String> _pathHistory = [];
  List<MediaItem> _items = [];
  bool _loading = true;
  bool _hasPermission = false;

  @override
  void initState() {
    super.initState();
    _initStorage();
  }

  Future<void> _initStorage() async {
    final granted = await StorageService.requestPermissions();
    setState(() => _hasPermission = granted);
    if (granted) await _loadCurrentLevel();
  }

  Future<void> _loadCurrentLevel() async {
    setState(() => _loading = true);
    final list = _pathHistory.isEmpty
        ? await StorageService.getRootStorages()
        : await StorageService.listDirectory(_pathHistory.last);
    if (mounted) {
      setState(() {
        _items = list;
        _loading = false;
      });
    }
  }

  void _onItemTap(MediaItem item) {
    if (item.isFolder) {
      _pathHistory.add(item.path);
      _loadCurrentLevel();
    } else {
      final mediaOnly = _items.where((e) => !e.isFolder).toList();
      final index = mediaOnly.indexWhere((e) => e.path == item.path);
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => ViewerScreen(items: mediaOnly, initialIndex: index)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _pathHistory.isEmpty,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _pathHistory.isNotEmpty) {
          _pathHistory.removeLast();
          _loadCurrentLevel();
        }
      },
      child: Scaffold(
        backgroundColor: const Color(0xFF121212),
        appBar: AppBar(
          backgroundColor: Colors.black,
          title: Text(_pathHistory.isEmpty ? 'Galeria TV Pro' : _pathHistory.last.split('/').last),
          actions: [
            IconButton(icon: const Icon(Icons.refresh), onPressed: _loadCurrentLevel, tooltip: 'Actualizar'),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF00E676), foregroundColor: Colors.black),
                icon: const Icon(Icons.wifi_tethering),
                label: const Text('Recibir Wi-Fi', style: TextStyle(fontWeight: FontWeight.bold)),
                onPressed: () async {
                  await Navigator.push(context, MaterialPageRoute(builder: (_) => const WifiShareScreen()));
                  _loadCurrentLevel();
                },
              ),
            ),
          ],
        ),
        body: !_hasPermission
            ? Center(child: ElevatedButton(onPressed: _initStorage, child: const Text('Conceder Permisos')))
            : _loading
                ? const Center(child: CircularProgressIndicator(color: Color(0xFF00E676)))
                : _items.isEmpty
                    ? const Center(child: Text('Carpeta vacía', style: TextStyle(fontSize: 18, color: Colors.white54)))
                    : GridView.builder(
                        padding: const EdgeInsets.all(20),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 4,
                          childAspectRatio: 1.35,
                          crossAxisSpacing: 18,
                          mainAxisSpacing: 18,
                        ),
                        itemCount: _items.length,
                        itemBuilder: (_, i) => TvFocusCard(
                          item: _items[i],
                          autofocus: i == 0,
                          onSelect: () => _onItemTap(_items[i]),
                        ),
                      ),
      ),
    );
  }
}
