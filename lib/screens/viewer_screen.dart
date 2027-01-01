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
