// lib/widgets/event_card.dart
import 'package:flutter/material.dart';

class EventCard extends StatelessWidget {
  final String title;
  final String location;
  final String image;
  final VoidCallback onTap;

  const EventCard({Key? key, required this.title, required this.location, required this.image, required this.onTap}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Card(
        child: Column(
          children: [
            Image.network(image),
            ListTile(
              title: Text(title),
              subtitle: Text(location),
            ),
          ],
        ),
      ),
    );
  }
}
