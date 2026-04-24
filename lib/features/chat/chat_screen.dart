import 'package:appmsgr_flutter/appmsgr_flutter.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/appmsgr_client.dart';
import '../../shared/widgets/error_view.dart';
import 'chat_provider.dart';
import 'widgets/message_bubble.dart';
import 'widgets/typing_indicator.dart';

// Demo player identity — in a real app, use the authenticated user.
const _demoPlayerId = 'demo-player';
const _demoUsername = 'DemoUser';

class ChatScreen extends ConsumerStatefulWidget {
  const ChatScreen({super.key});

  @override
  ConsumerState<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends ConsumerState<ChatScreen> {
  final _controller = TextEditingController();
  final _scrollController = ScrollController();
  final List<Message> _messages = [];
  bool _initialized = false;

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<void> _send(String channelId) async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    _controller.clear();
    final client = ref.read(appMsgrClientProvider);
    await client.messages.sendMessage(
      channelId: channelId,
      content: text,
      playerId: _demoPlayerId,
      playerUsername: _demoUsername,
    );
  }

  @override
  Widget build(BuildContext context) {
    final channelAsync = ref.watch(worldChannelIdProvider);

    return channelAsync.when(
      loading: () => const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (e, _) => Scaffold(body: ErrorView(error: e)),
      data: (channelId) => _buildChat(channelId),
    );
  }

  Widget _buildChat(String channelId) {
    // Load history once
    final historyAsync = ref.watch(messageHistoryProvider(channelId));
    if (!_initialized) {
      historyAsync.whenData((msgs) {
        if (!_initialized) {
          setState(() {
            _messages.addAll(msgs);
            _initialized = true;
          });
          _scrollToBottom();
        }
      });
    }

    // Stream new messages
    ref.listen(messageStreamProvider(channelId), (_, next) {
      next.whenData((msg) {
        setState(() => _messages.add(msg));
        _scrollToBottom();
      });
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text('World Chat'),
        centerTitle: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline),
            tooltip: 'Step 1: Real-time chat',
            onPressed: () => _showStepInfo(context),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: historyAsync.isLoading && _messages.isEmpty
                ? const Center(child: CircularProgressIndicator())
                : ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    itemCount: _messages.length,
                    itemBuilder: (_, i) {
                      final msg = _messages[i];
                      return MessageBubble(
                        message: msg,
                        isOwn: msg.playerId == _demoPlayerId,
                      );
                    },
                  ),
          ),
          // Typing indicator placeholder — Socket.IO typing events
          // are not yet wrapped in the SDK. Polling approach shown in README.
          const TypingIndicator(usernames: []),
          _InputBar(onSend: () => _send(channelId)),
        ],
      ),
    );
  }

  void _showStepInfo(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Step 1: Real-time Chat'),
        content: const Text(
          'Messages are sent via REST and delivered in real-time via '
          'GraphQL WebSocket subscriptions (client.graphql.subscribeToMessages).\n\n'
          'Long-press any message to react with an emoji.',
        ),
        actions: [TextButton(onPressed: Navigator.of(context).pop, child: const Text('Got it'))],
      ),
    );
  }
}

class _InputBar extends StatelessWidget {
  const _InputBar({required this.onSend});

  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    // Grab the controller from the parent — use a key approach for simplicity.
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
        child: _InputBarContent(onSend: onSend),
      ),
    );
  }
}

class _InputBarContent extends StatefulWidget {
  const _InputBarContent({required this.onSend});
  final VoidCallback onSend;

  @override
  State<_InputBarContent> createState() => _InputBarContentState();
}

class _InputBarContentState extends State<_InputBarContent> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: _controller,
            decoration: InputDecoration(
              hintText: 'Send a message...',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(24)),
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              isDense: true,
            ),
            onSubmitted: (_) => widget.onSend(),
            textInputAction: TextInputAction.send,
          ),
        ),
        const SizedBox(width: 8),
        IconButton.filled(
          icon: const Icon(Icons.send),
          onPressed: widget.onSend,
        ),
      ],
    );
  }
}
