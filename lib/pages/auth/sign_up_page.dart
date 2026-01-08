import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_application_2/pages/auth/sign_in_page.dart';
import 'package:flutter_application_2/pages/menu_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SignUpPage extends StatefulWidget {
  const SignUpPage({super.key});

  @override
  State<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _canSignUp = false;
  bool _isSigningUp = false;

  void _updateCanSignUp() {
    setState(() {
      _canSignUp =
          _nameController.text.isNotEmpty &&
          _emailController.text.isNotEmpty &&
          _passwordController.text.isNotEmpty;
    });
  }

  Future<void> _signUp() async {
    setState(() {
      _isSigningUp = true;
    });
    try {
      await FirebaseAuth.instance
          .createUserWithEmailAndPassword(
            email: _emailController.text,
            password: _passwordController.text,
          );
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('isLoggedIn', true);
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const MenuPage()),
      );
    } on FirebaseAuthException catch (e) {
      if (e.code == 'weak-password') {
        print('The password provided is too weak.');
      } else if (e.code == 'email-already-in-use') {
        print('The account already exists for that email.');
      }
    } catch (e) {
      print(e);
    } finally {
      setState(() {
        _isSigningUp = false;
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
        MaterialPageRoute(builder: (context) => const MenuPage()),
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
        title: Text("Sign Up"),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TextField(
                controller: _nameController,
                enabled: !_isSigningUp,
                onChanged: (text) => _updateCanSignUp(),
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  labelText: 'Nom',
                ),
              ),
              SizedBox(height: 16),
              TextField(
                controller: _emailController,
                enabled: !_isSigningUp,
                onChanged: (text) => _updateCanSignUp(),
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  labelText: 'Email',
                ),
              ),
              SizedBox(height: 16),
              TextField(
                enabled: !_isSigningUp,
                controller: _passwordController,
                onChanged: (text) => _updateCanSignUp(),
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  labelText: 'Password',
                ),
                obscureText: true,
              ),
              SizedBox(height: 16),
              ElevatedButton.icon(
                icon: _isSigningUp ? SizedBox(
                  height: 24,
                  width: 24,
                  child: CircularProgressIndicator(strokeWidth: 2,),
                ) : null,
                onPressed: (_canSignUp && !_isSigningUp) ? _signUp : null,
                label: Text("Créer un compte"),
              ),
              SizedBox(height: 16),
              TextButton.icon(
                onPressed: _isSigningUp ? null : _signInWithGoogle,
                label: Text("Continuer avec Google"),
                icon: SizedBox(
                  width: 24,
                  height: 24,
                  child: Image.asset("assets/images/google.jpg"),
                ),
              ),
              SizedBox(height: 16),
              // TextButton.icon(
              //   onPressed: _isSigningUp ? null : () => {},
              //   label: Text("Continuer avec Facebook"),
              //   icon: SizedBox(
              //     width: 24,
              //     height: 24,
              //     child: Image.asset("assets/images/facebook.png"),
              //   ),
              // ),
              // SizedBox(height: 16),
              TextButton(
                onPressed: _isSigningUp ? null : () => Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => SignInPage()),
                ),
                child: Text("J'ai déjà un compte"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
