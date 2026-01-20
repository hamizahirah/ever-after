import 'package:flutter/material.dart';
import 'package:weddingapp_nisa/db/database_helper.dart';
import 'package:weddingapp_nisa/screens/admin/add_package.dart';

class ManagePackagesScreen extends StatefulWidget {
  const ManagePackagesScreen({super.key});

  @override
  State<ManagePackagesScreen> createState() => _ManagePackagesScreenState();
}

class _ManagePackagesScreenState extends State<ManagePackagesScreen> {
  final _dbHelper = DatabaseHelper();

  Future<void> _deletePackage(int packageId) async {
    await _dbHelper.deletePackage(packageId); // Delete package and cascade bookings
    setState(() {}); // Refresh the package list
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Package deleted successfully')),
    );
  }

  Future<void> _confirmDeletePackage(int packageId) async {
    // Show confirmation dialog before deleting
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Package'),
        content: const Text('Are you sure you want to delete this package? This will also delete any associated bookings.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context), // Close dialog
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context); // Close dialog
              await _deletePackage(packageId); // Perform deletion
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Manage Packages')),
      body: Column(
        children: [
          ElevatedButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AddPackageScreen()),
              ).then((_) => setState(() {})); // Refresh packages after adding
            },
            child: const Text('Add New Package'),
          ),
          Expanded(
            child: FutureBuilder<List<Map<String, dynamic>>>(
              future: _dbHelper.getPackages(), // Fetch packages from the database
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                } else if (snapshot.hasError) {
                  return const Center(child: Text('Error loading packages'));
                } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(child: Text('No packages available'));
                } else {
                  final packages = snapshot.data!;
                  return ListView.builder(
                    itemCount: packages.length,
                    itemBuilder: (context, index) {
                      final package = packages[index];
                      return ListTile(
                        title: Text(package['name']),
                        subtitle: Text('Price Per 100 Pax: ${package['prices']}'),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit),
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        AddPackageScreen(package: package),
                                  ),
                                ).then((_) => setState(() {})); // Refresh after editing
                              },
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete),
                              onPressed: () => _confirmDeletePackage(package['packageid']),
                            ),
                          ],
                        ),
                        onTap: () {
                          showDialog(
                            context: context,
                            builder: (context) => AlertDialog(
                              title: Text(package['name']),
                              content: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Main Menu: ${package['main_menu']}'),
                                  Text('Sides: ${package['sides']}'),
                                  Text('Main Table: ${package['main_table']}'),
                                  Text('Inclusions: ${package['inclusions']}'),
                                  Text('Price Per 100 Pax: ${package['prices']}'),
                                ],
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(context),
                                  child: const Text('Close'),
                                ),
                              ],
                            ),
                          );
                        },
                      );
                    },
                  );
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}
