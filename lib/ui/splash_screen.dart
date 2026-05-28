import 'package:flutter/material.dart';
import 'package:flutter_application_1/ui/home_screen.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:go_router/go_router.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  @override
  void initState() {
    super.initState();
    _navigationToNext();
  }

  void _navigationToNext() async {
    final storage = const FlutterSecureStorage();

    await Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        context.go('/main_navigation_container');
      }
    });
  }

  //TODO: add some json for splash from web
  @override
  Widget build(BuildContext context) {
    return Scaffold(body: Center(child: Text("Splash")));
  }
}
