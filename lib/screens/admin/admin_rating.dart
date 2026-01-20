import 'package:flutter/material.dart';
import 'package:weddingapp_nisa/db/database_helper.dart';

class AdminRatingsPage extends StatefulWidget {
  const AdminRatingsPage({super.key});

  @override
  State<AdminRatingsPage> createState() => _AdminRatingsPageState();
}

class _AdminRatingsPageState extends State<AdminRatingsPage> {
  final dbHelper = DatabaseHelper();
  List<Map<String, dynamic>> _reviews = [];

  @override
  void initState() {
    super.initState();
    _loadReviews();
  }

  Future<void> _loadReviews() async {
    final data = await dbHelper.getAllReviews();
    setState(() => _reviews = data);
  }

  Future<void> _deleteReview(int id) async {
    await dbHelper.deleteReview(id);
    await _loadReviews();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Review deleted")),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Manage Ratings"),
        backgroundColor: Colors.purple,
      ),
      body: _reviews.isEmpty
          ? const Center(child: Text("No reviews available"))
          : ListView.builder(
              itemCount: _reviews.length,
              itemBuilder: (context, index) {
                final r = _reviews[index];

                return Card(
                  margin: const EdgeInsets.all(8),
                  child: ListTile(
                    leading: Icon(
                      Icons.star,
                      size: 30,
                      color: Colors.amber,
                    ),
                    title: Text(
                      r['review'] ?? "(No text)",
                      style: const TextStyle(fontSize: 16),
                    ),
                    subtitle: Text(
                      "${r['username']} • ${r['package_name']} • ${r['timestamp']}",
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () => _deleteReview(r['reviewid']),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
