// File: lib/screens/ChatScreen.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/app_bloc.dart';
import '../bloc/app_state.dart';
import '../bloc/app_event.dart';

class ChatScreen extends StatelessWidget {
  final int tourId;

  const ChatScreen({required this.tourId, Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final TextEditingController _controller = TextEditingController();

    // Dispatch FetchChatGroupEvent when screen is built
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AppBloc>().add(FetchChatGroupEvent(tourId));
    });

    return BlocProvider.value(
      value: context.read<AppBloc>(),
      child: Scaffold(
        appBar: AppBar(
          title: BlocBuilder<AppBloc, AppState>(
            builder: (context, state) {
              if (state is ChatLoaded) {
                return Text(state.chatGroup.groupName);
              }
              return Text('Nhóm chat Tour $tourId');
            },
          ),
        ),
        body: Column(
          children: [
            Expanded(
              child: BlocBuilder<AppBloc, AppState>(
                builder: (context, state) {
                  if (state is ChatLoading) {
                    return const Center(child: CircularProgressIndicator());
                  } else if (state is ChatLoaded) {
                    return ListView.builder(
                      itemCount: state.messages.length,
                      itemBuilder: (context, index) {
                        final message = state.messages[index];
                        final isCurrentUser = message.senderId ==
                            (state is AuthAuthenticated ? (state as AuthAuthenticated).userId : null);
                        final sender = state.chatGroup.members.firstWhere(
                              (m) => m['nguoi_dung_id'] == message.senderId,
                          orElse: () => {'ho_ten': 'Unknown'},
                        );
                        return ListTile(
                          title: Text(
                            message.content,
                            style: TextStyle(
                              color: message.isNotification ? Colors.blue : Colors.black,
                              fontWeight: message.isNotification ? FontWeight.bold : FontWeight.normal,
                            ),
                          ),
                          subtitle: Text(
                            'Từ: ${sender['ho_ten']} - ${message.thoiGianGui}',
                          ),
                          trailing: isCurrentUser ? const Icon(Icons.person) : null,
                        );
                      },
                    );
                  } else if (state is ChatError) {
                    return Center(child: Text('Lỗi: ${state.message}'));
                  }
                  return const Center(child: Text('Chưa có tin nhắn'));
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      decoration: const InputDecoration(hintText: 'Nhập tin nhắn...'),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.send),
                    onPressed: () {
                      final bloc = context.read<AppBloc>();
                      if (bloc.state is ChatLoaded) {
                        final groupId = (bloc.state as ChatLoaded).chatGroup.groupId;
                        bloc.add(SendMessageEvent(
                          groupId: groupId,
                          content: _controller.text,
                          isNotification: false,
                          tourId: tourId,
                        ));
                        _controller.clear();
                      }
                    },
                  ),
                  BlocBuilder<AppBloc, AppState>(
                    builder: (context, state) {
                      if (state is AuthAuthenticated && state.vai_tro == 'HuongDanVien') {
                        final bloc = context.read<AppBloc>();
                        if (bloc.state is ChatLoaded) {
                          final groupId = (bloc.state as ChatLoaded).chatGroup.groupId;
                          return IconButton(
                            icon: const Icon(Icons.notification_add),
                            onPressed: () {
                              bloc.add(SendMessageEvent(
                                groupId: groupId,
                                content: _controller.text,
                                isNotification: true,
                                tourId: tourId,
                              ));
                              _controller.clear();
                            },
                          );
                        }
                      }
                      return const SizedBox.shrink();
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}