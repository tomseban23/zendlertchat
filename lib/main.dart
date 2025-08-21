import 'dart:async';
import 'dart:convert';

import 'package:aizen/chatpage.dart';  // Your ChatPage file (the one you provided)
import 'package:aizen/const.dart';
import 'package:aizen/root.dart';
import 'package:aizen/services/crypto_services.dart';
import 'package:aizen/session.dart';
import 'package:aizen/src/generated/chat.pbgrpc.dart'; // Your gRPC generated files
import 'package:flutter/material.dart';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:http/http.dart' as http;

/// Global navigator key for navigation outside widget context (used for notification taps)
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

// Flutter local notifications plugin instance
final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
    FlutterLocalNotificationsPlugin();

// Android notification channel
const AndroidNotificationChannel channel = AndroidNotificationChannel(
  'high_importance_channel', // id
  'High Importance Notifications', // name
  description: 'Used for important messages',
  importance: Importance.high,
);

// CryptoService instance for decrypting messages in notifications
final CryptoService _crypto = CryptoService();

/// Background message handler must be a top-level function
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  // Optionally, handle background decrypt and show notification
  // but typically you handle notifications in foreground or via platform channels
  print('📩 (BG) Message: ${message.data}');
}

/// Entry point
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();

  await AppSession.init();

  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

  await _initializeLocalNotifications();

  runApp(const MyApp());
}


/// Initialize flutter_local_notifications and create notification channel (Android)
Future<void> _initializeLocalNotifications() async {
  const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
  const settings = InitializationSettings(android: androidSettings);

  await flutterLocalNotificationsPlugin.initialize(
    settings,
    onDidReceiveNotificationResponse: (details) {
      _handleNotificationTap(details.payload);
    },
  );

  await flutterLocalNotificationsPlugin
      .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
      ?.createNotificationChannel(channel);
}

/// Handle notification taps from local notifications
void _handleNotificationTap(String? payload) async {
  if (payload == null) return;

  // 📌 Ensure session is restored
  await AppSession.ready;

  try {
    final data = payload.isNotEmpty
        ? Map<String, dynamic>.from(jsonDecode(payload))
        : {};

    final chatPartnerId = data['chatPartnerId'];
    final chatPartnerName = data['chatPartnerName'];

    if (chatPartnerId != null && AppSession.currentUserId != null) {
      navigatorKey.currentState?.push(
        MaterialPageRoute(
          builder: (_) => ChatPage(
            currentUserId: AppSession.currentUserId!,
            chatPartnerId: int.parse(chatPartnerId.toString()),
            chatPartnerName: chatPartnerName,
            chatService: GrpcClient().chatService,
          ),
        ),
      );
    } else {
      print("⚠️ Cannot open chat: session or partner missing.");
    }
  } catch (e) {
    print('Error handling notification tap: $e');
  }
}


class MyApp extends StatefulWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  @override
  void initState() {
    super.initState();
    _setupFirebaseMessaging();
    _setupNotificationHandlers();
  }

  Future<void> _setupFirebaseMessaging() async {
    NotificationSettings settings = await FirebaseMessaging.instance.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );
if (settings.authorizationStatus == AuthorizationStatus.authorized) {
  final token = await FirebaseMessaging.instance.getToken();
  final me = AppSession.currentUserId;
  if (token != null && me != null) {
    try {
      await http.post(
        Uri.parse('$baseUrl/register-token'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'userId': me, 'fcmToken': token}),
      );
      print('✅ FCM token registered');
    } catch (e) {
      print('⚠️ Failed to register FCM token: $e');
    }
  }
}
  }

  void _setupNotificationHandlers() {
 FirebaseMessaging.onMessage.listen((RemoteMessage message) async {
  final data = message.data;
  final partnerId = int.tryParse('${data['chatPartnerId'] ?? data['senderId'] ?? ''}');
  final packed = data['cipher'] ?? data['content']; // "nonce.cipher.mac"
  String? peerKey = data['peerPublicKey'];

  // 1) persistent cache
  if ((peerKey == null || peerKey.isEmpty) && partnerId != null) {
    peerKey = await _crypto.loadPeerPublicKey(partnerId);
  }

  // 2) network fallback
  if ((peerKey == null || peerKey.isEmpty) && partnerId != null) {
    try {
      final resp = await http.get(Uri.parse('$baseUrl/users/$partnerId'));
      if (resp.statusCode == 200) {
        final u = jsonDecode(resp.body);
        final k = (u['publicKey'] as String?)?.trim();
        if (k != null && k.isNotEmpty) {
          peerKey = k;
          await _crypto.persistPeerPublicKey(partnerId, k);
        }
      }
    } catch (_) {}
  }

  String body = '[Encrypted message]';
  if (packed != null && peerKey != null && peerKey.isNotEmpty) {
    try {
      body = await _crypto.unpackAndDecrypt(
        packed: packed,
        peerPublicKeyB64: peerKey,
      );
    } catch (e) {
      print('🔐 Decrypt failed: $e');
      body = '[Unable to decrypt]';
    }
  } else if (message.notification?.body != null) {
    body = message.notification!.body!;
  }

  final title = message.notification?.title
      ?? data['chatPartnerName']
      ?? 'New message';

  await flutterLocalNotificationsPlugin.show(
    message.hashCode,
    title,
    body,
    NotificationDetails(
      android: AndroidNotificationDetails(
        channel.id,
        channel.name,
        channelDescription: channel.description,
        icon: '@mipmap/ic_launcher',
      ),
    ),
    payload: jsonEncode({
      'chatPartnerId': data['chatPartnerId'] ?? data['senderId'],
      'chatPartnerName': data['chatPartnerName'],
    }),
  );
});

  FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) async {
  await AppSession.ready;
  _handleNotificationTapPayload(message.data);
});

FirebaseMessaging.instance.getInitialMessage().then((RemoteMessage? message) async {
  if (message != null) {
    await AppSession.ready;
    _handleNotificationTapPayload(message.data);
  }
});

}

 void _handleNotificationTapPayload(Map<String, dynamic> data) {
  WidgetsBinding.instance.addPostFrameCallback((_) {
    _openChatFromData(data);
  });
}

void _openChatFromData(Map<String, dynamic> data) {
  final me = AppSession.currentUserId; // ✅ REAL logged-in user
  final chatPartnerIdRaw = data['chatPartnerId'];
  if (me == null || chatPartnerIdRaw == null) {
    print('⚠️ Cannot open chat: session or partner missing.');
    return;
  }

  final chatPartnerId = int.parse('$chatPartnerIdRaw');
  final chatPartnerName = data['chatPartnerName'];

  navigatorKey.currentState?.push(
    MaterialPageRoute(
      builder: (_) => ChatPage(
        currentUserId: me,
        chatPartnerId: chatPartnerId,
        chatPartnerName: chatPartnerName,
        chatService: GrpcClient().chatService,
      ),
    ),
  );
}

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: navigatorKey,
      debugShowCheckedModeBanner: false,
      title: 'chat',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const RootPage(),  // Your app's root page
    );
  }
}