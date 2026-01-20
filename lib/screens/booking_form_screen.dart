import 'package:flutter/material.dart';
import 'package:weddingapp_nisa/db/database_helper.dart';
import 'package:intl/intl.dart';
import 'package:weddingapp_nisa/screens/payment_screen.dart'; // Import the PaymentScreen
//import 'package:letsrun2/screens/booking_packages_screen.dart';

class BookingFormScreen extends StatefulWidget {
  final int packageId;
  final String weddingPackage;
  final String packagePrice;
  final int userId;
  final String username;
  final DateTime? initialEventDate; // Nullable
  final TimeOfDay? initialEventTime; // Nullable
  final DateTime? initialBookingDate; // Nullable
  final TimeOfDay? initialBookingTime; // Nullable
  final int? initialGuests; // Nullable
  final int? bookingId; // Add bookingId here

  const BookingFormScreen({
    Key? key,
    required this.packageId,
    required this.weddingPackage,
    required this.packagePrice,
    required this.userId,
    required this.username,
    this.initialEventDate,
    this.initialEventTime,
    this.initialBookingDate,
    this.initialBookingTime,
    this.initialGuests,
    this.bookingId, // Add it as optional
  }) : super(key: key);

  @override
  State<BookingFormScreen> createState() => _BookingFormScreenState();
}

class _BookingFormScreenState extends State<BookingFormScreen> {
  final _dbHelper = DatabaseHelper();
  final _formKey = GlobalKey<FormState>(); // Form key for validation

  DateTime _eventDate = DateTime.now();
  TimeOfDay _eventTime = TimeOfDay.now();
  DateTime _bookDate = DateTime.now();
  TimeOfDay _bookTime = TimeOfDay.now();
  int? _selectedGuests; // Dropdown value

  List<DateTime> _bookedDates = [];
  final List<int> _guestOptions = [100, 200, 300, 500, 1000];

  @override
  void initState() {
    super.initState();
    _fetchBookedDates();
    print('packageId: ${widget.packageId}');
    print('userId: ${widget.userId}');

    if (widget.initialEventDate != null) {
      _eventDate = widget.initialEventDate!;
    }
    if (widget.initialEventTime != null) {
      _eventTime = widget.initialEventTime!;
    }
    if (widget.initialBookingDate != null) {
      _bookDate = widget.initialBookingDate!;
    }
    if (widget.initialBookingTime != null) {
      _bookTime = widget.initialBookingTime!;
    }
    if (widget.initialGuests != null) {
      _selectedGuests = widget.initialGuests;
    }
  }

