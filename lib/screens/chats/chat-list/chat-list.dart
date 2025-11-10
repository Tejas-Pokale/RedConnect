import 'package:flutter/material.dart';
import 'package:stream_chat_flutter/stream_chat_flutter.dart';
import 'package:redconnect/services/stream-service.dart';
import 'package:redconnect/screens/chats/chat-screen/chat.dart';

class ChatListScreen extends StatelessWidget {
  const ChatListScreen({super.key});

  // 1. Change the return type to Future<User?>
  Future<User?> _ensureConnected() async {
    if (StreamService.client.state.currentUser == null) {
      await StreamService.connectUser(); // safe async reconnect
    }
    // 2. Return the user object itself (it might still be null if connection failed)
    return StreamService.client.state.currentUser;
  }

  @override
  Widget build(BuildContext context) {
    // 3. Update the FutureBuilder's generic type
    return FutureBuilder<User?>(
      future: _ensureConnected(),
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        // 4. Get the user from snapshot.data, NOT the service directly
        final me = snapshot.data;

        // 5. Add a proper null check and show an error/retry UI
        if (me == null) {
          return const Scaffold(
            body: Center(
              child: Text('Error: Could not connect user.'),
            ),
          );
        }

        // 6. If we're here, 'me' is a valid, non-null User.
        //    No '!' operator is needed.
        final controller = StreamChannelListController(
          client: StreamService.client,
          filter: Filter.in_('members', [me.id]), // <-- Safe to use me.id
          channelStateSort: const [SortOption('last_message_at')],
        );

        return Scaffold(
          appBar: AppBar(title: const Text('Chats')),
          body: StreamChannelListView(
            controller: controller,
            onChannelTap: (channel) async {
              await channel.watch();
              if (!context.mounted) return;
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => StreamChannel(
                    channel: channel,
                    child: const ChatScreen(),
                  ),
                ),
              );
            },
            emptyBuilder: (_) => const Center(child: Text('No chats yet')),
          ),
        );
      },
    );
  }
}