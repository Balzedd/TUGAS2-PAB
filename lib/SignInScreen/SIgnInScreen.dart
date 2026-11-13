

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';


class SignInScreen extends StatefulWidget{
   SignInScreen({super.key});

   @override
    State<SignInScreen> createState()=>_SignInScreenState();
}

  class _SignInScreenState extends State<SignInScreen>{



    //TODO Deklasrasi Variabel
    final TextEditingController _usernameController =TextEditingController();
    final TextEditingController _passwordController =TextEditingController();

    String _error ='';
    bool _isSignedIn=false;
    bool _obscurePassword=true;

      @override
  Widget build(BuildContext context) {
    return Scaffold(

    //TODO pasang app bar
    appBar: AppBar(title: Text('Sign In'),),
    //Todo 3 pasang body
    body: Center(
      child: SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(16),
      child: Form(
        child: Column(
          // TODO 4
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            //TODO 5
            TextFormField(
              controller: _usernameController,
              decoration: InputDecoration(
                labelText: "Nama Pengguna",
                border: OutlineInputBorder(),
              ),
            ),
            //TODO 6
            SizedBox(height: 20,),
            TextFormField(
              controller: _passwordController,
              decoration: InputDecoration(
                labelText: "Kata Sandi",
                errorText: _error.isNotEmpty?_error:null,
                border: OutlineInputBorder(),
                suffixIcon: IconButton(onPressed: (){},
                 icon: Icon(
                  _obscurePassword?Icons.visibility_off
                  : Icons.visibility,
                 ),),
              ),
              obscureText: _obscurePassword,
            ),
            //TODO 7
            SizedBox(height: 20,),ElevatedButton(onPressed: 
            (){}, child: Text('Sign In')),
            //Todo 8
            SizedBox(height: 10,),
            TextButton(onPressed: (){}, child: Text('Belum Punya Akun? Daftar Sini')),
          ],
      )),))
      ),
      ); 
  }
}
  
 