import 'dart:io'; // For FileImage to load images
import 'package:flutter/material.dart';
import 'package:weddingapp_nisa/db/database_helper.dart';

class PackageDetailListScreen extends StatefulWidget {
  final int packageId; // The packageId passed from the previous screen

  const PackageDetailListScreen({Key? key, required this.packageId}) : super(key: key);

  @override
  State<PackageDetailListScreen> createState() => _PackageDetailListScreenState();
}

class _PackageDetailListScreenState extends State<PackageDetailListScreen> {
  final _dbHelper = DatabaseHelper();
  Map<String, dynamic>? packageDetails;

  // Fetch package details based on the packageId
  void _fetchPackageDetails() async {
    final db = await _dbHelper.database;
    final result = await db.query(
      'packages',
      where: 'packageid = ?',
      whereArgs: [widget.packageId], // Use the packageId to fetch specific package
    );
    if (result.isNotEmpty) {
      setState(() {
        packageDetails = result.first; // Get the first result as the package
      });
    }
  }

  @override
  void initState() {
    super.initState();
    _fetchPackageDetails(); // Fetch package details when the screen loads
  }

  // Helper function to format text as a bullet list
  String formatAsBulletList(String text) {
    return text.split(',').map((item) => '• $item').join('\n');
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
              Text('Main Menu:', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 5),
              Text(formatAsBulletList(packageDetails!['main_menu'] ?? ''), style: const TextStyle(fontSize: 16)),
              const SizedBox(height: 10),
              Text('Sides:', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 5),
              Text(formatAsBulletList(packageDetails!['sides'] ?? ''), style: const TextStyle(fontSize: 16)),
              const SizedBox(height: 10),
              Text('Main Table:', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 5),
              Text(formatAsBulletList(packageDetails!['main_table'] ?? ''), style: const TextStyle(fontSize: 16)),
              const SizedBox(height: 10),
              Text('Inclusions:', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 5),
              Text(formatAsBulletList(packageDetails!['inclusions'] ?? ''), style: const TextStyle(fontSize: 16)),
              const SizedBox(height: 10),
              Text('Price: ${packageDetails!['prices'] ?? 'N/A'}', style: const TextStyle(fontSize: 18)),
              const SizedBox(height: 10),
            ],
          ),
        ),
      ),
    );
  }
}