  // Pick event date from DatePicker
  Future<void> _pickEventDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _eventDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
      selectableDayPredicate: (DateTime date) {
        // Disable past dates
        if (date.isBefore(DateTime.now().subtract(const Duration(days: 1)))) {
          return false;
        }
        // Disable booked dates
        for (var bookedDate in _bookedDates) {
          if (date.year == bookedDate.year &&
              date.month == bookedDate.month &&
              date.day == bookedDate.day) {
            return false;
          }
        }
        return true;
      },
    );
    if (picked != null) {
      setState(() {
        _eventDate = picked;
      });
    }
  }

  Future<void> _fetchBookedDates() async {
    final bookedDates = await _dbHelper.getBookedEventDates();
    setState(() {
      _bookedDates = bookedDates;
    });
  }

  // Pick event time from TimePicker
  Future<void> _pickEventTime() async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _eventTime,
    );
    if (picked != null) {
      setState(() {
        _eventTime = picked;
      });
    }
  }

  // Pick booking date from DatePicker
  Future<void> _pickBookDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _bookDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
      selectableDayPredicate: (DateTime date) {
        // Disable past dates
        if (date.isBefore(DateTime.now().subtract(const Duration(days: 1)))) {
          return false;
        }
        // Disable booked dates
        for (var bookedDate in _bookedDates) {
          if (date.year == bookedDate.year &&
              date.month == bookedDate.month &&
              date.day == bookedDate.day) {
            return false;
          }
        }
        return true;
      },
    );
    if (picked != null) {
      setState(() {
        _bookDate = picked;
      });
    }
  }

  // Pick booking time from TimePicker
  Future<void> _pickBookTime() async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _bookTime,
    );
    if (picked != null) {
      setState(() {
        _bookTime = picked;
      });
    }
  }

  Future<void> _saveBooking() async {
    if (!_formKey.currentState!.validate()) return;

    // Validate event datetime is after booking datetime
    if (_eventDate.isBefore(_bookDate) ||
        (_eventDate.isAtSameMomentAs(_bookDate) &&
            _eventTime.hour < _bookTime.hour) ||
        (_eventDate.isAtSameMomentAs(_bookDate) &&
            _eventTime.hour == _bookTime.hour &&
            _eventTime.minute < _bookTime.minute)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text(
                'Event date and time cannot be before booking date and time.')),
      );
      return;
    }

    final isBooked = await _dbHelper.isDateTimeBooked(
      DateFormat('yyyy-MM-dd').format(_eventDate),
      _eventTime.format(context),
    );

    if (isBooked) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
              'This date and time is already booked. Please choose another.'),
        ),
      );
      return;
    }

    final bookingData = {
      'user_id': widget.userId,
      'bookdate': DateFormat('yyyy-MM-dd').format(_bookDate),
      'booktime': _bookTime.format(context),
      'eventdate': DateFormat('yyyy-MM-dd').format(_eventDate),
      'eventtime': _eventTime.format(context),
      'package_id': widget.packageId,
      'weddingpackage': widget.weddingPackage,
      'numguest': _selectedGuests.toString(),
      'packageprice': widget.packagePrice,
    };

    try {
      if (widget.bookingId != null) {
        // Update existing booking
        await _dbHelper.updateWeddingBooking(
          widget.bookingId!, // Use the actual booking ID
          bookingData,
        );

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Booking Updated Successfully!')),
        );
        // Pop back to previous screen instead of pushing new screen
        Navigator.pop(context, true); // Pass true to indicate successful update
      } else {
        // Navigate to payment page for new bookings
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => PaymentScreen(
              weddingPackage: widget.weddingPackage,
              packagePrice: double.parse(widget.packagePrice),
              numGuests: _selectedGuests!,
              bookingData: bookingData, // Pass the booking data
            ),
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Error saving booking. Please try again.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Fill Booking Details')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey, // Wrap inputs in a Form widget
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Wedding Package: ${widget.weddingPackage}',
                  style: const TextStyle(fontSize: 18),
                ),
                const SizedBox(height: 10),

                // Event Date
                TextFormField(
                  readOnly: true,
                  decoration: const InputDecoration(
                    labelText: 'Event Date',
                    icon: Icon(Icons.calendar_today),
                  ),
                  onTap: _pickEventDate,
                  controller: TextEditingController(
                    text: DateFormat('yyyy-MM-dd').format(_eventDate),
                  ),
                ),
                const SizedBox(height: 10),

                // Event Time
                TextFormField(
                  readOnly: true,
                  decoration: const InputDecoration(
                    labelText: 'Event Time',
                    icon: Icon(Icons.access_time),
                  ),
                  onTap: _pickEventTime,
                  controller: TextEditingController(
                    text: _eventTime.format(context),
                  ),
                ),
                const SizedBox(height: 10),

                // Dropdown for Guests
                DropdownButtonFormField<int>(
                  value: _selectedGuests,
                  decoration: const InputDecoration(
                    labelText: 'Number of Guests',
                    icon: Icon(Icons.people),
                  ),
                  items: _guestOptions.map((int guests) {
                    return DropdownMenuItem<int>(
                      value: guests,
                      child: Text('$guests'),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      _selectedGuests = value;
                    });
                  },
                  validator: (value) =>
                      value == null ? 'Please select a number of guests' : null,
                ),
                const SizedBox(height: 10),

                // Booking Date
                TextFormField(
                  readOnly: true,
                  decoration: const InputDecoration(
                    labelText: 'Booking Date',
                    icon: Icon(Icons.calendar_today),
                  ),
                  onTap: _pickBookDate,
                  controller: TextEditingController(
                    text: DateFormat('yyyy-MM-dd').format(_bookDate),
                  ),
                ),
                const SizedBox(height: 10),

                // Booking Time
                TextFormField(
                  readOnly: true,
                  decoration: const InputDecoration(
                    labelText: 'Booking Time',
                    icon: Icon(Icons.access_time),
                  ),
                  onTap: _pickBookTime,
                  controller: TextEditingController(
                    text: _bookTime.format(context),
                  ),
                ),
                const SizedBox(height: 20),

                // Submit Button
                ElevatedButton(
                  onPressed: _saveBooking,
                  child: const Text('Save Booking'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
