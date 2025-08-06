import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:travel/screen/home_page.dart';
import 'package:travel/screen/login_page.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    checkUser();
  }

   Future<void> checkUser() async {
    SharedPreferences preferences = await SharedPreferences.getInstance();
    bool islogged = preferences.getBool("islogged") ?? false;
    Future.delayed(Duration(seconds: 3), () {
      if (islogged == true) {
        Navigator.of(
          context,
        ).pushReplacement(MaterialPageRoute(builder: (context) => HomePage()));
      } else {
        Navigator.of(
          context,
        ).pushReplacement(MaterialPageRoute(builder: (context) => LoginPage()));
      }
    });
  }

  Widget build(BuildContext context) {
    return Center(
      child: CircularProgressIndicator());
  }
}

