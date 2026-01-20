import 'package:flutter/material.dart';
import 'package:weddingapp_nisa/db/database_helper.dart';

class ManageUsers extends StatefulWidget {
  const ManageUsers({Key? key}) : super(key: key);

  @override
  State<ManageUsers> createState() => _ManageUsersState();
}

class _ManageUsersState extends State<ManageUsers> {
  final DatabaseHelper _dbHelper = DatabaseHelper();

  // Show the Update User Dialog
  void _showUpdateDialog(BuildContext context, Map<String, dynamic> user) {
    TextEditingController emailController =
        TextEditingController(text: user['email']);
    TextEditingController phoneController =
        TextEditingController(text: user['phone']);

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Update User: ${user['username']}'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: emailController,
                decoration: const InputDecoration(labelText: 'Email'),
              ),
              TextField(
                controller: phoneController,
                decoration: const InputDecoration(labelText: 'Phone'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context); // Close the dialog
              },
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () async {
                // Get updated values
                String updatedEmail = emailController.text;
                String updatedPhone = phoneController.text;

                // Perform the update in the database
                await _dbHelper.updateUser(
                  user['userid'], // Use userid to identify the user
                  updatedEmail,
                  updatedPhone,
                );

                // Close the dialog and refresh the UI
                Navigator.pop(context);
                setState(() {}); // Refresh the list
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('User updated successfully')),
                );
              },
              child: const Text('Update'),
            ),
          ],
        );
      },
    );
  }

  // Delete User method
  void _deleteUser(int userId) async {
    // Delete the user's booking first
    await _dbHelper.deleteUserWeddingBookings(userId);

    // Now delete the user
    await _dbHelper.deleteUser(userId);

    // Refresh the UI after deletion
    setState(() {});

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
          content: Text('User and their booking deleted successfully')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Manage Users')),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        // Fetch user data
        future: _dbHelper.getUsers(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return const Center(child: Text('Error loading users'));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No users found'));
          } else {
            final users = snapshot.data!;
            return ListView.builder(
              itemCount: users.length,
              itemBuilder: (context, index) {
                final user = users[index];
                return ListTile(
                  title: Text(user['username']),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Email: ${user['email']}'),
                      Text('Phone: ${user['phone']}'),
                      FutureBuilder<List<Map<String, dynamic>>>(
                        future: _dbHelper.getUserWeddingBookings(user['username']),
                        builder: (context, bookingSnapshot) {
                          if (bookingSnapshot.connectionState ==
                              ConnectionState.waiting) {
                            return const Text('Loading bookings...');
                          } else if (bookingSnapshot.hasError) {
                            return const Text('Error loading bookings');
                          } else if (!bookingSnapshot.hasData ||
                              bookingSnapshot.data!.isEmpty) {
                            return const Text('No bookings found');
                          } else {
                            final bookings = bookingSnapshot.data!;
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: bookings.map((booking) {
                                return Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('Package: ${booking['package_name']}'),
                                    Text('Booking Date: ${booking['bookdate']}'),
                                    Text('Booking Time: ${booking['booktime']}'),
                                    Text('Event Date: ${booking['eventdate']}'),
                                    Text('Event Time: ${booking['eventtime']}'),
                                    Text('Guests: ${booking['numguest']}'),
                                    const Divider(),
                                  ],
                                );
                              }).toList(),
                            );
                          }
                        },
                      ),
                    ],
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Edit Icon
                      IconButton(
                        icon: const Icon(Icons.edit),
                        onPressed: () {
                          _showUpdateDialog(context, user);
                        },
                      ),
                      // Delete Icon
                      IconButton(
                        icon: const Icon(Icons.delete),
                        onPressed: () {
                          _deleteUser(user['userid']);
                        },
                      ),
                    ],
                  ),
                  onTap: () {
                    showDialog(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: Text('User Details: ${user['username']}'),
                        content: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text('Email: ${user['email']}'),
                            Text('Phone: ${user['phone']}'),
                            FutureBuilder<List<Map<String, dynamic>>>(
                              future: _dbHelper.getUserWeddingBookings(
                                  user['username']),
                              builder: (context, bookingSnapshot) {
                                if (bookingSnapshot.connectionState ==
                                    ConnectionState.waiting) {
                                  return const Text('Loading bookings...');
                                } else if (bookingSnapshot.hasError) {
                                  return const Text('Error loading bookings');
                                } else if (!bookingSnapshot.hasData ||
                                    bookingSnapshot.data!.isEmpty) {
                                  return const Text('No bookings found');
                                } else {
                                  final bookings = bookingSnapshot.data!;
                                  return Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: bookings.map((booking) {
                                      return Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                              'Package: ${booking['package_name']}'),
                                          Text(
                                              'Booking Date: ${booking['bookdate']}'),
                                          Text(
                                              'Booking Time: ${booking['booktime']}'),
                                          Text(
                                              'Event Date: ${booking['eventdate']}'),
                                          Text(
                                              'Event Time: ${booking['eventtime']}'),
                                          Text('Guests: ${booking['numguest']}'),
                                          const Divider(),
                                        ],
                                      );
                                    }).toList(),
                                  );
                                }
                              },
                            ),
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
    );
  }
}
