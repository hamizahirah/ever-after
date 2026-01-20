import 'package:flutter/material.dart';
import 'package:weddingapp_nisa/db/database_helper.dart';

class PaymentScreen extends StatefulWidget {
  final String weddingPackage;
  final double packagePrice;
  final int numGuests;
  final Map<String, dynamic> bookingData;

  const PaymentScreen({
    Key? key,
    required this.weddingPackage,
    required this.packagePrice,
    required this.numGuests,
    required this.bookingData,
  }) : super(key: key);

  @override
  _PaymentScreenState createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  bool isLoading = false;
  final _dbHelper = DatabaseHelper();

  @override
  Widget build(BuildContext context) {
    final totalAmount = widget.packagePrice * (widget.numGuests);

    return WillPopScope(
      onWillPop: () async {
        // Show confirmation dialog when user tries to go back
        final shouldPop = await showDialog<bool>(
          context: context,
          builder: (context) {
            return AlertDialog(
              title: const Text('Cancel Payment?'),
              content: const Text(
                  'Are you sure you want to cancel the booking process?'),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(false),
                  child: const Text('No'),
                ),
                TextButton(
                  onPressed: () => Navigator.of(context).pop(true),
                  child: const Text('Yes'),
                ),
              ],
            );
          },
        );
        return shouldPop ?? false;
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Payment Details'),
        ),
        body: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Card(
                  elevation: 4,
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Booking Summary',
                          style:
                              Theme.of(context).textTheme.titleLarge?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                        ),
                        const SizedBox(height: 20),
                        _buildInfoRow(
                            'Wedding Package:', widget.weddingPackage),
                        _buildInfoRow('Package Price (Per 100 Pax):',
                            'RM${widget.packagePrice.toStringAsFixed(2)}'),
                        _buildInfoRow(
                            'Number of Guests:', widget.numGuests.toString()),
                        const Divider(height: 30),
                        _buildInfoRow(
                            'Event Date:', widget.bookingData['eventdate']),
                        _buildInfoRow(
                            'Event Time:', widget.bookingData['eventtime']),
                        const Divider(height: 30),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Total Amount:',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                            ),
                            Text(
                              'RM${totalAmount.toStringAsFixed(2)}',
                              style: Theme.of(context)
                                  .textTheme
                                  .titleMedium
                                  ?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: Theme.of(context).primaryColor,
                                  ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                if (isLoading)
                  const Center(child: CircularProgressIndicator())
                else
                  ElevatedButton(
                    onPressed: _processPayment,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    child: const Text(
                      'Confirm and Pay',
                      style: TextStyle(fontSize: 16),
                    ),
                  ),
                const SizedBox(height: 16),
                Text(
                  'By clicking Confirm and Pay, you agree to our terms and conditions.',
                  style: Theme.of(context).textTheme.bodySmall,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 16),
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _processPayment() async {
    setState(() {
      isLoading = true;
    });

    try {
      // Simulate payment processing
      await Future.delayed(const Duration(seconds: 2));

      // Save booking to database
      final bookingId = await _dbHelper.insertWeddingBook(widget.bookingData);

      if (bookingId > 0) {
        // SQLite returns the row ID of the inserted row
        setState(() {
          isLoading = false;
        });
        _showPaymentConfirmationDialog();
      } else {
        setState(() {
          isLoading = false;
        });
        _showPaymentErrorDialog('Failed to save booking. Please try again.');
      }
    } catch (e) {
      setState(() {
        isLoading = false;
      });
      _showPaymentErrorDialog('Error processing payment: ${e.toString()}');
    }
  }

  void _showPaymentConfirmationDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Booking Confirmed'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.check_circle_outline,
                color: Colors.green,
                size: 50,
              ),
              const SizedBox(height: 16),
              const Text(
                'Your payment has been processed successfully and your booking has been confirmed.',
                textAlign: TextAlign.center,
              ),
            ],
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                // Pop all the way back to the booking list screen
                Navigator.of(context).pop(); // Close dialog
                Navigator.of(context).pop(); // Close payment screen
                Navigator.of(context).pop(); // Close booking form
              },
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  }

  void _showPaymentErrorDialog(String errorMessage) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Payment Error'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline,
                color: Colors.red,
                size: 50,
              ),
              const SizedBox(height: 16),
              Text(
                errorMessage,
                textAlign: TextAlign.center,
              ),
            ],
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(); // Close the dialog
              },
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  }
}
