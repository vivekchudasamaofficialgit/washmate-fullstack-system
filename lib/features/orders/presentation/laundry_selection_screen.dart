import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import 'order_screen.dart';

class LaundrySelectionScreen extends StatelessWidget {
  final String service;

  const LaundrySelectionScreen({super.key, required this.service});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Select Laundry 🧺")),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('laundry_owners')
            .where('status', whereIn: ['Approved', 'Active'])
            .orderBy('laundry_name')
            .snapshots(),
        builder: (context, snapshot) {
          //  ERROR STATE
          if (snapshot.hasError) {
            return const Center(child: Text("Something went wrong"));
          }

          // 🔄 LOADING STATE
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final laundries = snapshot.data?.docs ?? [];

          if (laundries.isEmpty) {
            return const Center(child: Text("No laundries available"));
          }

          return ListView.builder(
            itemCount: laundries.length,
            itemBuilder: (context, index) {
              final data =
                  laundries[index].data() as Map<String, dynamic>? ?? {};

              final firstName = data['first_name'] ?? "Owner";
              final lastName = data['last_name'] ?? "";
              final laundryName = data['laundry_name'] ?? "Laundry";

              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 2,
                child: ListTile(
                  contentPadding: const EdgeInsets.all(12),
                  leading: CircleAvatar(
                    backgroundColor: Colors.blue.withValues(alpha: 0.1),
                    child: const Icon(Icons.local_laundry_service),
                  ),
                  title: Text(
                    laundryName,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text("$firstName $lastName"),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => OrderScreen(
                          service: service,
                          laundryId: laundries[index].id,
                        ),
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}
