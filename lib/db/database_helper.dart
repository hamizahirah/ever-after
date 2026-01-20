import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  static Database? _database;

  factory DatabaseHelper() => _instance;

  DatabaseHelper._internal();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();

    return await openDatabase(
      join(dbPath, 'wedding.db'),
      version: 9, // Increment version as required
      onCreate: (db, version) async {
        // Users table
        await db.execute('''
        CREATE TABLE users (
          userid INTEGER PRIMARY KEY AUTOINCREMENT,
          name TEXT,
          username TEXT NOT NULL UNIQUE,
          phone TEXT,
          address TEXT,
          email TEXT UNIQUE,
          password TEXT,
          status TEXT DEFAULT 'active'
        )
        ''');

        // Packages table
        await db.execute('''
        CREATE TABLE packages (
          packageid INTEGER PRIMARY KEY,
          name TEXT,
          image TEXT,
          main_menu TEXT NOT NULL,
          sides TEXT NOT NULL,
          main_table TEXT NOT NULL,
          inclusions TEXT NOT NULL,
          prices TEXT
        )
        ''');

        // Wedding book table
        await db.execute('''
        CREATE TABLE weddingbook (
          bookid INTEGER PRIMARY KEY,
          user_id INTEGER,
          bookdate TEXT NOT NULL,
          booktime TEXT NOT NULL,
          eventdate TEXT NOT NULL,
          eventtime TEXT NOT NULL,
          package_id INTEGER,
          weddingpackage TEXT,
          numguest TEXT,
          packageprice TEXT,
          FOREIGN KEY(package_id) REFERENCES packages(packageid) ON DELETE CASCADE,
          FOREIGN KEY(weddingpackage) REFERENCES packages(name),
          FOREIGN KEY(user_id) REFERENCES users(userid),
          UNIQUE(user_id, package_id)  -- Enforces uniqueness on the combination of user_id and package_id
        )
        ''');

        // Administrator table
        await db.execute('''
        CREATE TABLE administrator (
          adminid INTEGER PRIMARY KEY AUTOINCREMENT,
          username TEXT NOT NULL UNIQUE,
          email TEXT NOT NULL UNIQUE,
          password TEXT,
          status TEXT NOT NULL DEFAULT 'active'
        )
        ''');

        await db.execute('''
        CREATE TABLE reviews (
          reviewid INTEGER PRIMARY KEY AUTOINCREMENT,
          package_id INTEGER NOT NULL,
          package_name TEXT NOT NULL,
          user_id INTEGER NOT NULL,
          username TEXT,
          rating INTEGER NOT NULL,
          review TEXT NOT NULL,
          timestamp TEXT NOT NULL,
          FOREIGN KEY(package_id) REFERENCES packages(packageid) ON DELETE CASCADE,
          FOREIGN KEY(user_id) REFERENCES users(userid) ON DELETE CASCADE
)
''');
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 9) {
          await db.execute('''
    CREATE TABLE IF NOT EXISTS reviews (
      reviewid INTEGER PRIMARY KEY AUTOINCREMENT,
      package_id INTEGER NOT NULL,
      package_name TEXT NOT NULL,
      user_id INTEGER NOT NULL,
      username TEXT,
      rating INTEGER NOT NULL,
      review TEXT NOT NULL,
      timestamp TEXT NOT NULL,
      FOREIGN KEY(package_id) REFERENCES packages(packageid) ON DELETE CASCADE,
      FOREIGN KEY(user_id) REFERENCES users(userid) ON DELETE CASCADE
    )
    ''');
          print("DEBUG: 'reviews' table created during upgrade.");
        }
      },
    );
  }

  // Fetch all users
  Future<List<Map<String, dynamic>>> getUsers() async {
    final db = await database;
    return await db.query('users');
  }

  // Insert a new wedding booking with a check for duplicate bookings
  Future<int> insertWeddingBook(Map<String, dynamic> bookingData) async {
    final db = await database;
    return await db.insert('weddingbook', bookingData);
  }

  // Fetch user registered wedding bookings
  Future<List<Map<String, dynamic>>> getUserWeddingBookings(
      String username) async {
    final db = await database;

    return await db.rawQuery('''
    SELECT wb.bookid, wb.bookdate, wb.booktime, wb.eventdate, wb.eventtime,
           wb.package_id, wb.weddingpackage, wb.numguest, wb.packageprice,
           p.name AS package_name
    FROM weddingbook wb
    INNER JOIN users u ON wb.user_id = u.userid
    LEFT JOIN packages p ON wb.package_id = p.packageid
    WHERE u.username = ?
  ''', [username]);
  }

  // Insert a new user
  Future<int> insertUser(Map<String, dynamic> userData) async {
    final db = await database;
    return await db.insert('users', userData);
  }

  // Update a user
  Future<void> updateUser(int userId, String newEmail, String newPhone) async {
    final db = await database;
    await db.update(
      'users',
      {
        'email': newEmail, // Update the email
        'phone': newPhone, // Update the phone
      },
      where: 'userid = ?',
      whereArgs: [userId], // Use the userid to target the correct row
    );
  }

  // Delete a user
  Future<void> deleteUser(int userId) async {
    final db = await database;
    await db.delete(
      'users',
      where: 'userid = ?',
      whereArgs: [userId],
    );
  }

  // Delete a user's wedding booking
  Future<void> deleteUserWeddingBookings(int userId) async {
    final db = await database;
    await db.delete(
      'weddingbook',
      where: 'user_id = ?',
      whereArgs: [userId],
    );
  }

  // Insert a new admin
  Future<int> insertAdmin(Map<String, dynamic> adminData) async {
    final db = await database;
    return await db.insert('administrator', adminData);
  }

  // Fetch all admins
  Future<List<Map<String, dynamic>>> getAdmins() async {
    final db = await database;
    return await db.query('administrator');
  }

  // Insert new package
  Future<int> insertPackage(Map<String, dynamic> packageData) async {
    final db = await database;
    return await db.insert('packages', packageData);
  }

  // Update an existing package
  Future<int> updatePackage(
      int packageId, Map<String, dynamic> packageData) async {
    final db = await database;
    return await db.update(
      'packages',
      packageData,
      where: 'packageid = ?',
      whereArgs: [packageId],
    );
  }

  // Fetch all packages
  Future<List<Map<String, dynamic>>> getPackages() async {
    final db = await database;
    return await db.query('packages');
  }

  Future<void> deletePackage(int packageId) async {
    final db = await database;

    // Delete bookings associated with the package
    await db.delete(
      'weddingbook',
      where: 'package_id = ?',
      whereArgs: [packageId],
    );

    // Delete the package itself
    await db.delete(
      'packages',
      where: 'packageid = ?',
      whereArgs: [packageId],
    );
  }

  Future<int> updateWeddingBooking(
      int bookingId, Map<String, dynamic> bookingData) async {
    final db = await database;
    return await db.update(
      'weddingbook',
      bookingData,
      where: 'bookid = ?',
      whereArgs: [bookingId],
    );
  }

  //check date availability
  Future<List<DateTime>> getBookedEventDates() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'weddingbook',
      columns: ['eventdate'],
    );

    return List.generate(maps.length, (i) {
      return DateTime.parse(maps[i]['eventdate']);
    });
  }

  Future<bool> isDateTimeBooked(String date, String time) async {
    final db = await database; // Correctly gets the database instance
    final result = await db.query(
      'weddingbook',
      where: 'eventdate = ? AND eventtime = ?',
      whereArgs: [date, time],
    );
    return result.isNotEmpty;
  }

  Future<bool> checkIfBookingExists(int userId, int packageId,
      {int? bookingId}) async {
    final db = await database;

    print(
        'Checking if booking exists for userId: $userId, packageId: $packageId, excluding bookingId: $bookingId');

    // If bookingId is provided, exclude that booking from the check (for edits).
    final result = await db.query(
      'weddingbook',
      where:
          'user_id = ? AND package_id = ? AND (bookid != ? OR bookid IS NULL)',
      whereArgs: [
        userId,
        packageId,
        bookingId ?? -1
      ], // Use -1 when bookingId is null to avoid conflicts
    );

    print('Query result: $result'); // Debug statement to check the query result

    return result.isNotEmpty;
  }

  Future<void> updateUserDetails(int userId, String name, String email,
      String phone, String? password) async {
    final db = await database;

    // Build the update data
    final data = {
      'name': name,
      'email': email,
      'phone': phone,
    };

    // Add password to the update data only if it's not null or empty
    if (password != null && password.isNotEmpty) {
      data['password'] = password;
    }

    // Update the user in the database
    await db.update(
      'users', // Replace with your table name
      data, // Data to update
      where: 'userid = ?', // WHERE clause
      whereArgs: [userId], // User's ID
    );
  }

  Future<Map<String, dynamic>?> getUserDetails(int userId) async {
    final db = await database;
    final result = await db.query(
      'users', // Replace with your user table name
      where: 'userid = ?', // Replace with your user ID column name
      whereArgs: [userId],
    );
    return result.isNotEmpty ? result.first : null;
  }

  Future<bool> doesUsernameExist(String username) async {
    final db = await database;
    final result = await db.query(
      'users',
      where: 'username = ?',
      whereArgs: [username],
    );
    return result.isNotEmpty;
  }

  Future<int> insertReview(Map<String, dynamic> reviewData) async {
    final db = await database;
    return await db.insert('reviews', reviewData);
  }

  Future<List<Map<String, dynamic>>> getReviewsByPackage(int packageId) async {
    final db = await database;
    return await db.query(
      'reviews',
      where: 'package_id = ?',
      whereArgs: [packageId],
      orderBy: 'timestamp DESC',
    );
  }

  // Check if a user has already reviewed this package
  Future<bool> hasUserReviewedPackage(int userId, int packageId) async {
    final db = await database;

    final result = await db.query(
      'reviews',
      where: 'user_id = ? AND package_id = ?',
      whereArgs: [userId, packageId],
    );

    return result.isNotEmpty;
  }

  Future<double> getAverageRating(int packageId) async {
    final db = await database;
    final result = await db.rawQuery(
        'SELECT AVG(rating) as avg_rating FROM reviews WHERE package_id = ?',
        [packageId]);
    return result.first['avg_rating'] != null
        ? result.first['avg_rating'] as double
        : 0.0;
  }

  Future<List<Map<String, dynamic>>> getAllReviews() async {
    final db = await database;
    return db.query(
      'reviews',
      orderBy: 'timestamp DESC',
    );
  }

  Future<int> deleteReview(int reviewId) async {
    final db = await database;
    return await db.delete(
      'reviews',
      where: 'reviewid = ?',
      whereArgs: [reviewId],
    );
  }
}
