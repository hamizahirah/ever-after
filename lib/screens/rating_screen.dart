import 'package:flutter/material.dart';
import '../db/database_helper.dart';

class RatingsAndReviewsPage extends StatefulWidget {
  final String username;
  final int userId;

  const RatingsAndReviewsPage({
    Key? key,
    required this.username,
    required this.userId,
  }) : super(key: key);

  @override
  State<RatingsAndReviewsPage> createState() => _RatingsAndReviewsPageState();
}

class _RatingsAndReviewsPageState extends State<RatingsAndReviewsPage> {
  final dbHelper = DatabaseHelper();
  final TextEditingController _reviewController = TextEditingController();

  int _selectedRating = 0;

  List<Map<String, dynamic>> _bookedPackages = [];
  List<Map<String, dynamic>> _reviews = [];
  List<Map<String, dynamic>> _allPackages = [];

  int? _writePackageId;
  String? _writePackageName;

  int? _viewFilterPackageId;
  String _viewFilterLabel = "All Packages";

  @override
  void initState() {
    super.initState();
    _loadInitialData();
  }

  Future<void> _loadInitialData() async {
    await _fetchBookedPackages();
    await _fetchAllPackages(); // <-- ADD THIS HERE
    await _fetchFilteredReviews();
  }

  // Fetch packages user purchased
  Future<void> _fetchBookedPackages() async {
    final packages = await dbHelper.getUserWeddingBookings(widget.username);

    setState(() {
      _bookedPackages = packages;
    });
  }

  Future<void> _fetchAllPackages() async {
    final data = await dbHelper.getPackages(); // fetch ALL packages
    setState(() {
      _allPackages = data;
    });
  }

  // Fetch reviews based on filter
  Future<void> _fetchFilteredReviews() async {
    List<Map<String, dynamic>> data;

    if (_viewFilterPackageId == null) {
      data = await dbHelper.getAllReviews();
    } else {
      data = await dbHelper.getReviewsByPackage(_viewFilterPackageId!);
    }

    setState(() {
      _reviews = data;
    });
  }

  // Submit review
  Future<void> _submitReview() async {
    if (_writePackageId == null) {
      _showSnack("Select a package to review.");
      return;
    }
    if (_selectedRating == 0) {
      _showSnack("Please give a rating.");
      return;
    }
    if (_reviewController.text.isEmpty) {
      _showSnack("Please write a review.");
      return;
    }

    final timestamp = DateTime.now().toString();

    final result = await dbHelper.insertReview({
      'package_id': _writePackageId!,
      'package_name': _writePackageName!,
      'user_id': widget.userId,
      'username': widget.username,
      'rating': _selectedRating,
      'review': _reviewController.text,
      'timestamp': timestamp,
    });

    if (result > 0) {
      _showSnack("Review submitted!");
      _reviewController.clear();
      setState(() => _selectedRating = 0);
      await _fetchFilteredReviews();
    } else {
      _showSnack("Failed to save review.");
    }
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg)),
    );
  }

  Color _ratingColor(int rating) {
    switch (rating) {
      case 1:
        return Colors.red;
      case 2:
        return Colors.orange;
      case 3:
        return Colors.yellow.shade700;
      case 4:
        return Colors.lightGreen;
      case 5:
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeColor = const Color.fromARGB(255, 140, 95, 150);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Ratings", style: TextStyle(color: Colors.white)),
        backgroundColor: themeColor,
      ),
      backgroundColor: const Color(0xFFF8ECFF),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // WRITE REVIEW DROPDOWN
            const Text("Write Review For:",
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),

            DropdownButtonFormField<int>(
              value: _writePackageId,
              items: _bookedPackages.map((pkg) {
                return DropdownMenuItem<int>(
                  value: pkg['package_id'],
                  child: Text(pkg['package_name'] ?? "Unnamed Package"),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _writePackageId = value;

                  final selected = _bookedPackages.firstWhere(
                    (pkg) => pkg['package_id'] == value,
                  );

                  _writePackageName = selected['package_name'];
                });
              },
              decoration: _dropdownDecoration(),
            ),

            const SizedBox(height: 20),

            // STAR RATING
            const Text("Your Rating:",
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),

            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(5, (i) {
                return GestureDetector(
                  onTap: () => setState(() => _selectedRating = i + 1),
                  child: Icon(
                    Icons.star_rounded,
                    size: 35,
                    color:
                        i < _selectedRating ? Colors.amber : Colors.grey[300],
                  ),
                );
              }),
            ),

            const SizedBox(height: 15),

            // REVIEW INPUT
            TextField(
              controller: _reviewController,
              maxLines: 3,
              decoration: InputDecoration(
                labelText: "Write your review",
                filled: true,
                fillColor: Colors.white,
                border:
                    OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),

            const SizedBox(height: 12),

            Center(
              child: ElevatedButton(
                onPressed: _submitReview,
                style: ElevatedButton.styleFrom(
                  backgroundColor: themeColor,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 35, vertical: 12),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                ),
                child: const Text("Submit", style: TextStyle(fontSize: 16)),
              ),
            ),

            const SizedBox(height: 25),
            const Divider(thickness: 1.2),

            // VIEW FILTER
            const Text("View Reviews For:",
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),

            DropdownButtonFormField<int?>(
              value: _viewFilterPackageId,
              items: [
                const DropdownMenuItem<int?>(
                  value: null,
                  child: Text("All Packages"),
                ),
                ..._allPackages.map((pkg) {
                  return DropdownMenuItem<int?>(
                    value: pkg['packageid'], // FIXED
                    child: Text(pkg['name'] ?? "Unnamed Package"),
                  );
                })
              ],
              onChanged: (value) {
                setState(() {
                  _viewFilterPackageId = value;
                });
                _fetchFilteredReviews();
              },
              decoration: _dropdownDecoration(),
            ),

            const SizedBox(height: 25),

            const Text("User Reviews",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),

            _reviews.isEmpty
                ? const Center(
                    child: Padding(
                      padding: EdgeInsets.all(20),
                      child: Text("No reviews yet."),
                    ),
                  )
                : Column(
                    children: _reviews.map((r) {
                      return Card(
                        margin: const EdgeInsets.symmetric(vertical: 6),
                        elevation: 2,
                        child: ListTile(
                          leading: Icon(
                            Icons.star_rounded,
                            size: 30,
                            color: _ratingColor(r['rating'] ?? 0),
                          ),
                          title: Text(
                            r['review'] ?? "(No review text)",
                            style: const TextStyle(fontSize: 16),
                          ),
                          subtitle: Text(
                            "${r['username'] ?? 'Unknown User'} • ${r['timestamp'] ?? '-'}",
                            style: const TextStyle(fontSize: 13),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
          ],
        ),
      ),
    );
  }

  InputDecoration _dropdownDecoration() {
    return InputDecoration(
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
    );
  }
}
