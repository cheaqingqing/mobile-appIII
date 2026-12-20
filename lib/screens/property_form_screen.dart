import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:flutter/material.dart';
import '../models/property.dart';
import '../services/api_service.dart';

class PropertyFormScreen extends StatefulWidget {
  final Property? property;

  const PropertyFormScreen({
    super.key,
    this.property,
  });

  @override
  State<PropertyFormScreen> createState() =>
      _PropertyFormScreenState();
}

class _PropertyFormScreenState
    extends State<PropertyFormScreen> {

  final titleController = TextEditingController();
  final descriptionController = TextEditingController();
  final priceController = TextEditingController();
  final addressController = TextEditingController();

  String type = 'house';
  String status = 'available';
  bool loading = false;

  bool get isEditing => widget.property != null;

  @override
  void initState() {
    super.initState();

    final property = widget.property;

    if (property != null) {
      titleController.text = property.title;
      descriptionController.text = property.description;
      priceController.text = property.price.toString();
      addressController.text = property.address;

      type = property.type;
      status = property.status;
    }
  }

  Future<void> saveProperty() async {
    if (titleController.text.trim().isEmpty ||
        priceController.text.trim().isEmpty ||
        addressController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fill in the required fields'),
        ),
      );
      return;
    }

    setState(() => loading = true);

    try {
      final data = {
        'title': titleController.text.trim(),
        'type': type,
        'description': descriptionController.text.trim(),
        'price': double.parse(priceController.text),
        'currency': 'KHR',
        'address': addressController.text.trim(),
        'status': status,
      };

      if (isEditing) {
        await ApiService.updateProperty(
          widget.property!.id,
          data,
        );

        if (selectedImages.isNotEmpty) {
          await ApiService.uploadPropertyImages(
            widget.property!.id,
            selectedImages.map((image) => image.path).toList(),
          );
        }
      } else {
        final propertyId =
            await ApiService.createProperty(data);

        if (selectedImages.isNotEmpty) {
          await ApiService.uploadPropertyImages(
            propertyId,
            selectedImages.map((image) => image.path).toList(),
          );
        }
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Property saved successfully'),
        ),
      );

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    } finally {
      if (mounted) {
        setState(() => loading = false);
      }
    }
  }

  @override
  void dispose() {
    titleController.dispose();
    descriptionController.dispose();
    priceController.dispose();
    addressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Property' : 'Add Property'),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: titleController,
              decoration: const InputDecoration(
                labelText: 'Property Title',
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 12),

            DropdownButtonFormField<String>(
              value: type,
              decoration: const InputDecoration(
                labelText: 'Property Type',
                border: OutlineInputBorder(),
              ),
              items: const [
                DropdownMenuItem(
                  value: 'house',
                  child: Text('House'),
                ),
                DropdownMenuItem(
                  value: 'room',
                  child: Text('Room'),
                ),
              ],
              onChanged: (value) {
                if (value != null) {
                  setState(() => type = value);
                }
              },
            ),

            const SizedBox(height: 12),

            TextField(
              controller: descriptionController,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: 'Description',
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 12),

            TextField(
              controller: priceController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                labelText: 'Price (KHR)',
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 12),

            TextField(
              controller: addressController,
              decoration: const InputDecoration(
                labelText: 'Address',
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 12),

            DropdownButtonFormField<String>(
              value: status,
              decoration: const InputDecoration(
                labelText: 'Availability',
                border: OutlineInputBorder(),
              ),
              items: const [
                DropdownMenuItem(
                  value: 'available',
                  child: Text('Available'),
                ),
                DropdownMenuItem(
                  value: 'rented',
                  child: Text('Rented'),
                ),
              ],
              onChanged: (value) {
                if (value != null) {
                  setState(() => status = value);
                }
              },
            ),

            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: loading ? null : saveProperty,
                child: Text(
                  loading ? 'Saving...' : 'Save Property',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  final ImagePicker picker = ImagePicker();

  List<XFile> selectedImages = [];

  Future<void> pickImages() async {
    final images = await picker.pickMultiImage();

    if (images.isNotEmpty) {
      setState(() {
        selectedImages = images.take(5).toList();
      });
    }
  }
}
