import 'package:flutter/material.dart';

void main() {
  runApp(const MiniChatApp());
}

class MiniChatApp extends StatelessWidget {
  const MiniChatApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Mini Chat',
      theme: ThemeData.dark(),
      home: const ChatScreen(),
    );
  }
}

// Message model
class Message {
  final String sender;
  final String english;
  final String telugu;
  final DateTime time;
  bool translated = false;

  Message({
    required this.sender,
    required this.english,
    this.telugu = '',
  }) : time = DateTime.now();
}

// Main screen
class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final inputController = TextEditingController();
  final scrollController = ScrollController();

  final List<Message> messages = [
    Message(
      sender: 'Ravi',
      english: 'Good morning!',
      telugu: 'శుభోదయం!',
    ),
    Message(
      sender: 'Me',
      english: 'How are you?',
      telugu: 'మీరు ఎలా ఉన్నారు?',
    ),
    Message(
      sender: 'Ravi',
      english: 'I am fine, thank you.',
      telugu: 'నేను బాగున్నాను, ధన్యవాదాలు.',
    ),
    Message(
      sender: 'Ravi',
      english: 'Are you coming to the meeting?',
      telugu: 'మీరు సమావేశానికి వస్తున్నారా?',
    ),
    Message(
      sender: 'Me',
      english: 'Yes, I will be there at 10.',
      telugu: 'అవును, నేను 10 గంటలకు అక్కడ ఉంటాను.',
    ),
  ];

  void sendMessage() {
    final message = inputController.text.trim();

    if (message.isEmpty) return;

    setState(() {
      messages.add(
        Message(sender: 'Me', english: message),
      );
    });

    inputController.clear();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (scrollController.hasClients) {
        scrollController.animateTo(
          scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void translateMessage(int index) {
    if (messages[index].telugu.isEmpty) return;

    setState(() {
      messages[index].translated =
          !messages[index].translated;
    });
  }

  @override
  void dispose() {
    inputController.dispose();
    scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mini Chat'),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView.builder(
                controller: scrollController,
                padding: const EdgeInsets.all(12),
                itemCount: messages.length,
                itemBuilder: (context, index) {
                  return ChatBubble(
                    message: messages[index],
                    onTranslate: () =>
                        translateMessage(index),
                  );
                },
              ),
            ),
            ChatInput(
              controller: inputController,
              onSend: sendMessage,
            ),
          ],
        ),
      ),
    );
  }
}

// Chat bubble widget
class ChatBubble extends StatelessWidget {
  final Message message;
  final VoidCallback onTranslate;

  const ChatBubble({
    super.key,
    required this.message,
    required this.onTranslate,
  });

  @override
  Widget build(BuildContext context) {
    final isMe = message.sender == 'Me';

    final time =
        '${message.time.hour.toString().padLeft(2, '0')}:'
        '${message.time.minute.toString().padLeft(2, '0')}';

    return Align(
      alignment: isMe
          ? Alignment.centerRight
          : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(
          maxWidth:
              MediaQuery.of(context).size.width * 0.75,
        ),
        margin: const EdgeInsets.symmetric(vertical: 5),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isMe
              ? Colors.teal.shade700
              : Colors.grey.shade800,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              message.sender,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              message.translated
                  ? message.telugu
                  : message.english,
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 5),
            Text(
              time,
              style: const TextStyle(
                fontSize: 11,
                color: Colors.white70,
              ),
            ),
            if (message.telugu.isNotEmpty)
              TextButton(
                onPressed: onTranslate,
                child: Text(
                  message.translated
                      ? 'Show English'
                      : 'Translate',
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// Input widget
class ChatInput extends StatelessWidget {
  final TextEditingController controller;
  final VoidCallback onSend;

  const ChatInput({
    super.key,
    required this.controller,
    required this.onSend,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: controller,
              decoration: const InputDecoration(
                hintText: 'Type a message...',
                border: OutlineInputBorder(),
              ),
              onSubmitted: (_) => onSend(),
            ),
          ),
          const SizedBox(width: 8),
          ElevatedButton(
            onPressed: onSend,
            child: const Text('Send'),
          ),
        ],
      ),
    );
  }
}