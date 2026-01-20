class Package {
  final int id;
  final String name;
  final String image; // Comma-separated paths for images
  final String mainMenu; // Main menu items
  final String sides; // Side dishes
  final String mainTable; // Main table details
  final String inclusions; // Additional inclusions
  final String prices; // Serialized pax and prices (as a string)

  Package({
    required this.id,
    required this.name,
    this.image = '', // Default to an empty string if no images provided
    required this.mainMenu,
    required this.sides,
    required this.mainTable,
    required this.inclusions,
    required this.prices,
  });

  /// Convert Package to a Map for database insertion
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'image': image, // Stored as a comma-separated string
      'main_menu': mainMenu,
      'sides': sides,
      'main_table': mainTable,
      'inclusions': inclusions,
      'prices': prices,
    };
  }

  /// Create a Package object from a Map (database record)
  factory Package.fromMap(Map<String, dynamic> map) {
    try {
      return Package(
        id: map['id'] as int,
        name: map['name'] as String,
        image: map['image'] as String? ?? '', // Handle potential null value
        mainMenu: map['main_menu'] as String,
        sides: map['sides'] as String,
        mainTable: map['main_table'] as String,
        inclusions: map['inclusions'] as String,
        prices: map['prices'] as String,
      );
    } catch (e) {
      throw Exception('Error parsing Package: $e');
    }
  }

  /// Validate Package data
  bool isValid() {
    return name.isNotEmpty && mainMenu.isNotEmpty && sides.isNotEmpty && mainTable.isNotEmpty;
  }

  /// Get the default image (first image) for display purposes
  String get defaultImage {
    final images = image.split(',');
    return images.isNotEmpty ? images[0] : ''; // Return the first image or empty string
  }
}