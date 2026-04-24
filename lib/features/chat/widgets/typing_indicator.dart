import 'package:flutter/material.dart';

class TypingIndicator extends StatefulWidget {
  const TypingIndicator({super.key, required this.usernames});

  final List<String> usernames;

  @override
  State<TypingIndicator> createState() => _TypingIndicatorState();
}

class _TypingIndicatorState extends State<TypingIndicator>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.usernames.isEmpty) return const SizedBox.shrink();
    final label = widget.usernames.length == 1
        ? '${widget.usernames.first} is typing'
        : '${widget.usernames.join(', ')} are typing';
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Row(
        children: [
          _DotsAnimation(controller: _controller),
          const SizedBox(width: 8),
          Text(label, style: const TextStyle(fontSize: 12, fontStyle: FontStyle.italic)),
        ],
      ),
    );
  }
}

class _DotsAnimation extends AnimatedWidget {
  const _DotsAnimation({required AnimationController controller})
      : super(listenable: controller);

  @override
  Widget build(BuildContext context) {
    final t = (listenable as AnimationController).value;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(3, (i) {
        final opacity = (((t * 3 - i) % 1.0 + 1) % 1.0).clamp(0.2, 1.0);
        return Opacity(
          opacity: opacity,
          child: const Padding(
            padding: EdgeInsets.symmetric(horizontal: 1),
            child: CircleAvatar(radius: 3),
          ),
        );
      }),
    );
  }
}
