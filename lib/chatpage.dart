import 'dart:async';
import 'dart:convert';

import 'package:aizen/const.dart';
import 'package:aizen/list_page.dart';
import 'package:aizen/services/crypto_services.dart';
import 'package:aizen/services/key_publish.dart';
import 'package:aizen/src/generated/chat.pbgrpc.dart';

import 'package:flutter/material.dart';
import 'package:grpc/grpc.dart';
import 'package:http/http.dart' as http;

class ChatPage extends StatefulWidget {
  final int currentUserId;
  final int chatPartnerId;
  final String? chatPartnerName; // Optional username
  final ChatServiceClient chatService;

  const ChatPage({
    super.key,
    required this.currentUserId,
    required this.chatPartnerId,
    this.chatPartnerName,
    required this.chatService,
  });

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  late ClientChannel channel;
  late ChatServiceClient client;
  bool chatPartnerOnline = false;

  StreamController<ClientEvent>? _eventStreamController;
  StreamSubscription<ServerEvent>? _streamSubscription;
  Timer? _heartbeatTimer;

  final List<Message> messages = [];
  final TextEditingController messageController = TextEditingController();
  final ScrollController scrollController = ScrollController();

  String chatPartnerDisplayName = 'Loading...';
  bool isLoadingUserInfo = false;
  final _crypto = CryptoService(); // key mgmt + encrypt/decrypt
String? _peerPublicKeyB64;  
bool _hasPeerKey = false;
Timer? _keyPoller;

 @override
void initState() {
  super.initState();
  _crypto.ensureKeypair();
  publishMyPublicKey(widget.currentUserId);

  // name
  chatPartnerDisplayName =
      (widget.chatPartnerName != null && widget.chatPartnerName!.isNotEmpty)
          ? widget.chatPartnerName!
          : 'User ${widget.chatPartnerId}';

  client = widget.chatService;

  // Fetch partner info first (to get the key), then history, then stream
  _fetchChatPartnerInfo().then((_) async {
    await _fetchChatHistory();
    _startChatStream();
  });

  // Poll key only if still missing
  _keyPoller = Timer.periodic(const Duration(seconds: 10), (_) async {
    if (!_hasPeerKey) {
      print('🔄 Polling for peer key…');
      await _fetchChatPartnerInfo();
    }
  });
}



 //bool _hasPeerKey = false;

Future<void> _fetchChatPartnerInfo() async {
  print('📡 Fetching chat partner info for ID: ${widget.chatPartnerId}');
  if (mounted) setState(() => isLoadingUserInfo = true);

  try {
    final url = Uri.parse('$baseUrl/users/${widget.chatPartnerId}');
    final response = await http.get(url);
    if (response.statusCode == 200) {
      final userData = json.decode(response.body);
      final username = (userData['username'] as String?) ?? 'User ${widget.chatPartnerId}';
      final key = (userData['publicKey'] as String?)?.trim();

      if (mounted) {
        setState(() {
          chatPartnerDisplayName = username;
          _peerPublicKeyB64 = key;
          _hasPeerKey = key != null && key.isNotEmpty;
        });
      }

      if (_hasPeerKey) {
        await _crypto.persistPeerPublicKey(widget.chatPartnerId, key!); // ✅ persist
        print('🔑 Peer key present (len=${key!.length}).');
      } else {
        print('⚠️ Peer key missing/empty.');
      }
    } else {
      print('⚠️ /users/:id failed, falling back to /users list');
      await _fetchFromUsersList();
      if (mounted) setState(() => _hasPeerKey = false);
    }
  } catch (e) {
    print('❌ Error fetching user info: $e');
    if (mounted) setState(() => _hasPeerKey = false);
  } finally {
    if (mounted) setState(() => isLoadingUserInfo = false);
  }
}



