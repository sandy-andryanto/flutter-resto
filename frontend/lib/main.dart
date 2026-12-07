/// This file is part of the Sandy Andryanto Resto Application.
///
/// Author:     Sandy Andryanto <sandy.andryanto.official@gmail.com>
/// Copyright:  2025
///
/// For full copyright and license information,
/// please view the LICENSE.md file distributed with this source code.
///
import 'package:flutter/material.dart';
import 'package:frontend/pages/login_page.dart';
import 'package:frontend/pages/main_app_page.dart';
import 'package:lottie/lottie.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:frontend/utils/api.dart';
import 'package:http/http.dart' as http;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: "assets/.env");
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: dotenv.env['APP_TITLE'] ?? 'Resto',
      debugShowCheckedModeBanner: false,
      home: const MyHomePage(),
    );
  }
}

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appTitle = dotenv.env['APP_TITLE'] ?? '';
    return Scaffold(
      backgroundColor: const Color(0xff0d6efd),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            margin: EdgeInsets.only(top: 130),
            child: Lottie.asset('assets/Animation.json'),
          ),
          Container(
            padding: EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Text(
                    appTitle,
                    style: TextStyle(fontSize: 25, color: Colors.white),
                  ),
                ),
                Center(
                  child: Text(
                    'Version 1.0',
                    style: TextStyle(fontSize: 13.5, color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class DisconnectScreen extends StatelessWidget {
  final VoidCallback? onRetry;

  const DisconnectScreen({super.key, this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xff0d6efd),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            margin: EdgeInsets.only(top: 130),
            child: Lottie.asset('assets/Disconnect.json'),
          ),
          Container(
            padding: EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Text(
                    'Sorry, the server cannot be reached. Check your connection and the APP_BACKEND_URL setting, then try again.',
                    textAlign: TextAlign.justify,
                    style: TextStyle(fontSize: 16, color: Colors.white),
                  ),
                ),
                if (onRetry != null)
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 16),
                      child: ElevatedButton(
                        onPressed: onRetry,
                        child: const Text('Try again'),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

  @override
  _MyHomePageState createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  bool logged = false;
  bool loading = true;
  bool disconnect = false;

  Future<void> fetchData() async {
    try {
      final response = await http
          .get(Uri.parse('${Api.baseUrl}/api/ping'))
          .timeout(const Duration(seconds: 10));
      if (response.statusCode != 200) {
        throw Exception('ping failed');
      }
      await Future.delayed(const Duration(seconds: 1));
      final token = await Api.token();
      if (!mounted) return;
      setState(() {
        loading = false;
        disconnect = false;
        logged = token != null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        disconnect = true;
        loading = false;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    fetchData();
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return SplashScreen();
    } else {
      if (disconnect) {
        return DisconnectScreen(
          onRetry: () {
            setState(() {
              loading = true;
              disconnect = false;
            });
            fetchData();
          },
        );
      } else {
        return logged ? MainAppPage(tabIndex: 0) : LoginPage();
      }
    }
  }
}
