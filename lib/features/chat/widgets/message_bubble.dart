import 'package:appmsgr_flutter/appmsgr_flutter.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timeago/timeago.dart' as timeago;

import '../../../providers/appmsgr_client.dart';

class MessageBubble extends ConsumerStatefulWidget {
  const MessageBubble({super.key, required this.message, required this.isOwn});

  final Message message;
  final bool isOwn;

  @override
  ConsumerState<MessageBubble> createState() => _MessageBubbleState();
}

class _MessageBubbleState extends ConsumerState<MessageBubble> {
  String? _translatedText;
  bool _showTranslated = false;
  bool _translating = false;

  Future<void> _translate() async {
    if (_translatedText != null) {
      setState(() => _showTranslated = !_showTranslated);
      return;
    }
    setState(() => _translating = true);
    try {
      final client = ref.read(appMsgrClientProvider);
      final locale = Localizations.localeOf(context).languageCode;
      final result = await client.translations.translate(
        messageId: widget.message.id,
        targetLanguage: locale,
      );
      setState(() {
        _translatedText = result.translatedText;
        _showTranslated = true;
      });
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Translation unavailable')),
        );
      }
    } finally {
      if (mounted) setState(() => _translating = false);
    }
  }

  Future<void> _addReaction(String emoji) async {
    final client = ref.read(appMsgrClientProvider);
    await client.reactions.addReaction(messageId: widget.message.id, emoji: emoji);
  }

  void _showReactionPicker() {
    showModalBottomSheet<void>(
      context: context,
      builder: (_) => Padding(
        padding: const EdgeInsets.all(16),
        child: Wrap(
          spacing: 8,
          children: ['👍', '❤️', '😂', '😮', '😢', '🎉'].map((e) {
            return GestureDetector(
              onTap: () {
                Navigator.pop(context);
                _addReaction(e);
              },
              child: Text(e, style: const TextStyle(fontSize: 32)),
            );
          }).toList(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final displayText = _showTranslated && _translatedText != null
        ? _translatedText!
        : widget.message.content;

    return Align(
      alignment: widget.isOwn ? Alignment.centerRight : Alignment.centerLeft,
      child: GestureDetector(
        onLongPress: _showReactionPicker,
        child: Container(
          margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.72),
          decoration: BoxDecoration(
            color: widget.isOwn ? colors.primaryContainer : colors.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (!widget.isOwn)
                Text(
                  widget.message.playerUsername ?? 'Unknown',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: colors.primary,
                  ),
                ),
              Text(displayText ?? '', style: const TextStyle(fontSize: 15)),
              const SizedBox(height: 4),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    timeago.format(widget.message.createdAt),
                    style: TextStyle(fontSize: 10, color: colors.onSurfaceVariant),
                  ),
                  const SizedBox(width: 8),
                  if (_translating)
                    const SizedBox(
                      width: 12,
                      height: 12,
                      child: CircularProgressIndicator(strokeWidth: 1.5),
                    )
                  else
                    GestureDetector(
                      onTap: _translate,
                      child: Text(
                        _showTranslated ? '↩ Original' : 'Translate',
                        style: TextStyle(
                          fontSize: 10,
                          color: colors.primary,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
