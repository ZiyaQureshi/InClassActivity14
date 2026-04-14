import 'package:flutter/material.dart';
import 'fcm_service.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final FCMService _fcmService = FCMService();

  String statusText = 'Waiting for a cloud message';
  String imagePath = 'assets/images/default.png';
  String handlerUsed = 'None';
  String tokenText = 'Fetching token...';

  @override
  void initState() {
    super.initState();
    _setupFCM();
  }

  Future<void> _setupFCM() async {
    // 🔗 Initialize FCM service
    await _fcmService.initialize(
      onData: (RemoteMessage message, String source) {
        final asset = message.data['asset'] ?? 'default';
        final title = message.notification?.title ?? 'Message received';

        setState(() {
          statusText = title;
          imagePath = 'assets/images/$asset.png';
          handlerUsed = source;
        });
      },
    );

    // 🔑 Get token
    final token = await _fcmService.getToken();

    setState(() {
      tokenText = token ?? 'No token found';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('FCM Demo'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const SizedBox(height: 10),

            // 🔤 Status Text
            Text(
              statusText,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 20),

            // 🖼️ Image from payload
            Expanded(
              child: Image.asset(
                imagePath,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) {
                  return const Text('Image not found');
                },
              ),
            ),

            const SizedBox(height: 20),

            // ⚙️ Which handler was used
            Text(
              'Handler: $handlerUsed',
              style: const TextStyle(fontSize: 16),
            ),

            const SizedBox(height: 10),

            // 🔑 Token display
            const Text(
              'Device Token:',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 5),

            SelectableText(
              tokenText,
              style: const TextStyle(fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}