  Future<void> _fetchChatHistory() async {
  final request = ReceiveMessagesRequest()..userId = widget.currentUserId;

  try {
    final stream = client.receiveMessages(request);
await for (final event in stream) {
  if (event.hasDateLabel()) {
    setState(() {
      messages.add(Message()
        ..content = '__date_label__'
        ..timestamp = event.dateLabel.date // store label in timestamp
        ..id = -1); // use ID -1 for date markers
    });
   } else if (event.hasMessage()) {
    final msg = event.message;

    final isBetweenPair =
      (msg.senderId == widget.currentUserId && msg.receiverId == widget.chatPartnerId) ||
      (msg.senderId == widget.chatPartnerId && msg.receiverId == widget.currentUserId);

    if (!isBetweenPair) continue;

    // Make sure we have peer key
    if (_peerPublicKeyB64 == null || _peerPublicKeyB64!.isEmpty) {
      await _fetchChatPartnerInfo();
    }

    // 🔐 Decrypt: content is "nonce.cipher.mac"
    String display = '[Encrypted]';
    try {
      display = await _crypto.unpackAndDecrypt(
        packed: msg.content,
        peerPublicKeyB64: _peerPublicKeyB64!,
      );
    } catch (e) {
      // keep [Encrypted] if it fails
      print('Decrypt (history) failed for ${msg.id}: $e');
    }

    final show = Message()
      ..id         = msg.id
      ..senderId   = msg.senderId
      ..receiverId = msg.receiverId
      ..timestamp  = msg.timestamp
      ..status     = msg.status
      ..content    = display;

    setState(() {
      final existingIndex = messages.indexWhere((m) => m.id == show.id);
      if (existingIndex == -1) {
        messages.add(show);
      }
    });
  }

}

    // Sort messages by timestamp
    setState(() {
  messages.sort((a, b) {
    // Keep date labels before actual messages for that date
    if (a.id == -1) return -1;
    if (b.id == -1) return 1;
    return DateTime.parse(a.timestamp)
        .compareTo(DateTime.parse(b.timestamp));
  });
});
_scrollToBottom();

_markMessagesAsRead();

  } catch (e) {
    print('Error fetching chat history: $e');
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Failed to load chat history: $e')),
    );
  }
}
Future<void> _markMessagesAsRead() async {
  final unreadMessages = messages.where((msg) =>
    msg.receiverId == widget.currentUserId &&
    msg.status != 'read'
  );

  for (final msg in unreadMessages) {
    try {
      await client.updateMessageStatus(UpdateStatusRequest()
        ..messageId = msg.id
        ..status = 'read'
      );
      print('✅ Marked message ${msg.id} as read');
    } catch (e) {
      print('❌ Failed to update status for message ${msg.id}: $e');
    }
  }
}


  Future<void> _fetchFromUsersList() async {
    try {
      final url = Uri.parse('$baseUrl/users');
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final List<dynamic> users = json.decode(response.body);
        final chatPartner = users.firstWhere(
          (user) => user['id'] == widget.chatPartnerId,
          orElse: () => null,
        );

        if (chatPartner != null) {
          setState(() {
            chatPartnerDisplayName = chatPartner['username'] ?? 'User ${widget.chatPartnerId}';
          });
        }
      }
    } catch (e) {
      print('Error fetching from users list: $e');
    }
  }

  void _startChatStream() {
    _eventStreamController = StreamController<ClientEvent>();

    // Start the gRPC bidirectional stream
    print('Starting chat stream for user ${widget.currentUserId}');
    final stream = client.chatStream(_eventStreamController!.stream);

    // Listen to incoming events (ServerEvent)
    _streamSubscription = stream.listen(
      (event)async {
        print('Received ServerEvent: $event');
       if (event.hasMessage()) {
  final m = event.message;
  print('Received message: id=${m.id}, content(len)=${m.content.length}, status=${m.status}');

  final isBetweenPair =
    (m.senderId == widget.chatPartnerId && m.receiverId == widget.currentUserId) ||
    (m.senderId == widget.currentUserId && m.receiverId == widget.chatPartnerId);

  if (!isBetweenPair) return;

  if (_peerPublicKeyB64 == null || _peerPublicKeyB64!.isEmpty) {
    await _fetchChatPartnerInfo();
  }

  // 🔐 Decrypt packed content "nonce.cipher.mac"
  String display = '[Encrypted]';
  try {
    display = await _crypto.unpackAndDecrypt(
      packed: m.content,
      peerPublicKeyB64: _peerPublicKeyB64!,
    );
  } catch (e) {
    print('Decrypt (live) failed for ${m.id}: $e');
  }

  final show = Message()
    ..id         = m.id
    ..senderId   = m.senderId
    ..receiverId = m.receiverId
    ..timestamp  = m.timestamp
    ..status     = m.status
    ..content    = display;

  setState(() {
    final existingIndex = messages.indexWhere((x) =>
      x.id == show.id ||
      (x.id == 0 &&
       x.senderId == show.senderId &&
       x.receiverId == show.receiverId));

    if (existingIndex != -1) {
      messages[existingIndex] = show;
    } else {
      messages.add(show);
    }
  });
  _scrollToBottom();
}
 else if (event.hasPresence()) {
          final presence = event.presence;
          print("Presence update: ${presence.users.map((u) => u.username).toList()}");
          final isOnline = presence.users.any((u) => u.id == widget.chatPartnerId);
          print("Chat partner ${widget.chatPartnerId} online? $isOnline");

          setState(() {
            chatPartnerOnline = isOnline;
          });
        }
      },
      onError: (error) {
        print('Stream error: $error');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Stream error: $error')),
        );
        _restartChatStream();
      },
      onDone: () {
        print('Chat stream closed');
        _restartChatStream();
      },
    );

    // Start sending heartbeats
    _sendHeartbeat();
    _heartbeatTimer = Timer.periodic(Duration(seconds: 5), (_) {
      _sendHeartbeat();
    });
  }

  void _sendHeartbeat() {
    if (_eventStreamController != null && !_eventStreamController!.isClosed) {
      final heartbeat = Heartbeat()
  ..userId = widget.currentUserId
  ..timestamp = DateTime.now().toUtc().toIso8601String()
  ..activeChatWith = widget.chatPartnerId;
print("Heartbeat sent: userId=${heartbeat.userId}, activeChatWith=${heartbeat.activeChatWith}");

final event = ClientEvent()..heartbeat = heartbeat;
_eventStreamController!.add(event);

      print("💓 Sent heartbeat for user ${widget.currentUserId} at ${heartbeat.timestamp}");
    }
  }

  void _restartChatStream() {
    print('Attempting to restart chat stream');
    _streamSubscription?.cancel();
    _heartbeatTimer?.cancel();
    _eventStreamController?.close();
    _startChatStream();
  }

  Future<void> _sendMessage() async {
  final text = messageController.text.trim();
  if (text.isEmpty) return;

  // Make sure we have the peer's public key
   if (!_hasPeerKey) {
    await _fetchChatPartnerInfo(); // one more try
    if (!_hasPeerKey) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Waiting for peer’s public key… ask them to open the app once.')),
      );
      return;
    }
  }

   // 🔐 Encrypt for peer (pack "nonce.cipher.mac" into content)
  String packed;
  String nonceB64;
  try {
    final payload = await _crypto.encryptForPeer(
      plaintext: text,
      peerPublicKeyB64: _peerPublicKeyB64!,
    );
    packed = payload.pack();     // "nonce.cipher.mac"
    nonceB64 = payload.nonceB64; // we also send nonce separately (redundant but OK)
  } catch (e) {

    print('Encryption failed: $e');
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Encryption failed: $e')),
    );
    return;
  }

  // ⛔ IMPORTANT: Your proto MUST have `string nonce = 2;` in SendMessageRequest.
  // If you haven’t added it yet, update the proto + regenerate stubs before using this.
  final sendMessageRequest = SendMessageRequest()
    ..senderId = widget.currentUserId
    ..receiverId = widget.chatPartnerId
    ..content    = packed        // 👈 packed content includes mac
    ..nonce      = nonceB64;  

  print('Sending (E2EE) to ${widget.chatPartnerId}: ${text.length} chars');

  try {
    await client.sendMessage(sendMessageRequest);

    // Optimistic local message (plaintext for your UI only)
    final localMessage = Message()
      ..senderId = widget.currentUserId
      ..receiverId = widget.chatPartnerId
      ..content = text                          // plaintext for UI only
      ..timestamp = DateTime.now().toUtc().toIso8601String()
      ..id = 0
      ..status = 'sent';

    setState(() => messages.add(localMessage));
    messageController.clear();
    _scrollToBottom();
  } catch (e) {
    print('SendMessage failed: $e');
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Failed to send message: $e')),
    );
  }
}


  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (scrollController.hasClients) {
        scrollController.animateTo(
          scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
       _markMessagesAsRead();
    });
  }

