import 'package:sqflite/sqflite.dart';

Future<void> addAdmin(Database db) async {
  const adminUsername = 'admin';
  const adminEmail = 'admin@everafter.com';
  const adminPassword = '@dm1n';

  // Check if the admin already exists
  final result = await db.query(
    'administrator',
    where: 'username = ?',
    whereArgs: [adminUsername],
  );

  if (result.isEmpty) {
    // Use raw SQL to insert the admin
    await db.rawInsert(
      '''INSERT INTO administrator (username, email, password, status)
         VALUES (?, ?, ?, ?)''',
      [adminUsername, adminEmail, adminPassword, 'active'],
    );
    print('Admin added successfully.');
  } else {
    print('Admin already exists.');
  }
}
