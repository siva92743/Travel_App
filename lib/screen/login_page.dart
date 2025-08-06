import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:travel/screen/home_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  String preUser = 'user';
  String prePass = 'pass';
  String errorMessage = '';

  _saveUserDetails(String username, String password) async{
    SharedPreferences prefs = await SharedPreferences.getInstance();
    prefs.setString('username', username);
    prefs.setString('password', password);
    prefs.setBool("islogged", true);
  }

  @override
  void initState() {
    super.initState();
    _usernameController.addListener(() {
      setState(() {}); // rebuilds UI when text changes
    });
    _passwordController.addListener(() {
      setState(() {});
    });
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Stack(
          children: [
            // Top left heading
            Positioned(
              top: 30,
              left: 20,
              child: Text(
                "Let's start your\nJourney together!",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),

            // Centered image
            Positioned(
              top: 100,
              left: 0,
              right: 0,
              child: Center(
                child: Image.asset(
                  'assets/images/image.png',
                  height: 150,
                  width: 150,
                ),
              ),
            ),

            Positioned(
              bottom: 80,
              left: 30,
              right: 30,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextFormField(
                    controller: _usernameController,
                    decoration: InputDecoration(
                      labelText: 'Username',
                      
                      labelStyle: TextStyle(color: Colors.black,fontSize: 15,),
                      border: UnderlineInputBorder(),
                      suffixIcon: _usernameController.text.isNotEmpty
                          ? Icon(
                              Icons.check_circle_outline,
                              size: 15,
                              color: Color.fromARGB(255, 8, 42, 35),
                            )
                          : null,
                    ),
                  ),
                  SizedBox(height: 16),
                  TextFormField(
                    controller: _passwordController,
                    obscureText: true,
                    decoration: InputDecoration(
                      labelText: 'Password',
                      labelStyle: TextStyle(color: Colors.black,fontSize: 15,),
                      
                      border: UnderlineInputBorder(),
                      suffixIcon: _passwordController.text.isNotEmpty
                          ? Icon(
                              Icons.check_circle_outline,
                              size: 15,
                              color: Color.fromARGB(255, 8, 42, 35),
                            )
                          : null,
                    ),
                  ),
                  SizedBox(height: 30),
                  ElevatedButton(
                    onPressed: () {
                      if(_usernameController.text == preUser && 
                      _passwordController.text == prePass){
                        _saveUserDetails(
                          _usernameController.text,
                          _passwordController.text,
                        );
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(builder: (context) => HomePage()));
                      }else{
                        errorMessage = 'User Not Found!';
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Color.fromARGB(255, 8, 42, 35),
                      foregroundColor: Colors.white,
                    ),
                    child: Text('Sign In'),
                  ),
                  if(errorMessage.isNotEmpty)
                  Padding(padding: const EdgeInsets.all(8.0),
                  child: Center(
                    child: Text(
                      errorMessage,
                    style: const TextStyle(color: Colors.red, fontSize: 14),),
                  ),)
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
