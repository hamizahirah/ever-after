import 'package:flutter/material.dart';
import 'package:weddingapp_nisa/db/database_helper.dart';
import 'dart:io';
import 'package:weddingapp_nisa/screens/booking_form_screen.dart';

class PackageDetailsScreen extends StatefulWidget {
  final int packageId;
  final int userId;  // Add userId as a parameter

  const PackageDetailsScreen({Key? key, required this.packageId, required this.userId}) : super(key: key);

  @override
  State<PackageDetailsScreen> createState() => _PackageDetailsScreenState();
}

class _PackageDetailsScreenState extends State<PackageDetailsScreen> {
  final _dbHelper = DatabaseHelper();
  Map<String, dynamic>? packageDetails;

  void _fetchPackageDetails() async {
    final db = await _dbHelper.database;
    final result = await db.query('packages', where: 'packageid = ?', whereArgs: [widget.packageId]);
    setState(() {
      packageDetails = result.isNotEmpty ? result[0] : null;
    });
  }

  void _registerForPackage() async {
    if (packageDetails != null) {
      final registrationData = {
        'user_id': widget.userId,  // Use the passed userId
        'package_id': widget.packageId,
        'selected_price': packageDetails!['prices'],
      };

      await _dbHelper.insertWeddingBook(registrationData);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Package registered successfully!')),
      );

      Navigator.pop(context);
    }
  }

  @override
  void initState() {
    super.initState();
    _fetchPackageDetails();
  }

  // Function to convert comma-separated strings into a list with bullet points
  String formatAsBulletList(String text) {
    if (text.isEmpty) return 'N/A'; // Return N/A if no data is provided
    return text
        .split(',')
        .map((item) => '• $item')
        .join('\n');
  }

  @override
  Widget build(BuildContext context) {
    if (packageDetails == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(title: Text(packageDetails!['name'] as String)),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('${packageDetails!['name'] ?? 'N/A'}', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              packageDetails!['image'] != null && packageDetails!['image'].isNotEmpty
                  ? Container(
                      width: double.infinity,
                      height: MediaQuery.of(context).size.height * 0.4,
                      decoration: BoxDecoration(
                        image: DecorationImage(
                          image: FileImage(File(packageDetails!['image'])),
                          fit: BoxFit.fitWidth,
                        ),
                      ),
                    )
                  : const SizedBox.shrink(),
              const SizedBox(height: 10),
              // Display Main Menu with bullet points
              Text('Main Menu:', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 5),
              Text(formatAsBulletList(packageDetails!['main_menu'] ?? ''), style: const TextStyle(fontSize: 16)),
              const SizedBox(height: 10),
              // Display Sides with bullet points
              Text('Sides:', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 5),
              Text(formatAsBulletList(packageDetails!['sides'] ?? ''), style: const TextStyle(fontSize: 16)),
              const SizedBox(height: 10),
              // Display Main Table with bullet points
              Text('Main Table:', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 5),
              Text(formatAsBulletList(packageDetails!['main_table'] ?? ''), style: const TextStyle(fontSize: 16)),
              const SizedBox(height: 10),
              // Display Inclusions with bullet points
              Text('Inclusions:', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 5),
              Text(formatAsBulletList(packageDetails!['inclusions'] ?? ''), style: const TextStyle(fontSize: 16)),
              const SizedBox(height: 10),
              // Display Price
              Text('Price: ${packageDetails!['prices'] ?? 'N/A'}', style: const TextStyle(fontSize: 18)),
              const SizedBox(height: 10),
              ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => BookingFormScreen(
                        packageId: widget.packageId,
                        weddingPackage: packageDetails!['name'],
                        packagePrice: packageDetails!['prices'],
                        userId: widget.userId,  // Pass the userId here
                        username: '', // You can pass the username as well if necessary
                      ),
                    ),
                  );
                },
                child: const Text('Book This Package'),
              )
            ],
          ),
        ),
      ),
    );
  }
}