@override
void dispose() {
  // Send a "leaving chat" heartbeat to reset activeChatWith
  if (_eventStreamController != null && !_eventStreamController!.isClosed) {
    final heartbeat = Heartbeat()
      ..userId = widget.currentUserId
      ..timestamp = DateTime.now().toUtc().toIso8601String()
      ..activeChatWith = 0; // 👈 Reset active chat

    final event = ClientEvent()..heartbeat = heartbeat;
    _eventStreamController!.add(event);
    print('📤 Sent leave-chat heartbeat (activeChatWith = 0)');
  }

  _streamSubscription?.cancel();
  _heartbeatTimer?.cancel();
  _eventStreamController?.close();
  messageController.dispose();
  scrollController.dispose();
  _keyPoller?.cancel();
  super.dispose();
}


 Widget _buildMessage(Message message) {
  // Date label “message”
  if (message.id == -1 && message.content == '__date_label__') {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 14),
          decoration: BoxDecoration(
            color: Colors.grey[300],
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            message.timestamp, // e.g., "Today", "Yesterday", "August 5, 2025"
            style: const TextStyle(fontSize: 12, color: Colors.black87),
          ),
        ),
      ),
    );
  }

  final isSentByMe = message.senderId == widget.currentUserId;

  Icon statusIcon;
  if (isSentByMe) {
    if (message.status == 'read') {
      statusIcon = const Icon(Icons.done_all, size: 18, color: Colors.blue);
    } else if (message.status == 'delivered') {
      statusIcon = const Icon(Icons.done_all, size: 18, color: Colors.white);
    } else {
      statusIcon = const Icon(Icons.check, size: 18, color: Colors.white);
    }
  } else {
    statusIcon = const Icon(null);
  }

  return Align(
    alignment: isSentByMe ? Alignment.centerRight : Alignment.centerLeft,
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 12), // ✅ fixed
      constraints: BoxConstraints(
        maxWidth: MediaQuery.of(context).size.width * 0.75,
      ),
      decoration: BoxDecoration(
        gradient: isSentByMe
            ? LinearGradient(
                colors: [Colors.blueAccent, Colors.blue[600]!],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              )
            : null,
        color: isSentByMe ? null : Colors.grey[100],
        borderRadius: BorderRadius.only(
          topLeft: const Radius.circular(20),
          topRight: const Radius.circular(20),
          bottomLeft: Radius.circular(isSentByMe ? 20 : 4),
          bottomRight: Radius.circular(isSentByMe ? 4 : 20),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment:
            isSentByMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          Text(
            message.content,
            style: TextStyle(
              color: isSentByMe ? Colors.white : Colors.black87,
              fontSize: 16,
              height: 1.3,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                DateTime.tryParse(message.timestamp)
                        ?.toLocal()
                        .toString()
                        .substring(11, 16) ??
                    DateTime.now().toString().substring(11, 16),
                style: TextStyle(
                  color:
                      isSentByMe ? Colors.white.withOpacity(0.7) : Colors.grey[600],
                  fontSize: 11,
                ),
              ),
              if (isSentByMe) const SizedBox(width: 4),
              if (isSentByMe) statusIcon,
            ],
          ),
        ],
      ),
    ),
  );
}



  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.grey[800],
        title: Row(
          children: [
            // Avatar
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Theme.of(context).primaryColor,
                    Theme.of(context).primaryColor.withOpacity(0.7),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  chatPartnerDisplayName.isNotEmpty && !chatPartnerDisplayName.startsWith('User')
                      ? chatPartnerDisplayName[0].toUpperCase()
                      : '?',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            // Name and status
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      if (isLoadingUserInfo) ...[
                        SizedBox(
                          width: 12,
                          height: 12,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.grey[600],
                          ),
                        ),
                        const SizedBox(width: 8),
                      ],
                      Expanded(
                        child: Text(
                          chatPartnerDisplayName,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.grey[800],
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  Text(
                    chatPartnerOnline ? 'Online' : '',
                    style: TextStyle(
                      fontSize: 12,
                      color: chatPartnerOnline ? Colors.green[600] : Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) =>
                      UserSearchPage(currentUserId: widget.currentUserId,client: GrpcClient().chatService,),
                ),
              );
            },
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(
            height: 1,
            color: Colors.grey[200],
          ),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: messages.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.chat_bubble_outline,
                          size: 64,
                          color: Colors.grey[400],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No messages yet',
                          style: TextStyle(
                            fontSize: 18,
                            color: Colors.grey[600],
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Start the conversation with $chatPartnerDisplayName',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[500],
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    controller: scrollController,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    itemCount: messages.length,
                    itemBuilder: (context, index) => _buildMessage(messages[index]),
                  ),
          ),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: SafeArea(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(
                  children: [
                    Expanded(
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.grey[100],
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: TextField(
                          controller: messageController,
                          textInputAction: TextInputAction.send,
                          maxLines: null,
                          decoration: const InputDecoration(
                            hintText: 'Type a message...',
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 12,
                            ),
                          ),
                          onSubmitted: (_) => _sendMessage(),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Theme.of(context).primaryColor,
                            Theme.of(context).primaryColor.withOpacity(0.8),
                          ],
                        ),
                        shape: BoxShape.circle,
                      ),
                      child: IconButton(
                        icon: const Icon(Icons.send, color: Colors.white),
                        onPressed: _sendMessage,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}class GrpcClient {
  static final GrpcClient _instance = GrpcClient._internal();
  late ClientChannel channel;
  late ChatServiceClient chatService;

  factory GrpcClient() {
    return _instance;
  }

  GrpcClient._internal() {
    channel = ClientChannel(
       'advocase.app',
  port: 443,
      options: const ChannelOptions(credentials: ChannelCredentials.secure()),
    );
    chatService = ChatServiceClient(channel);
  }

  void dispose() {
    channel.terminate();
  }
}