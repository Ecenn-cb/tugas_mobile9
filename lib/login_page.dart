import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _auth = FirebaseAuth.instance;
  bool _loading = false;

  @override
  void dispose(){
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _login() async{
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();

    setState(() => _loading = true);
    try{
      await _auth.signInWithEmailAndPassword(email: email, password: password);
    }catch (e) {
      print('error : $e');
    }finally{
      setState(() => _loading = false);
    }
  }

  Future<void> _register() async{
  final email = _emailController.text.trim();
  final password = _passwordController.text.trim();

  if(email.isEmpty || password.isEmpty){
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Email atau password tidak boleh kosong")),
    );
    return;
  }

  setState(() => _loading = true);

  try {
    await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Registrasi berhasil")),
    );
  } on FirebaseAuthException catch (e) {
    if (e.code == 'email-already-in-use') {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Email sudah terdaftar")),
      );
    } else if (e.code == 'invalid-email') {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Format email tidak valid")),
      );
    } else if (e.code == 'weak-password') {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Password terlalu lemah")),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: ${e.message}")),
      );
    }
  } finally {
    setState(() => _loading = false);
  }
}


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Login/Register'),
        centerTitle: true,
      ),
      body: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextField(
              controller: _emailController,
              decoration: InputDecoration(labelText: "Email"),
              keyboardType: TextInputType.emailAddress,
            ),
            TextField(
              controller: _passwordController,
              decoration: InputDecoration(labelText: "Password"),
              obscureText: true,
            ),
            const SizedBox(height: 20,),
            if(_loading) const CircularProgressIndicator(),
            if(!_loading)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton(
                  onPressed: _register,
                  child: Text('Register')
                ),
                ElevatedButton(
                  onPressed: (){
                    final email = _emailController.text.trim();
                    final password = _passwordController.text.trim();

                    if(email.isEmpty || password.isEmpty){
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text("Email atau Password tidak boleh kosong")),
                      );
                      return;
                    }

                    _login();
                  },
                  child: Text('Login')
                )
              ],
            )
          ],
        ),
      ),
    );
  }
}