import 'dart:io';
import 'package:flutter/material.dart';
import '../models/media_item.dart';

class TvFocusCard extends StatefulWidget {
  final MediaItem item;
  final VoidCallback onSelect;
  final bool autofocus;

  const TvFocusCard({
    super.key,
    required this.item,
    required this.onSelect,
    this.autofocus = false,
  });

  @override
  State<TvFocusCard> createState() => _TvFocusCardState();
}

class _TvFocusCardState extends State<TvFocusCard> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    return Focus(
      autofocus: widget.autofocus,
      onFocusChange: (focused) => setState(() => _focused = focused),
      onKeyEvent: (node, event) {
        if (event.logicalKey.keyLabel == 'Select' ||
            event.logicalKey.keyLabel == 'Enter' ||
            event.logicalKey.keyLabel == 'Game Button A') {
          if (event.runtimeType.toString().contains('KeyDown')) {
            widget.onSelect();
            return KeyEventResult.handled;
          }
        }
        return KeyEventResult.ignored;
      },
      child: GestureDetector(
        onTap: widget.onSelect,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          transform: Matrix4.identity()..scale(_focused ? 1.05 : 1.0),
          transformAlignment: Alignment.center,
          decoration: BoxDecoration(
            color: const Color(0xFF1E1E1E),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: _focused ? const Color(0xFF00E676) : Colors.white12,
              width: _focused ? 3.5 : 1.0,
            ),
            boxShadow: _focused
                ? [BoxShadow(color: const Color(0xFF00E676).withOpacity(0.4), blurRadius: 12)]
                : [],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(9),
            child: Stack(
              fit: StackFit.expand,
              children: [
                _buildThumbnail(),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: Container(
                    color: Colors.black87,
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                    child: Text(
                      widget.item.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: _focused ? const Color(0xFF00E676) : Colors.white,
                        fontSize: 13,
                        fontWeight: _focused ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildThumbnail() {
    if (widget.item.isFolder) {
      return const Center(
        child: Icon(Icons.folder, size: 64, color: Color(0xFFFFCA28)),
      );
    }
    if (widget.item.isImage) {
      return Image.file(
        File(widget.item.path),
        fit: BoxFit.cover,
        cacheWidth: 320,
        errorBuilder: (_, __, ___) => const Icon(Icons.broken_image, size: 48, color: Colors.grey),
      );
    }
    return const Stack(
      alignment: Alignment.center,
      children: [
        Icon(Icons.movie, size: 60, color: Colors.blueAccent),
        Positioned(
          top: 8,
          right: 8,
          child: Icon(Icons.play_circle_fill, size: 28, color: Colors.white),
        ),
      ],
    );
  }
}
