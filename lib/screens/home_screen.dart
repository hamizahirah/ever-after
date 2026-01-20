import 'dart:io'; // To use File
import 'package:flutter/material.dart';
import 'package:weddingapp_nisa/db/database_helper.dart';
import 'package:weddingapp_nisa/screens/edit_profile_screen.dart';
import 'package:weddingapp_nisa/screens/booking_packages_screen.dart';
import 'package:weddingapp_nisa/screens/login_screen.dart';
import 'package:weddingapp_nisa/screens/package_details_screen.dart';
import 'package:weddingapp_nisa/screens/rating_screen.dart'; // Import the RatingsScreen

class HomeScreen extends StatefulWidget {
  final String username;
  final int userId; // Added userId field

  const HomeScreen({Key? key, required this.username, required this.userId})
      : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _dbHelper = DatabaseHelper();
  List<Map<String, dynamic>> packages = [];
  String selectedFilter = "Newest";

  @override
  void initState() {
    super.initState();
    print('Username: ${widget.username}'); // Debug the username
    _fetchPackages();
  }

  void _fetchPackages() async {
    final db = await _dbHelper.database;
    String orderBy;

    // ⭐ NEW: Logic to choose the correct SQL sorting order.
    switch (selectedFilter) {
      case "Oldest":
        orderBy = "packageid ASC";
        break;
      case "Cheapest":
        // CAST is important to sort numbers correctly (e.g., 900 vs 1000).
        orderBy = "CAST(prices AS REAL) ASC";
        break;
      case "Most Expensive":
        orderBy = "CAST(prices AS REAL) DESC";
        break;
      case "Newest":
      default:
        orderBy = "packageid DESC";
        break;
    }

    // ⭐ UPDATED: The query now includes the orderBy parameter.
    final result = await db.query('packages', orderBy: orderBy);

    if (mounted) {
      setState(() {
        packages = result;
      });
    }
  }

  void _logout(BuildContext context) {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const LoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Package'),
        actions: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12.0),
            child: DropdownButton<String>(
              value: selectedFilter,
              // Style the dropdown to be visible on the AppBar
              iconEnabledColor: Colors.white,
              underline: const SizedBox(), // Hides the default underline
              style: const TextStyle(color: Colors.white, fontSize: 16),
              dropdownColor: const Color.fromARGB(255, 130, 77, 139),

              // Define the menu items
              items: const [
                DropdownMenuItem(value: "Newest", child: Text("Newest")),
                DropdownMenuItem(value: "Oldest", child: Text("Oldest")),
                DropdownMenuItem(value: "Cheapest", child: Text("Cheapest")),
                DropdownMenuItem(
                    value: "Most Expensive", child: Text("Most Expensive")),
              ],
              // Handle what happens when an item is selected
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    selectedFilter = value;
                  });
                  _fetchPackages(); // Re-fetch packages with the new sorting
                }
              },
            ),
          ),
        ],
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: const BoxDecoration(
                color: Color.fromARGB(255, 130, 77, 139),
              ),
              child: Text(
                'Hello, ${widget.username.isNotEmpty ? widget.username : 'User'}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                ),
              ),
            ),

            ListTile(
              leading: const Icon(Icons.list_alt_rounded),
              title: const Text('Packages List'),
              onTap: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (context) => HomeScreen(
                      username: widget.username, // Pass the username
                      userId: widget.userId, // Pass the userId
                    ),
                  ),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.edit),
              title: const Text('Edit Profile'),
              onTap: () async {
                // Fetch user details from the database
                final userDetails =
                    await DatabaseHelper().getUserDetails(widget.userId);

                // Navigate to the EditProfileScreen with fetched data
                if (userDetails != null) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => EditProfileScreen(
                        userId: widget.userId,
                        name: userDetails['name'],
                        email: userDetails['email'], // Retrieved email
                        phone: userDetails['phone'], // Retrieved phone
                      ),
                    ),
                  );
                } else {
                  // Handle the case where user details couldn't be fetched
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                        content: Text('Failed to fetch user details.')),
                  );
                }
              },
            ),

            ListTile(
              leading: const Icon(Icons.book),
              title: const Text('Bookings'),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => BookedPackagesScreen(
                      userId: widget
                          .userId, // Pass the userId to the BookedPackagesScreen
                      username: widget.username,
                    ),
                  ),
                );
              },
            ),
            // New Ratings option
            ListTile(
              leading: const Icon(Icons.star),
              title: const Text('Ratings'),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => RatingsAndReviewsPage(
                      userId: widget.userId, // Pass the userId
                      username: widget.username,
                    ),
                  ),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.logout),
              title: const Text('Logout'),
              onTap: () => _logout(context),
            ),
          ],
        ),
      ),
      body: packages.isEmpty
          ? const Center(child: Text('No packages available.'))
          : ListView.builder(
              itemCount: packages.length,
              itemBuilder: (context, index) {
                final package = packages[index];
                return Card(
                  margin: const EdgeInsets.symmetric(
                      vertical: 8.0, horizontal: 16.0),
                  child: GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => PackageDetailsScreen(
                            packageId: package['packageid'], // Pass packageId
                            userId: widget.userId, // Pass userId
                          ),
                        ),
                      );
                    },
                    child: Column(
                      children: [
                        Container(
                          width: double.infinity, // Make it full width
                          decoration: BoxDecoration(
                            image: package['image'] != null &&
                                    package['image'].isNotEmpty
                                ? DecorationImage(
                                    image: FileImage(File(package['image'])),
                                    fit: BoxFit
                                        .cover, // This will keep the aspect ratio
                                  )
                                : null,
                            color:
                                Colors.grey[300], // Fallback color if no image
                          ),
                          child: AspectRatio(
                            aspectRatio:
                                1, // Let the image fill based on aspect ratio
                            child: Container(),
                          ),
                        ),
                        // Package name below the image, centered
                        Container(
                          color:
                              Colors.black54, // Background color for the text
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                              vertical: 10.0, horizontal: 16.0),
                          child: Text(
                            package['name'] ?? 'No Name',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
