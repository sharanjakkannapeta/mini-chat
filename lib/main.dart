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

// Translation dictionary
const Map<String, String> translations = {
  'hello': 'హలో',
  'hi': 'హాయ్',
  'hii': 'హాయ్',
  'how are you?': 'మీరు ఎలా ఉన్నారు?',
  'how are you': 'మీరు ఎలా ఉన్నారు?',
  'good morning': 'శుభోదయం',
  'good night': 'శుభరాత్రి',
  'thank you': 'ధన్యవాదాలు',
  'i am fine': 'నేను బాగున్నాను',
  'i am happy': 'నేను సంతోషంగా ఉన్నాను',
  'yes': 'అవును',
  'no': 'కాదు',
  'welcome': 'స్వాగతం',
  'where are you?': 'మీరు ఎక్కడ ఉన్నారు?',
  'what are you doing?': 'మీరు ఏమి చేస్తున్నారు?',
  'i love you': 'నేను నిన్ను ప్రేమిస్తున్నాను',
  'see you tomorrow': 'రేపు కలుద్దాం',
};

// Message model
class Message {
  final String sender;
  final String english;
  final String telugu;
  final DateTime time;
  bool translated;

  Message({
    required this.sender,
    required this.english,
    required this.telugu,
    this.translated = false,
  }) : time = DateTime.now();
}

// Chat screen
class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController inputController =
      TextEditingController();

  final ScrollController scrollController =
      ScrollController();

  final List<Message> messages = [
    Message(
      sender: 'Ravi',
      english: 'Hello',
      telugu: 'హలో',
    ),
    Message(
      sender: 'Ravi',
      english: 'How are you?',
      telugu: 'మీరు ఎలా ఉన్నారు?',
    ),
  ];

  void sendMessage() {
    final String text = inputController.text.trim();

    if (text.isEmpty) {
      return;
    }

    final String key = text.toLowerCase();

    final String translatedText =
        translations[key] ?? 'Translation not available';

    setState(() {
      messages.add(
        Message(
          sender: 'Me',
          english: text,
          telugu: translatedText,
        ),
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
        backgroundColor: Colors.teal,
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
                    onTranslate: () {
                      translateMessage(index);
                    },
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: inputController,
                      decoration: const InputDecoration(
                        hintText: 'Type a message...',
                        border: OutlineInputBorder(),
                      ),
                      onSubmitted: (_) => sendMessage(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: sendMessage,
                    child: const Text('Send'),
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

// Chat bubble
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
    final bool isMe = message.sender == 'Me';

    return Align(
      alignment: isMe
          ? Alignment.centerRight
          : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 6),
        padding: const EdgeInsets.all(12),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.75,
        ),
        decoration: BoxDecoration(
          color: isMe
              ? Colors.teal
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
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              message.translated
                  ? message.telugu
                  : message.english,
              style: const TextStyle(
                fontSize: 18,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${message.time.hour}:${message.time.minute.toString().padLeft(2, '0')}',
              style: const TextStyle(
                fontSize: 12,
                color: Colors.white70,
              ),
            ),
            TextButton.icon(
              onPressed: onTranslate,
              icon: const Icon(
                Icons.translate,
                color: Colors.white,
              ),
              label: Text(
                message.translated
                    ? 'Show English'
                    : 'Translate',
                style: const TextStyle(
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}