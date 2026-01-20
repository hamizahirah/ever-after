import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:weddingapp_nisa/db/database_helper.dart';
import 'package:weddingapp_nisa/screens/booking_form_screen.dart'; // Import the BookingFormScreen
import 'package:weddingapp_nisa/screens/home_screen.dart';

class BookedPackagesScreen extends StatefulWidget {
  final int userId;
  final String username;

  const BookedPackagesScreen({
    Key? key,
    required this.userId,
    required this.username,
  }) : super(key: key);

  @override
  State<BookedPackagesScreen> createState() => _BookedPackagesScreenState();
}

class _BookedPackagesScreenState extends State<BookedPackagesScreen> {
  final _dbHelper = DatabaseHelper();
  List<Map<String, dynamic>> bookedPackages = [];

  @override
  void initState() {
    super.initState();
    _fetchBookedPackages(); // Fetch the booked packages when the screen loads
  }

  // Fetch booked packages from the database
  void _fetchBookedPackages() async {
  try {
    final bookings = await _dbHelper.getUserWeddingBookings(widget.username);
    setState(() {
      bookedPackages = bookings;
    });
  } catch (e) {
    print('Error fetching bookings: $e');
    setState(() {
      bookedPackages = [];
    });
  }
}

  void _showDeleteConfirmationDialog(int bookingId) async {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Delete Booking'),
          content: const Text('Are you sure you want to delete this booking?'),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(); // Close the dialog
              },
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                _deleteBooking(bookingId); // Delete the booking if confirmed
                Navigator.of(context).pop(); // Close the dialog
              },
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
  }

  void _deleteBooking(int bookingId) async {
    final db = await _dbHelper.database;

    await db.delete(
      'weddingbook',
      where: 'bookid = ?',
      whereArgs: [bookingId],
    );

    _fetchBookedPackages(); // Refresh the list after deletion
  }

  @override
Widget build(BuildContext context) {
  return Scaffold(
    appBar: AppBar(
      title: const Text('Booked Packages'),
      leading: IconButton(
        icon: const Icon(Icons.arrow_back),
        onPressed: () {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => HomeScreen(
                username: widget.username,
                userId: widget.userId,
              ),
            ),
          );
        },
      ),
    ),
    body: bookedPackages.isEmpty
        ? const Center(child: Text('No packages booked.'))
        : ListView.builder(
            itemCount: bookedPackages.length,
            itemBuilder: (context, index) {
              final bookedPackage = bookedPackages[index];

              // Safely get package_id and handle null cases
              final packageId = bookedPackage['package_id'];
              final numGuests = bookedPackage['numguest'];

              // Parse values safely
              final parsedPackageId = packageId != null 
                  ? (packageId is int ? packageId : int.tryParse(packageId.toString()) ?? 0)
                  : 0;
              
              final guests = numGuests != null 
                  ? (numGuests is int ? numGuests : int.tryParse(numGuests.toString()) ?? 0)
                  : 0;

              // Parse dates safely using null-aware operators
              final eventDate = bookedPackage['eventdate'] ?? '';
              final eventTime = bookedPackage['eventtime'] ?? '';
              final bookDate = bookedPackage['bookdate'] ?? '';  // Changed from bookingdate
              final bookTime = bookedPackage['booktime'] ?? '';  // Changed from bookingtime

              // Parse the dates
              DateTime? parsedEventDate;
              DateTime? parsedBookDate;
              TimeOfDay? parsedEventTime;
              TimeOfDay? parsedBookTime;

              try {
                if (eventDate.isNotEmpty) {
                  parsedEventDate = DateFormat('yyyy-MM-dd').parse(eventDate);
                }
                if (bookDate.isNotEmpty) {
                  parsedBookDate = DateFormat('yyyy-MM-dd').parse(bookDate);
                }
                if (eventTime.isNotEmpty) {
                  parsedEventTime = _parseTime(eventTime);
                }
                if (bookTime.isNotEmpty) {
                  parsedBookTime = _parseTime(bookTime);
                }
              } catch (e) {
                print('Error parsing dates: $e');
              }

              // Set default times if parsing failed
              parsedEventTime ??= const TimeOfDay(hour: 12, minute: 0);
              parsedBookTime ??= const TimeOfDay(hour: 12, minute: 0);

              return Card(
                margin: const EdgeInsets.all(8.0),
                child: ListTile(
                  leading: const Icon(Icons.event),
                  title: Text(
                    bookedPackage['weddingpackage'] ?? 'No Package Name',
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Event Date: $eventDate'),
                      Text('Event Time: $eventTime'),
                      Text('Number of Guests: $guests'),
                    ],
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit),
                        onPressed: () async {
                          final result = await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => BookingFormScreen(
                                packageId: parsedPackageId,
                                weddingPackage: bookedPackage['weddingpackage'] ?? '',
                                packagePrice: bookedPackage['packageprice'] ?? '0',
                                userId: widget.userId,
                                username: widget.username,
                                initialEventDate: parsedEventDate,
                                initialEventTime: parsedEventTime,
                                initialBookingDate: parsedBookDate,
                                initialBookingTime: parsedBookTime,
                                initialGuests: guests,
                                bookingId: bookedPackage['bookid'],
                              ),
                            ),
                          );

                          if (result == true) {
                            _fetchBookedPackages();
                          }
                        },
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete),
                        onPressed: () => _showDeleteConfirmationDialog(
                            bookedPackage['bookid']),
                      ),
                    ],
                  ),
                  isThreeLine: true,
                ),
              );
            },
          ),
  );
}

  // Helper function to parse time strings
  TimeOfDay? _parseTime(String timeString) {
    try {
      final parsedTime = DateFormat.jm().parse(timeString);
      return TimeOfDay(hour: parsedTime.hour, minute: parsedTime.minute);
    } catch (e) {
      return null;
    }
  }
}
