import 'package:flutter/material.dart';
import 'package:travel/screen/home_page.dart';

class StartPage extends StatelessWidget {
  const StartPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'assets/images/wel.png',
            fit: BoxFit.cover,
          ),
          Container(
            color: const Color.fromARGB(255, 114, 113, 113).withOpacity(0.2),
            child: Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: const EdgeInsets.all(30.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Get ready for',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        letterSpacing: 1,
                        ),
                    ),
                    SizedBox(height:5,),
                    Text(
                      'New Adventures',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 25,
                        ),

                    ),
                    SizedBox(height: 8,),
                    Text(
                      'If you like to travel, then this is  for you! Here \nyou can explore the beauty of the world.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        ),
                    ),
                    SizedBox(height: 30,),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: const Color.fromARGB(255, 8, 42, 35),
                        padding: EdgeInsets.symmetric(horizontal: 50)
                      ),
                      onPressed: (){
                        Navigator.push(context, MaterialPageRoute(builder: (context)=>HomePage()));
                    }, child: Text("Let's Tour",),
                    ),
                  ],
                ),
              ),
            ),
          )
        ],
      ),
    );
  }
}