import 'package:flutter/material.dart';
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
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.pink),
        useMaterial3: true,
         ),
      //home: DetailScreen(candi: candiList[0]),
      home: ProfilScreen(),
    );
  }
}


