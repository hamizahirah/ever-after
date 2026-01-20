class User {
  final int?
      userid; // Nullable for new users before being assigned in the database
  final String name;
  final String username;
  final String phone;
  final String address;
  final String email;
  final String password;
  final String status; // Default to 'active'
  final List<Map<String, dynamic>>
      registeredBookings; // List of user's bookings

  User({
    this.userid, // Nullable for new users
    required this.name,
    required this.username,
    required this.phone,
    required this.address,
    required this.email,
    required this.password,
    this.status = 'active', // Default value
    this.registeredBookings = const [], // Default to an empty list
  });

  /// Convert User to a Map for database insertion
  Map<String, dynamic> toMap() {
    return {
      'userid': userid,
      'name': name,
      'username': username,
      'phone': phone,
      'address': address,
      'email': email,
      'password': password,
      'status': status,
    };
  }

  /// Create a User object from a Map (database record) with optional bookings
  factory User.fromMap(Map<String, dynamic> map,
      [List<Map<String, dynamic>>? bookings]) {
    return User(
      userid: map['userid'] as int?,
      name: map['name'] as String,
      username: map['username'] as String,
      phone: map['phone'] as String,
      address: map['address'] as String,
      email: map['email'] as String,
      password: map['password'] as String,
      status: map['status'] as String? ?? 'active',
      registeredBookings: bookings ?? [], // Populate bookings if provided
    );
  }
}
