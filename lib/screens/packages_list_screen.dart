import 'dart:io'; // For FileImage to load images
import 'package:flutter/material.dart';
import 'package:weddingapp_nisa/db/database_helper.dart';
import 'package:weddingapp_nisa/screens/package_detail_list_screen.dart'; // Import the renamed package details screen

class PackagesListScreen extends StatefulWidget {
  const PackagesListScreen({Key? key}) : super(key: key);

  @override
  State<PackagesListScreen> createState() => _PackagesListScreenState();
}

class _PackagesListScreenState extends State<PackagesListScreen> {
  final _dbHelper = DatabaseHelper();
  List<Map<String, dynamic>> packages = [];

  // ⭐ NEW: filter dropdown selection (default = Newest)
  String selectedFilter = "Newest";

  // ⭐ UPDATED: Now performs sorting using packageid instead of created_at
  void _fetchPackages() async {
    final db = await _dbHelper.database;

    // ⭐ NEW: choose ASC or DESC based on selected filter
    String orderBy = selectedFilter == "Newest"
        ? "packageid DESC" // Newest package = highest ID
        : "packageid ASC"; // Oldest package = lowest ID

    // ⭐ UPDATED QUERY: Now includes orderBy
    final result = await db.query(
      'packages',
      orderBy: orderBy,
    );

    setState(() {
      packages = result; // Store the result in the packages list
    });
  }

  @override
  void initState() {
    super.initState();
    _fetchPackages(); // Fetch packages when the screen loads
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Packages List'),
        backgroundColor: const Color.fromARGB(255, 130, 77, 139),
        // ⭐ NEW: DROPDOWN FILTER IN APPBAR
        actions: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12.0),
            child: DropdownButton<String>(
              value: selectedFilter,
              // ⭐ FIX 1: Make the dropdown arrow icon white and visible
              iconEnabledColor: Colors.white,
              underline: const SizedBox(), // Removes the default underline

              // ⭐ FIX 2: Style the selected item text to be white
              style: const TextStyle(color: Colors.white, fontSize: 16),

              // ⭐ FIX 3: Set the background color of the dropdown menu itself
              dropdownColor: const Color.fromARGB(255, 130, 77, 139),

              items: const [
                DropdownMenuItem(
                  value: "Newest",
                  // ⭐ FIX 4: Ensure the text in the menu is also white
                  child: Text("Newest"),
                ),
                DropdownMenuItem(
                  value: "Oldest",
                  child: Text("Oldest"),
                ),
              ],
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    selectedFilter = value;
                  });
                  _fetchPackages();
                }
              },
            ),
          ),
        ],
      ),
      body: packages.isEmpty
          ? const Center(child: Text('No packages available.'))
          : ListView.builder(
              itemCount: packages.length,
              itemBuilder: (context, index) {
                final package = packages[index];
                final imagePath =
                    package['image']; // Get image path from the package record

                // Debugging: Print the image path to check if it's correct
                print('Image Path: $imagePath');

                // Check if the image path is valid
                Widget imageWidget;
                if (imagePath != null && imagePath.isNotEmpty) {
                  imageWidget = Image.file(
                    File(imagePath), // Load image from path
                    width: double.infinity, // Fill the width of the container
                    fit: BoxFit
                        .contain, // Prevent cropping, fit image to the container
                  );
                } else {
                  imageWidget = const Icon(Icons.image_not_supported,
                      size: 100); // Fallback icon if image is not found
                }

                return Card(
                  margin: const EdgeInsets.symmetric(
                      vertical: 8.0, horizontal: 16.0),
                  child: GestureDetector(
                    onTap: () {
                      // Navigate to the package detail list screen when image is tapped
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => PackageDetailListScreen(
                            packageId: package['packageid'], // Pass packageId
                          ),
                        ),
                      );
                    },
                    child: Column(
                      children: [
                        imageWidget, // Display the image or fallback icon
                        Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Text(
                            package['name'] ?? 'No Name',
                            style: const TextStyle(
                                fontSize: 18, fontWeight: FontWeight.bold),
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
