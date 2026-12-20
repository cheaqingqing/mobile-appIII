import 'package:flutter/material.dart';

import '../config/api_config.dart';
import '../models/property.dart';
import '../services/api_service.dart';

class PropertyDetailScreen extends StatelessWidget {
  final int propertyId;

  const PropertyDetailScreen({
    super.key,
    required this.propertyId,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Property Details')),

      body: FutureBuilder<Property>(
        future: ApiService.getProperty(propertyId),
        builder: (context, snapshot) {
          if (snapshot.connectionState ==
              ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Text('Error: ${snapshot.error}'),
            );
          }

          final property = snapshot.data!;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (property.images.isNotEmpty)
                  SizedBox(
                    height: 250,
                    child: PageView.builder(
                      itemCount: property.images.length,
                      itemBuilder: (context, index) {
                        return Image.network(
                          '${ApiConfig.storageUrl}/${property.images[index]}',
                          fit: BoxFit.cover,
                          width: double.infinity,
                        );
                      },
                    ),
                  ),

                const SizedBox(height: 20),

                Text(
                  property.title,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 10),

                Text(
                  '${property.price} ${property.currency}',
                  style: const TextStyle(
                    fontSize: 20,
                    color: Colors.green,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const Divider(height: 30),

                Text('Property type: ${property.type}'),
                Text('Address: ${property.address}'),
                Text('Status: ${property.status}'),

                const SizedBox(height: 20),

                const Text(
                  'Description',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 8),
                Text(property.description),

                const Divider(height: 30),

                const Text(
                  'Owner Information',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 8),
                Text('Name: ${property.ownerName ?? "Not provided"}'),
                Text('Phone: ${property.ownerPhone ?? "Not provided"}'),
              ],
            ),
          );
        },
      ),
    );
  }
}
