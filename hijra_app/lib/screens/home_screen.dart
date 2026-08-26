import 'package:flutter/material.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Image.asset(
              'assets/images/tour.jpg',
              width: 60,
              height: 60,
              opacity: AlwaysStoppedAnimation(0.3),
            ),
            SizedBox(width: 10),
            Flexible(
              child: Align(
                alignment: Alignment.centerRight,
                child: Text('Hijra', style: TextStyle(fontSize: 24)),
              ),
            ),
          ],
        ),
        backgroundColor: const Color.fromARGB(255, 161, 107, 91),
        foregroundColor: Colors.white,
      ),
    );
  }
}
