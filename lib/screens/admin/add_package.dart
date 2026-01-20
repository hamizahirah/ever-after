import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:weddingapp_nisa/db/database_helper.dart';
import 'dart:io';

class AddPackageScreen extends StatefulWidget {
  final Map<String, dynamic>? package;

  const AddPackageScreen({super.key, this.package});

  @override
  State<AddPackageScreen> createState() => _AddPackageScreenState();
}

class _AddPackageScreenState extends State<AddPackageScreen> {
  final GlobalKey<FormState> _addPackageFormKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  final TextEditingController _mainMenuController = TextEditingController();
  final TextEditingController _sidesController = TextEditingController();
  final TextEditingController _mainTableController = TextEditingController();
  final TextEditingController _inclusionsController = TextEditingController();
  List<File> _images = [];
  final _dbHelper = DatabaseHelper();

  @override
  void initState() {
    super.initState();
    if (widget.package != null) {
      final package = widget.package!;
      _nameController.text = package['name'];
      _priceController.text = package['prices'];
      _mainMenuController.text = package['main_menu'];
      _sidesController.text = package['sides'];
      _mainTableController.text = package['main_table'];
      _inclusionsController.text = package['inclusions'];

      String imageString = package['image'] ?? '';
      if (imageString.isNotEmpty) {
        _images = imageString
            .split(',')
            .where((path) => path.isNotEmpty)
            .map((path) => File(path))
            .toList();
      }
    }
  }

  Future<void> _pickImages() async {
    final ImagePicker picker = ImagePicker();
    final List<XFile>? pickedFiles = await picker.pickMultiImage();

    if (pickedFiles != null && pickedFiles.isNotEmpty) {
      setState(() {
        if (_images.length + pickedFiles.length > 2) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('You can upload up to 2 images only.')),
          );
        } else {
          _images.addAll(pickedFiles.map((file) => File(file.path)));
        }
      });
    }
  }

  void _savePackage() async {
    if (_addPackageFormKey.currentState!.validate()) {
      print("Form is valid, preparing to save package...");

      // Convert the input text with new lines to bullet points
      String formatWithBullets(String text) {
        return text
            .split('\n')
            .where((line) => line.isNotEmpty)
            .map((line) => '• $line')
            .join('\n');
      }

      String mainMenu = formatWithBullets(_mainMenuController.text);
      String sides = formatWithBullets(_sidesController.text);
      String mainTable = formatWithBullets(_mainTableController.text);
      String inclusions = formatWithBullets(_inclusionsController.text);

      // Convert image paths to a comma-separated string
      String imagePaths =
          _images.isNotEmpty ? _images.map((file) => file.path).join(',') : '';

      final packageData = {
        'name': _nameController.text,
        'prices': _priceController.text,
        'main_menu': mainMenu,
        'sides': sides,
        'main_table': mainTable,
        'inclusions': inclusions,
        'image': imagePaths, // Save image paths as a comma-separated string
      };

      print("Saving package data: $packageData");

      if (widget.package == null) {
        print("Inserting new package");
        await _dbHelper.insertPackage(packageData);
      } else {
        print("Updating existing package");
        await _dbHelper.updatePackage(
            widget.package!['packageid'], packageData);
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Package saved successfully')),
      );

      Navigator.pop(context);
    } else {
      print("Form is invalid");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.package == null ? 'Add Package' : 'Edit Package'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _addPackageFormKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Package Name'),
                validator: (value) =>
                    value!.isEmpty ? 'This field is required' : null,
              ),
              TextFormField(
                controller: _priceController,
                decoration:
                    const InputDecoration(labelText: 'Price Per 100 Pax'),
                validator: (value) =>
                    value!.isEmpty ? 'This field is required' : null,
              ),
              TextFormField(
                controller: _mainMenuController,
                decoration: const InputDecoration(labelText: 'Main Menu'),
                validator: (value) =>
                    value!.isEmpty ? 'This field is required' : null,
                maxLines: null, // Allow multiline
                keyboardType: TextInputType.multiline,
              ),
              TextFormField(
                controller: _sidesController,
                decoration: const InputDecoration(labelText: 'Sides'),
                validator: (value) =>
                    value!.isEmpty ? 'This field is required' : null,
                maxLines: null, // Allow multiline
                keyboardType: TextInputType.multiline,
              ),
              TextFormField(
                controller: _mainTableController,
                decoration: const InputDecoration(labelText: 'Main Table'),
                validator: (value) =>
                    value!.isEmpty ? 'This field is required' : null,
                maxLines: null, // Allow multiline
                keyboardType: TextInputType.multiline,
              ),
              TextFormField(
                controller: _inclusionsController,
                decoration: const InputDecoration(labelText: 'Inclusions'),
                validator: (value) =>
                    value!.isEmpty ? 'This field is required' : null,
                maxLines: null, // Allow multiline
                keyboardType: TextInputType.multiline,
              ),
              const SizedBox(height: 10),
              const Text('Package Images (max 2):'),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _images.map((image) {
                  return Stack(
                    children: [
                      Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey),
                          image: DecorationImage(
                            image: FileImage(image),
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                      Positioned(
                        right: 0,
                        top: 0,
                        child: GestureDetector(
                          onTap: () {
                            setState(() {
                              _images.remove(image);
                            });
                          },
                          child: const Icon(Icons.close, color: Colors.red),
                        ),
                      ),
                    ],
                  );
                }).toList(),
              ),
              ElevatedButton(
                onPressed: _images.length < 2 ? _pickImages : null,
                child: const Text('Upload Images'),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _savePackage,
                child: const Text('Save Package'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
