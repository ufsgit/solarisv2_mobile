import 'dart:async';

import 'package:flutter/material.dart';

/// Displays one enquiry item at a time and cycles through multiple selections
/// with a left-to-right scrolling transition.
class ScrollingEnquiryText extends StatefulWidget {
  const ScrollingEnquiryText({
    super.key,
    required this.items,
    required this.placeholder,
    required this.style,
  });

  final List<String> items;
  final String placeholder;
  final TextStyle style;

  @override
  State<ScrollingEnquiryText> createState() => _ScrollingEnquiryTextState();
}

class _ScrollingEnquiryTextState extends State<ScrollingEnquiryText> {
  Timer? _timer;
  int _index = 0;

  @override
  void initState() {
    super.initState();
    _syncTimer();
  }

  @override
  void didUpdateWidget(covariant ScrollingEnquiryText oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.items.join(',') != widget.items.join(',')) {
      _index = 0;
      _syncTimer();
    }
  }

  void _syncTimer() {
    _timer?.cancel();
    _timer = null;
    if (widget.items.length > 1) {
      _timer = Timer.periodic(const Duration(milliseconds: 2200), (_) {
        if (!mounted) return;
        setState(() {
          _index = (_index + 1) % widget.items.length;
        });
      });
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.items.isEmpty) {
      return Text(
        widget.placeholder,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: widget.style,
      );
    }

    if (widget.items.length == 1) {
      return Text(
        widget.items.first,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: widget.style,
      );
    }

    final currentText = widget.items[_index % widget.items.length];

    return ClipRect(
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 420),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        transitionBuilder: (child, animation) {
          final isIncoming = child.key == ValueKey(_index);
          final offset = isIncoming
              ? Tween<Offset>(
                  begin: const Offset(-1.0, 0),
                  end: Offset.zero,
                ).animate(animation)
              : Tween<Offset>(
                  begin: const Offset(1.0, 0),
                  end: Offset.zero,
                ).animate(animation);
          return SlideTransition(
            position: offset,
            child: FadeTransition(opacity: animation, child: child),
          );
        },
        child: Text(
          currentText,
          key: ValueKey(_index),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: widget.style,
        ),
      ),
    );
  }
}
