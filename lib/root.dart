import 'package:aizen/homebase.dart';
import 'package:aizen/list_page.dart';
import 'package:aizen/login.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';


class RootPage extends StatefulWidget {
  const RootPage({Key? key}) : super(key: key);

  @override
  _RootPageState createState() => _RootPageState();
}

class _RootPageState extends State<RootPage> {
  bool _isLoading = true;
  int? _userId;

  @override
  void initState() {
    super.initState();
    _checkLoginStatus();
  }

  Future<void> _checkLoginStatus() async {
    final prefs = await SharedPreferences.getInstance();
    final int? storedUserId = prefs.getInt('userId');
    setState(() {
      _userId = storedUserId;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    } else {
      if (_userId != null && _userId! > 0) {
        // User ID found, navigate to home
        return HomeContentPage();
      } else {
        // No user ID: Go to Login
        return const LoginPage();
      }
    }
  }
}
