import 'package:flutter/material.dart';
import 'package:weddingapp_nisa/screens/home_screen.dart'; // Import the HomeScreen
import 'package:weddingapp_nisa/screens/admin/admin_dashboard.dart';
import 'package:weddingapp_nisa/screens/home_page.dart';
import 'package:weddingapp_nisa/utils/validators.dart';
import 'package:weddingapp_nisa/db/database_helper.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final GlobalKey<FormState> _loginFormKey = GlobalKey<FormState>(); // Unique Key for Login Form
  final _dbHelper = DatabaseHelper();
  String? username;
  String? password;
  bool _obscurePassword = true;

  void _login() async {
    if (_loginFormKey.currentState!.validate()) {
      _loginFormKey.currentState!.save();

      // Print database path for debugging
      print("Database path: ${await _dbHelper.database}");

      // Query the database for the user
      final db = await _dbHelper.database;
      final List<Map<String, dynamic>> user = await db.query(
        'users', // Query the 'users' table for normal users
        where: 'username = ? AND password = ?',
        whereArgs: [username, password],
      );

      // Check for admin credentials in the 'administrator' table
      final List<Map<String, dynamic>> admin = await db.query(
        'administrator', // Query the 'administrator' table for admins
        where: 'username = ? AND password = ?',
        whereArgs: [username, password],
      );

      // Print the query results for debugging
      print("User query result: $user");
      print("Admin query result: $admin");

      if (user.isNotEmpty) {
        // If user credentials are valid, navigate to HomeScreen
        final userId = user[0]['userid']; // Use the correct 'userid' column

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => HomeScreen(
              username: username ?? 'User', // Pass the username from the login form
              userId: userId ?? 0, // Pass userId to HomeScreen
            ),
          ),
        );
      } else if (admin.isNotEmpty) {
        // If admin credentials are valid, navigate to AdminDashboard
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => const AdminDashboard(), // Replace with your admin screen
          ),
        );
      } else {
        // Show an error message if the credentials are invalid
        showDialog(
          context: context,
          builder: (BuildContext context) {
            return AlertDialog(
              title: const Text('Error'),
              content: const Text('Invalid username or password'),
              actions: <Widget>[
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                  child: const Text('OK'),
                ),
              ],
            );
          },
        );
      }
    }
  }

  // Prevent the back button from navigating to the previous page
  Future<bool> _onWillPop() async {
    // Navigate to the homepage when the back button is pressed
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const HomePage()),
    );
    return false; // Prevent default back button behavior
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: _onWillPop, // Hook into back button press
      child: Scaffold(
        appBar: AppBar(title: const Text('Login')),
        body: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Form(
            key: _loginFormKey, // Assign unique GlobalKey to the form
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                TextFormField(
                  decoration: const InputDecoration(labelText: 'Username'),
                  validator: (value) =>
                      Validators.validateRequired(value, 'Username'),
                  onSaved: (value) => username = value,
                ),
                TextFormField(
                  decoration: InputDecoration(
                    labelText: 'Password',
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscurePassword
                            ? Icons.visibility
                            : Icons.visibility_off,
                      ),
                      onPressed: () {
                        setState(() {
                          _obscurePassword = !_obscurePassword;
                        });
                      },
                    ),
                  ),
                  obscureText: _obscurePassword,
                  validator: (value) =>
                      Validators.validateRequired(value, 'Password'),
                  onSaved: (value) => password = value,
                ),
                const SizedBox(height: 20),
                ElevatedButton(onPressed: _login, child: const Text('Login')),
                const SizedBox(height: 20),
                GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const RegisterScreen()),
                    );
                  },
                  child: const Text(
                    "Don't have an account yet? Click here to Register.",
                    style: TextStyle(
                      color: Color.fromARGB(255, 130, 77, 139),
                      decoration: TextDecoration.underline,
                      fontSize: 16,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
