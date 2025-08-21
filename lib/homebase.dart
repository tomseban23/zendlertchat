import 'dart:convert';

import 'package:aizen/const.dart';
import 'package:aizen/home.dart';
import 'package:aizen/list_page.dart';
import 'package:aizen/services/crypto_services.dart';
import 'package:aizen/services/key_publish.dart';
import 'package:aizen/src/generated/chat.pbgrpc.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

import 'package:flutter/material.dart';
import 'package:grpc/grpc.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class HomeContentPage extends StatefulWidget {
  @override
  _HomeContentPageState createState() => _HomeContentPageState();
}

class _HomeContentPageState extends State<HomeContentPage> {
  int _currentIndex = 0;
  int? _userId;
  String? _username;

  final List<Widget> _pages = [];

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  // Future<void> _loadUserData() async {
  //   SharedPreferences prefs = await SharedPreferences.getInstance();

  //   final channel = ClientChannel(
  //     '192.168.1.86', // replace with your backend IP/host
  //     port: 80,
  //     options: const ChannelOptions(credentials: ChannelCredentials.insecure()),
  //   );

  //   final chatServiceClient = ChatServiceClient(channel);

  //   setState(() {
  //     _userId = prefs.getInt('userId');
  //     _username = prefs.getString('username');

  //     _pages.clear();
  //     _pages.add(HomePage(userId: _userId, username: _username));
  //     _pages.add(UserSearchPage(
  //       currentUserId: _userId!,
  //       client: chatServiceClient,
  //     ));
  //   });
  // }

  Future<void> _loadUserData() async {
  SharedPreferences prefs = await SharedPreferences.getInstance();

  final userId = prefs.getInt('userId');
  final username = prefs.getString('username');

  if (userId == null) {
    // TODO: redirect to login if needed
    return;
  }

  // 🔐 Ensure we have a keypair on this device
  await CryptoService().ensureKeypair();

  // 📤 Publish (or re-publish) our public key to the backend
  // This is idempotent/safe to call on app start.
  try {
    await publishMyPublicKey(userId);
    debugPrint('✅ Public key published for $userId from HomeContentPage');
  } catch (e) {
    debugPrint('❌ Failed to publish public key: $e');
  }

  // 🔔 Get FCM Token and send to backend (your existing logic)
  final fcmToken = await FirebaseMessaging.instance.getToken();
  if (fcmToken != null) {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/register-token'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'userId': userId, 'fcmToken': fcmToken}),
      );
      if (response.statusCode == 200) {
        debugPrint('📨 FCM token sent successfully');
      } else {
        debugPrint('⚠️ Failed to send FCM token: ${response.statusCode}');
      }
    } catch (e) {
      debugPrint('❌ Error sending FCM token: $e');
    }
  }

  // gRPC client
  final channel = ClientChannel(
    'advocase.app',
  port: 443,
    options: const ChannelOptions(credentials: ChannelCredentials.secure()),
  );
  final chatServiceClient = ChatServiceClient(channel);

  // Build pages
  setState(() {
    _userId = userId;
    _username = username;

    _pages
      ..clear()
      ..add(HomePage(userId: _userId, username: _username))
      ..add(UserSearchPage(
        currentUserId: _userId!,
        client: chatServiceClient,
      ));
  });
}


  @override
  Widget build(BuildContext context) {
    if (_pages.isEmpty) {
      return Scaffold(
        backgroundColor: const Color(0xFFF8F9FE),
        body: const Center(
          child: CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF6C63FF)),
          ),
        ),
      );
    }

    return Scaffold(
      body: _pages[_currentIndex],
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 20,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
          ),
          child: BottomNavigationBar(
            currentIndex: _currentIndex,
            onTap: (index) {
              setState(() => _currentIndex = index);
            },
            type: BottomNavigationBarType.fixed,
            backgroundColor: Colors.white,
            selectedItemColor: const Color(0xFF6C63FF),
            unselectedItemColor: Colors.grey[600],
            selectedFontSize: 14,
            unselectedFontSize: 12,
            iconSize: 28,
            elevation: 0,
            selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w600),
            unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.w500),
            items: [
              BottomNavigationBarItem(
                icon: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: _currentIndex == 0 
                        ? const Color(0xFF6C63FF).withOpacity(0.1) 
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.home_rounded,
                    color: _currentIndex == 0 
                        ? const Color(0xFF6C63FF) 
                        : Colors.grey[600],
                  ),
                ),
                label: 'Home',
              ),
              BottomNavigationBarItem(
                icon: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: _currentIndex == 1 
                        ? const Color(0xFF6C63FF).withOpacity(0.1) 
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.search_rounded,
                    color: _currentIndex == 1 
                        ? const Color(0xFF6C63FF) 
                        : Colors.grey[600],
                  ),
                ),
                label: 'Search',
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Alternative Floating Bottom Nav (if you want to try this instead)
class HomeContentPageWithFloatingNav extends StatefulWidget {
  @override
  _HomeContentPageWithFloatingNavState createState() => _HomeContentPageWithFloatingNavState();
}

class _HomeContentPageWithFloatingNavState extends State<HomeContentPageWithFloatingNav> {
  int _currentIndex = 0;
  int? _userId;
  String? _username;

  final List<Widget> _pages = [];

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    final channel = ClientChannel(
       'advocase.app',
  port: 443,
      options: const ChannelOptions(credentials: ChannelCredentials.secure()),
    );

    final chatServiceClient = ChatServiceClient(channel);

    setState(() {
      _userId = prefs.getInt('userId');
      _username = prefs.getString('username');

      _pages.clear();
      _pages.add(HomePage(userId: _userId, username: _username));
      _pages.add(UserSearchPage(
        currentUserId: _userId!,
        client: chatServiceClient,
      ));
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_pages.isEmpty) {
      return Scaffold(
        backgroundColor: const Color(0xFFF8F9FE),
        body: const Center(
          child: CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF6C63FF)),
          ),
        ),
      );
    }

    return Scaffold(
      body: _pages[_currentIndex],
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: Container(
        height: 80,
        child: Stack(
          children: [
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Container(
                height: 60,
                margin: const EdgeInsets.symmetric(horizontal: 20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(30),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 10,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildFloatingNavItem(0, Icons.home_rounded, 'Home'),
                    _buildFloatingNavItem(1, Icons.search_rounded, 'Search'),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFloatingNavItem(int index, IconData icon, String label) {
    bool isActive = _currentIndex == index;
    return GestureDetector(
      onTap: () {
        setState(() => _currentIndex = index);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        decoration: BoxDecoration(
          color: isActive ? const Color(0xFF6C63FF) : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: isActive ? Colors.white : Colors.grey[600],
              size: 24,
            ),
            if (isActive) ...[
              const SizedBox(width: 8),
              Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// class HomePage extends StatelessWidget {
//   final int? userId;
//   final String? username;

//   const HomePage({Key? key, this.userId, this.username}) : super(key: key);

//   @override
//   Widget build(BuildContext context) {
//     return Center(
//       child: Text('Welcome $username to the Home Page!'),
//     );
//   }
// }


