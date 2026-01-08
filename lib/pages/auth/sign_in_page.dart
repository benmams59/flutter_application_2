import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_application_2/pages/auth/sign_up_page.dart';
import 'package:flutter_application_2/pages/menu_page.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SignInPage extends StatefulWidget {
  const SignInPage({super.key});

  @override
  State<SignInPage> createState() => _SignInPageState();
}

class _SignInPageState extends State<SignInPage> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _isSigningIn = false;

  Future<void> _signIn() async {
    setState(() {
      _isSigningIn = true;
    });
    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: _emailController.text,
        password: _passwordController.text,
      );
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('isLoggedIn', true);
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => MenuPage()),
      );
    } on FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found') {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Utilisateur introuvable")));
      } else if (e.code == 'wrong-password') {
        print("Mauvais mot de passe");
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Mot de passe incorrect")));
      }
    } finally {
      setState(() {
        _isSigningIn = false;
      });
    }
  }

  Future<void> _signInWithGoogle() async {
    try {
      //if (kIsWeb) {
        GoogleAuthProvider googleProvider = GoogleAuthProvider();
        await FirebaseAuth.instance.signInWithPopup(googleProvider);
        final prefs = await SharedPreferences.getInstance();
        await prefs.setBool('isLoggedIn', true);
        Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => MenuPage()),
      );
      // } else {
      //   final GoogleSignInAccount? googleUser = await GoogleSignIn.instance
      //       .authenticate();
      //   final GoogleSignInAuthentication googleAuth =
      //       googleUser!.authentication;
      //   final credential = GoogleAuthProvider.credential(
      //     idToken: googleAuth.idToken,
      //   );

      //   await FirebaseAuth.instance.signInWithCredential(credential);
      // }
    } catch (e) {
      print(e);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text("Sign In"),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              TextField(
                controller: _emailController,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  labelText: 'Email',
                ),
              ),
              SizedBox(height: 16),
              TextField(
                controller: _passwordController,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  labelText: 'Password',
                ),
                obscureText: true,
              ),
              SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: _isSigningIn ? null : _signIn,
                icon: _isSigningIn
                    ? SizedBox(
                        height: 24,
                        width: 24,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : null,
                label: Text("Se connecter"),
              ),
              SizedBox(height: 16),
              TextButton.icon(
                onPressed: _signInWithGoogle,
                label: Text("Se connecter avec Google"),
                icon: SizedBox(
                  width: 24,
                  height: 24,
                  child: Image.asset("assets/images/google.jpg"),
                ),
              ),
              // SizedBox(height: 16),
              // TextButton.icon(
              //   onPressed: () => {},
              //   label: Text("Se connecter avec Facebook"),
              //   icon: SizedBox(
              //     width: 24,
              //     height: 24,
              //     child: Image.asset("assets/images/facebook.png"),
              //   ),
              // ),
              SizedBox(height: 16),
              TextButton(
                onPressed: () => Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => SignUpPage()),
                ),
                child: Text("Je n'ai pas encore de compte"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
