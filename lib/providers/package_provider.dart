// lib/providers/package_provider.dart
import 'package:flutter/material.dart';
import 'package:weddingapp_nisa/db/database_helper.dart';
import 'package:weddingapp_nisa/models/package_model.dart';

class PackageProvider extends ChangeNotifier {
  final _dbHelper = DatabaseHelper();
  List<Package> _packages = [];

  List<Package> get packages => _packages;

  /// Fetch all active packages from the database
  Future<void> fetchPackages() async {
    final db = await _dbHelper.database;
    final result = await db.query('packages'); // Fetch all records from the `packages` table

    _packages = result
        .map((e) => Package(
              id: e['packageid'] as int,
              name: e['name'] as String,
              image: e['image'] as String? ?? '', // Handle potential null value
              mainMenu: e['main_menu'] as String,
              sides: e['sides'] as String,
              mainTable: e['main_table'] as String,
              inclusions: e['inclusions'] as String,
              prices: e['prices'] as String,
            ))
        .toList();

    notifyListeners(); // Notify listeners to rebuild widgets dependent on this provider
  }

  /// Add a new package to the database
  Future<void> addPackage(Package package) async {
    final db = await _dbHelper.database;
    await db.insert('packages', package.toMap());
    await fetchPackages(); // Refresh the list of packages
  }

  /// Update an existing package in the database
  Future<void> updatePackage(Package package) async {
    final db = await _dbHelper.database;
    await db.update(
      'packages',
      package.toMap(),
      where: 'packageid = ?',
      whereArgs: [package.id],
    );
    await fetchPackages(); // Refresh the list of packages
  }

  /// Delete a package from the database
  Future<void> deletePackage(int packageId) async {
    final db = await _dbHelper.database;
    await db.delete(
      'packages',
      where: 'packageid = ?',
      whereArgs: [packageId],
    );
    await fetchPackages(); // Refresh the list of packages
  }
}
