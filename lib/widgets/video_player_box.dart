import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:video_player/video_player.dart';

class VideoPlayerBox extends StatefulWidget {
  final String filePath;
  final VoidCallback? onVideoEnded;

  const VideoPlayerBox({
    super.key,
    required this.filePath,
    this.onVideoEnded,
  });

  @override
  State<VideoPlayerBox> createState() => _VideoPlayerBoxState();
}

class _VideoPlayerBoxState extends State<VideoPlayerBox> {
  late VideoPlayerController _controller;
  bool _initialized = false;
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    _initPlayer();
  }

  Future<void> _initPlayer() async {
    _controller = VideoPlayerController.file(File(widget.filePath));
    try {
      await _controller.initialize();
      _controller.addListener(_onPlayerUpdate);
      await _controller.play();
      if (mounted) setState(() => _initialized = true);
    } catch (_) {
      if (mounted) setState(() => _hasError = true);
    }
  }

  void _onPlayerUpdate() {
    if (!_controller.value.isInitialized) return;
    if (_controller.value.position >= _controller.value.duration &&
        _controller.value.duration > Duration.zero) {
      widget.onVideoEnded?.call();
    }
  }

  @override
  void didUpdateWidget(covariant VideoPlayerBox oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.filePath != widget.filePath) {
      _controller.removeListener(_onPlayerUpdate);
      _controller.dispose();
      setState(() {
        _initialized = false;
        _hasError = false;
      });
      _initPlayer();
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_onPlayerUpdate);
    _controller.dispose();
    super.dispose();
  }

  void togglePlay() {
    if (!_initialized) return;
    setState(() {
      _controller.value.isPlaying ? _controller.pause() : _controller.play();
    });
  }

  void seekRelative(int seconds) {
    if (!_initialized) return;
    final target = _controller.value.position + Duration(seconds: seconds);
    _controller.seekTo(target);
  }

  @override
  Widget build(BuildContext context) {
    if (_hasError) {
      return const Center(
        child: Text('Formato de video no soportado', style: TextStyle(color: Colors.redAccent, fontSize: 18)),
      );
    }
    if (!_initialized) {
      return const Center(child: CircularProgressIndicator(color: Color(0xFF00E676)));
    }
    return Stack(
      alignment: Alignment.bottomCenter,
      children: [
        Center(
          child: AspectRatio(
            aspectRatio: _controller.value.aspectRatio,
            child: VideoPlayer(_controller),
          ),
        ),
        if (!_controller.value.isPlaying)
          const Center(
            child: CircleAvatar(
              radius: 36,
              backgroundColor: Colors.black54,
              child: Icon(Icons.pause, size: 42, color: Colors.white),
            ),
          ),
        VideoProgressIndicator(
          _controller,
          allowScrubbing: true,
          colors: const VideoProgressColors(playedColor: Color(0xFF00E676)),
        ),
      ],
    );
  }
}
