import 'package:flutter/material.dart';
import 'package:weddingapp_nisa/screens/login_screen.dart';
import 'package:weddingapp_nisa/screens/packages_list_screen.dart'; // Import the new screen

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Ever After',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: const Color.fromARGB(255, 130, 77, 139),
        iconTheme: const IconThemeData(
          color: Colors.white,
        ),
      ),
      drawer: _buildDrawer(context),
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'assets/newbg.jpg',
            fit: BoxFit.cover,
          ),
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  'Welcome to Ever After, \n Where the happiness \n started.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 26.0,
                    fontWeight: FontWeight.bold,
                    fontStyle: FontStyle.italic,
                    color: Colors.white,
                    shadows: [
                      Shadow(
                        blurRadius: 10.0,
                        color: Colors.black45,
                        offset: Offset(3.0, 3.0),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20.0),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 24.0, vertical: 12.0),
                    backgroundColor: const Color.fromARGB(255, 205, 171, 230)
                        .withOpacity(0.8),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20.0),
                    ),
                  ),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (context) =>
                              const LoginScreen()), // Direct navigation
                    );
                  },
                  child: const Text(
                    'Login',
                    style: TextStyle(
                      fontSize: 18.0,
                      color: Colors.white,
                      shadows: [
                        Shadow(
                          blurRadius: 7.0,
                          color: Colors.black45,
                          offset: Offset(2.0, 2.0),
                        )
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 10.0),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 24.0, vertical: 12.0),
                    backgroundColor: const Color.fromARGB(255, 205, 171, 230)
                        .withOpacity(0.8),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20.0),
                    ),
                  ),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (context) => const PackagesListScreen()), // Direct navigation to Packages List
                    );
                  },
                  child: const Text(
                    'See Packages',
                    style: TextStyle(
                      fontSize: 18.0,
                      color: Colors.white,
                      shadows: [
                        Shadow(
                          blurRadius: 7.0,
                          color: Colors.black45,
                          offset: Offset(2.0, 2.0),
                        )
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDrawer(BuildContext context) {
    return Drawer(
      backgroundColor: const Color.fromARGB(255, 250, 227, 255),
      child: SingleChildScrollView(
        child: Column(
          children: [
            const DrawerHeader(
              decoration: BoxDecoration(
                color: Color.fromARGB(255, 130, 77, 139),
              ),
              child: Center(
                child: Text(
                  'Welcome to Ever After!',
                  style: TextStyle(
                    fontSize: 20,
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
            _buildDrawerItem(context, Icons.home, 'Home', const HomePage(),
                closeDrawer: true),
            _buildDrawerItem(context, Icons.book, 'Login', const LoginScreen()),
            _buildDrawerItem(context, Icons.list_alt_rounded, 'Packages',
                const PackagesListScreen()), // Add this entry for Packages List
          ],
        ),
      ),
    );
  }

  Widget _buildDrawerItem(
      BuildContext context, IconData icon, String title, Widget targetPage,
      {bool closeDrawer = false}) {
    return ListTile(
      leading: Icon(icon, color: Colors.black87),
      title: Text(title,
          style: const TextStyle(fontSize: 18, color: Colors.black87)),
      onTap: () {
        if (closeDrawer) Navigator.pop(context);
        Navigator.push(
          context,
          MaterialPageRoute(
              builder: (context) => targetPage), // Direct navigation
        );
      },
    );
  }
}
