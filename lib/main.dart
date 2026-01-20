import 'package:flutter/material.dart';
import 'package:weddingapp_nisa/screens/login_screen.dart';
import 'package:weddingapp_nisa/screens/home_page.dart';
import 'package:weddingapp_nisa/screens/admin/admin.dart';
//import 'package:letsrun2/screens/package_details_screen.dart';
import 'package:weddingapp_nisa/db/database_helper.dart'; // Make sure you import your DatabaseHelper

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final db = await DatabaseHelper().database; // Get the database instance

  // Call the addAdmin function to ensure the admin is added when the app starts
  await addAdmin(db); // Add this line to run addAdmin()

  runApp(const WeddingApp()); // Now run your app
}

/*
void main() {

  runApp(const WeddingApp()); // Now run your app
}
*/
class WeddingApp extends StatelessWidget {
  const WeddingApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Ever After App',
      theme: ThemeData(
        primarySwatch: Colors.purple,
        appBarTheme: const AppBarTheme(
          backgroundColor:
              Color.fromARGB(255, 130, 77, 139), // AppBar background color
          iconTheme: IconThemeData(
            color: Colors.white, // Back button color globally
          ),
          titleTextStyle: TextStyle(
            color: Colors.white, // AppBar title text color
            fontSize: 23,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      initialRoute: '/homepage',
      routes: {
        '/homepage': (context) => const HomePage(),
        '/loginscreen': (context) => const LoginScreen(),
        //'/packageDetails': (context) => const PackageDetailsScreen(packageId: 1),
        //'/ratings': (context) => RatingsAndReviewsPage(),
      },
    );
  }
}
