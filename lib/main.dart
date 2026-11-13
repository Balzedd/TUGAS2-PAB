import 'package:flutter/material.dart';
import 'package:latihan2/SignInScreen/SIgnInScreen.dart';
import 'package:latihan2/data/candi_data.dart';
import 'package:latihan2/screens/detail.screen.dart';
import 'package:latihan2/screens/profil.screen.dart';

void main() {
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'wisata Candi',
      theme: ThemeData(
        appBarTheme: const AppBarTheme(
          iconTheme: IconThemeData(color: Colors.deepPurple),
          titleTextStyle: TextStyle(
            color: Colors.deepPurple,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ), // TextStyle
        ), // AppBarTheme
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepPurple,
        ).copyWith(primary: Colors.deepPurple, surface: Colors.deepPurple[50]),
        useMaterial3: true,
      ),
      //home: DetailScreen(candi: candiList[0]),
      home: ProfileScreen(),
    );
  }
}
