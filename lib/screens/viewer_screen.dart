import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import '../models/media_item.dart';
import '../widgets/video_player_box.dart';

class ViewerScreen extends StatefulWidget {
  final List<MediaItem> items;
  final int initialIndex;

  const ViewerScreen({super.key, required this.items, required this.initialIndex});

  @override
  State<ViewerScreen> createState() => _ViewerScreenState();
}

class _ViewerScreenState extends State<ViewerScreen> {
  late int _index;
  bool _slideshow = false;
  int _intervalSec = 5;
  Timer? _timer;
  final _videoKey = GlobalKey<State<VideoPlayerBox>>();

  @override
  void initState() {
    super.initState();
    _index = widget.initialIndex;
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _toggleSlideshow() {
    setState(() => _slideshow = !_slideshow);
    _restartTimer();
  }

  void _restartTimer() {
    _timer?.cancel();
    if (_slideshow && widget.items[_index].isImage) {
      _timer = Timer.periodic(Duration(seconds: _intervalSec), (_) => _next());
    }
  }

  void _next() {
    setState(() => _index = (_index + 1) % widget.items.length);
    _restartTimer();
  }

  void _prev() {
    setState(() => _index = (_index - 1 + widget.items.length) % widget.items.length);
    _restartTimer();
  }

  Future<void> _shareCurrent() async {
    _timer?.cancel();
    final item = widget.items[_index];
    await Share.shareXFiles([XFile(item.path)], text: item.name);
    _restartTimer();
  }
  KeyEventResult _handleKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    final key = event.logicalKey;
    final current = widget.items[_index];

    if (key == LogicalKeyboardKey.arrowRight) {
      current.isVideo ? (_videoKey.currentState as dynamic)?.seekRelative(10) : _next();
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowLeft) {
      current.isVideo ? (_videoKey.currentState as dynamic)?.seekRelative(-10) : _prev();
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.select || key == LogicalKeyboardKey.enter) {
      current.isVideo ? (_videoKey.currentState as dynamic)?.togglePlay() : _toggleSlideshow();
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowUp) {
      setState(() => _intervalSec = _intervalSec >= 15 ? 3 : _intervalSec + 2);
      _restartTimer();
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowDown) {
      _toggleSlideshow();
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.contextMenu ||
        key == LogicalKeyboardKey.info ||
        key == LogicalKeyboardKey.keyC) {
      _shareCurrent();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.items[_index];
    return Scaffold(
      backgroundColor: Colors.black,
      body: Focus(
        autofocus: true,
        onKeyEvent: _handleKey,
        child: Stack(
          fit: StackFit.expand,
          children: [
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 450),
              child: item.isImage
                  ? Image.file(File(item.path), key: ValueKey(item.path), fit: BoxFit.contain)
                  : VideoPlayerBox(key: _videoKey, filePath: item.path, onVideoEnded: _slideshow ? _next : null),
            ),
            Positioned(
              top: 16,
              left: 20,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.black87, foregroundColor: const Color(0xFF00E676)),
                icon: const Icon(Icons.share, size: 18),
                label: const Text('Compartir / Abrir con'),
                onPressed: _shareCurrent,
              ),
            ),
            Positioned(
              top: 16,
              right: 20,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(8)),
                child: Text(
                  '${_index + 1}/${widget.items.length}  ${_slideshow ? "▶ Marco (${_intervalSec}s)" : "OK: Marco Digital"}',
                  style: const TextStyle(color: Colors.white70, fontSize: 13),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
